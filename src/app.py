from flask import Flask, request, render_template, jsonify, send_file, session, redirect, url_for
from flask_cors import CORS
import os
import tempfile
import uuid
import time
from werkzeug.utils import secure_filename
import subprocess
import logging
from text_processor import extract_text_from_pdf_enhanced
from io import BytesIO
from config import config

# Configure logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s'
)
logger = logging.getLogger(__name__)

# Initialize Flask app
app = Flask(__name__)
CORS(app)

# Load configuration
env = os.environ.get('FLASK_ENV', 'default')
app.config.from_object(config[env])

# Create necessary directories
os.makedirs(app.config['UPLOAD_FOLDER'], exist_ok=True)
os.makedirs(app.config['AUDIO_FOLDER'], exist_ok=True)
os.makedirs('templates', exist_ok=True)
os.makedirs('static', exist_ok=True)

# Store full text and audio data temporarily for retrieval
session_store = {}

# Simple authentication - Change these credentials!
AUTH_USERS = {
    'admin': 'pdf2audio123',  # username: password
    'user': 'convert2024'     # You can add more users here
}

def allowed_file(filename):
    return '.' in filename and filename.rsplit('.', 1)[1].lower() in app.config['ALLOWED_EXTENSIONS']

def is_authenticated():
    """Check if user is logged in"""
    return session.get('authenticated') == True

def authenticate_user(username, password):
    """Verify username and password"""
    return AUTH_USERS.get(username) == password

def require_auth(f):
    """Decorator to require authentication"""
    from functools import wraps
    @wraps(f)
    def decorated_function(*args, **kwargs):
        if not is_authenticated():
            return redirect(url_for('login'))
        return f(*args, **kwargs)
    return decorated_function

def cleanup_old_sessions():
    """Clean up old session data to prevent memory leaks"""
    current_time = time.time()
    session_timeout = 3600  # 1 hour
    
    expired_sessions = []
    for session_id, session_data in session_store.items():
        if current_time - session_data.get('timestamp', 0) > session_timeout:
            expired_sessions.append(session_id)
    
    for session_id in expired_sessions:
        del session_store[session_id]
        logger.info(f"Cleaned up expired session: {session_id}")
    
    if expired_sessions:
        logger.info(f"Cleaned up {len(expired_sessions)} expired sessions")

def clean_text_for_tts(text: str) -> str:
    """
    Clean and preprocess text for TTS to avoid vocabulary and kernel size issues
    """
    import re
    
    logger.info(f"Original text length: {len(text)} characters")
    
    # Replace problematic characters
    replacements = {
        '•': 'bullet point',
        '=': 'equals',
        '–': '-',
        '—': '-',
        '"': '"',
        '"': '"',
        ''': "'",
        ''': "'",
        '…': '...',
        '©': 'copyright',
        '®': 'registered',
        '™': 'trademark',
        '€': 'euros',
        '£': 'pounds',
        '¥': 'yen',
        '°': 'degrees',
        '±': 'plus or minus',
        '×': 'times',
        '÷': 'divided by'
    }
    
    cleaned_text = text
    for old_char, new_char in replacements.items():
        if old_char in cleaned_text:
            logger.info(f"Replacing '{old_char}' with '{new_char}'")
            cleaned_text = cleaned_text.replace(old_char, new_char)
    
    # Remove other non-ASCII characters
    cleaned_text = re.sub(r'[^\x00-\x7F]+', ' ', cleaned_text)
    
    # Clean up whitespace
    cleaned_text = re.sub(r'\s+', ' ', cleaned_text).strip()
    
    # Ensure minimum length for TTS model
    min_length = 100  # Minimum characters to avoid kernel size issues
    if len(cleaned_text) < min_length:
        logger.warning(f"Text too short ({len(cleaned_text)} chars), padding to {min_length}")
        padding = "This document has been processed for text to speech conversion. " * 3
        cleaned_text = cleaned_text + " " + padding
    
    logger.info(f"Cleaned text length: {len(cleaned_text)} characters")
    return cleaned_text

def convert_text_to_speech(text: str, session_id: str) -> bytes:
    """
    Convert text to speech using Coqui TTS and return audio data in memory
    """
    temp_text_file = None
    ps_script_file = None
    temp_audio_file = None
    
    try:
        logger.info(f"Starting TTS conversion for text length: {len(text)} characters")
        
        # Clean and preprocess text
        cleaned_text = clean_text_for_tts(text)
        logger.info(f"Text cleaned and preprocessed")
        
        # Use the tts.exe directly from the virtual environment
        tts_script = os.path.join('.venv', 'Scripts', 'tts.exe')
        logger.info(f"TTS executable path: {tts_script}")
        
        if not os.path.exists(tts_script):
            logger.error(f"TTS executable not found at: {tts_script}")
            return None
        
        # Create temporary files
        temp_text_file = f"temp_{session_id}_input.txt"
        temp_audio_file = f"temp_{session_id}_audio.wav"
        logger.info(f"Temporary files: {temp_text_file}, {temp_audio_file}")
        
        try:
            # Write cleaned text to temporary file
            with open(temp_text_file, 'w', encoding='utf-8') as f:
                f.write(cleaned_text)
            logger.info(f"Cleaned text written to file: {temp_text_file} ({len(cleaned_text)} characters)")
            
            # Verify file was created and has content
            if os.path.exists(temp_text_file):
                file_size = os.path.getsize(temp_text_file)
                logger.info(f"Temporary file created successfully, size: {file_size} bytes")
            else:
                logger.error("Failed to create temporary text file")
                return None
            
            # Use PowerShell to read the entire file and pass to TTS
            model_param = ""
            if hasattr(app.config, 'TTS_MODEL') and app.config.get('TTS_MODEL'):
                model_param = f"--model_name '{app.config['TTS_MODEL']}'"
                logger.info(f"Using TTS model: {app.config['TTS_MODEL']}")
            else:
                logger.info("Using default TTS model")
            
            ps_script_content = f"""
            Write-Host "Starting PowerShell TTS script..."
            Write-Host "Reading text from: {temp_text_file}"
            $text = Get-Content -Raw -Encoding UTF8 '{temp_text_file}'
            Write-Host "Text length: $($text.Length) characters"
            Write-Host "Running TTS command..."
            & '{tts_script}' --text "$text" {model_param} --out_path '{temp_audio_file}'
            Write-Host "TTS command completed with exit code: $LASTEXITCODE"
            """
            
            # Write PowerShell script to temporary file
            ps_script_file = f"temp_{session_id}_tts.ps1"
            with open(ps_script_file, 'w', encoding='utf-8') as f:
                f.write(ps_script_content)
            logger.info(f"PowerShell script written to: {ps_script_file}")
            
            # Log the PowerShell command we're about to run
            ps_command = ['powershell.exe', '-ExecutionPolicy', 'Bypass', '-File', ps_script_file]
            logger.info(f"Running PowerShell command: {' '.join(ps_command)}")
            
            # Run PowerShell script
            result = subprocess.run(
                ps_command,
                capture_output=True,
                text=True,
                timeout=app.config.get('TTS_TIMEOUT', 300),
                cwd=os.getcwd()
            )
            
            logger.info(f"PowerShell completed with return code: {result.returncode}")
            
            if result.stdout:
                logger.info(f"PowerShell STDOUT: {result.stdout}")
            if result.stderr:
                logger.error(f"PowerShell STDERR: {result.stderr}")
            
            # Check if output file was created and read it into memory
            if os.path.exists(temp_audio_file):
                file_size = os.path.getsize(temp_audio_file)
                logger.info(f"Audio file created successfully: {temp_audio_file} ({file_size} bytes)")
                
                # Read audio file into memory
                with open(temp_audio_file, 'rb') as f:
                    audio_data = f.read()
                logger.info(f"Audio data loaded into memory: {len(audio_data)} bytes")
                
                # Clean up temporary files immediately
                try:
                    if temp_text_file and os.path.exists(temp_text_file):
                        os.remove(temp_text_file)
                        logger.info("Cleaned up temporary text file")
                    if ps_script_file and os.path.exists(ps_script_file):
                        os.remove(ps_script_file)
                        logger.info("Cleaned up PowerShell script file")
                    if temp_audio_file and os.path.exists(temp_audio_file):
                        os.remove(temp_audio_file)
                        logger.info("Cleaned up temporary audio file")
                except Exception as cleanup_error:
                    logger.warning(f"Cleanup error: {cleanup_error}")
                
                if result.returncode == 0:
                    logger.info("TTS conversion completed successfully")
                    return audio_data
                else:
                    logger.error(f"TTS failed with return code: {result.returncode}")
                    return None
            else:
                logger.error(f"Audio file was not created: {temp_audio_file}")
                return None
                
        except Exception as inner_error:
            logger.error(f"Inner exception during TTS conversion: {inner_error}")
            # Clean up on error
            try:
                if temp_text_file and os.path.exists(temp_text_file):
                    os.remove(temp_text_file)
                if ps_script_file and os.path.exists(ps_script_file):
                    os.remove(ps_script_file)
                if temp_audio_file and os.path.exists(temp_audio_file):
                    os.remove(temp_audio_file)
            except:
                pass
            raise inner_error
            
    except subprocess.TimeoutExpired:
        logger.error(f"TTS conversion timed out after {app.config.get('TTS_TIMEOUT', 300)} seconds")
        return None
    except Exception as e:
        logger.error(f"TTS conversion error: {e}")
        logger.error(f"Exception type: {type(e).__name__}")
        import traceback
        logger.error(f"Traceback: {traceback.format_exc()}")
        return None

@app.route('/')
@require_auth
def index():
    return render_template('index.html')

@app.route('/login', methods=['GET', 'POST'])
def login():
    if request.method == 'POST':
        username = request.form.get('username', '').strip()
        password = request.form.get('password', '').strip()
        
        if authenticate_user(username, password):
            session['authenticated'] = True
            session['username'] = username
            logger.info(f"Successful login for user: {username}")
            return redirect(url_for('index'))
        else:
            logger.warning(f"Failed login attempt for username: {username}")
            return render_template('login.html', error='Invalid username or password')
    
    # If already authenticated, redirect to main app
    if is_authenticated():
        return redirect(url_for('index'))
    
    return render_template('login.html')

@app.route('/logout')
def logout():
    username = session.get('username', 'Unknown')
    session.clear()
    logger.info(f"User logged out: {username}")
    return redirect(url_for('login'))

@app.route('/upload', methods=['POST'])
@require_auth
def upload_file():
    try:
        # Clean up old sessions periodically
        cleanup_old_sessions()
        
        if 'file' not in request.files:
            return jsonify({'error': 'No file selected'}), 400
        
        file = request.files['file']
        
        if file.filename == '':
            return jsonify({'error': 'No file selected'}), 400
        
        if not allowed_file(file.filename):
            return jsonify({'error': 'Only PDF files are allowed'}), 400
        
        # Generate unique ID for this processing session
        session_id = str(uuid.uuid4())
        
        # Save uploaded file
        filename = secure_filename(file.filename)
        upload_path = os.path.join(app.config['UPLOAD_FOLDER'], f"{session_id}_{filename}")
        file.save(upload_path)
        
        logger.info(f"File uploaded: {upload_path}")
        
        # Extract text from PDF
        logger.info("Starting PDF text extraction...")
        with open(upload_path, 'rb') as pdf_file:
            pdf_content = BytesIO(pdf_file.read())
            
        extracted_data = extract_text_from_pdf_enhanced(pdf_content)
        combined_text = extracted_data.get('combined_text', '')
        
        if not combined_text.strip():
            return jsonify({'error': 'No text could be extracted from the PDF'}), 400
        
        # Limit text length for TTS
        max_length = app.config['MAX_TEXT_LENGTH']
        if len(combined_text) > max_length:
            combined_text = combined_text[:max_length] + "..."
            logger.info(f"Text truncated to {max_length} characters for TTS processing")
        
        logger.info(f"Extracted text length: {len(combined_text)} characters")
        
        # Convert to audio (in-memory)
        logger.info(f"Starting TTS conversion...")
        logger.info(f"Session ID: {session_id}")
        
        audio_data = convert_text_to_speech(combined_text, session_id)
        
        if audio_data is None:
            logger.error("TTS conversion failed - returning error to client")
            return jsonify({'error': 'Failed to convert text to speech'}), 500
        
        logger.info(f"TTS conversion successful - audio data size: {len(audio_data)} bytes")
        
        # Store session data (full text and audio) in memory
        session_store[session_id] = {
            'full_text': extracted_data.get('combined_text', ''),
            'audio_data': audio_data,
            'timestamp': time.time()
        }
        logger.info(f"Stored session data for {session_id}")
        
        # Clean up uploaded file
        try:
            os.remove(upload_path)
        except:
            pass
        
        return jsonify({
            'success': True,
            'session_id': session_id,
            'text_preview': combined_text[:500] + "..." if len(combined_text) > 500 else combined_text,
            'audio_url': f'/audio/{session_id}',
            'full_text_length': len(extracted_data.get('combined_text', '')),
            'has_full_text': len(extracted_data.get('combined_text', '')) > 500
        })
        
    except Exception as e:
        logger.error(f"Upload processing error: {e}")
        return jsonify({'error': f'Processing failed: {str(e)}'}), 500

@app.route('/audio/<session_id>')
@require_auth
def serve_audio(session_id):
    try:
        logger.info(f"Audio request for session: {session_id}")
        
        if session_id not in session_store:
            logger.warning(f"Session not found: {session_id}")
            return jsonify({'error': 'Audio not found for this session'}), 404
        
        session_data = session_store[session_id]
        audio_data = session_data.get('audio_data')
        
        if not audio_data:
            logger.warning(f"No audio data found for session: {session_id}")
            return jsonify({'error': 'Audio data not available'}), 404
        
        logger.info(f"Serving audio data for session {session_id} ({len(audio_data)} bytes)")
        
        # Create a BytesIO object from the audio data
        audio_buffer = BytesIO(audio_data)
        
        return send_file(
            audio_buffer,
            mimetype='audio/wav',
            as_attachment=False,
            download_name=f"pdf_audio_{session_id}.wav"
        )
        
    except Exception as e:
        logger.error(f"Audio serving error: {e}")
        logger.error(f"Exception type: {type(e).__name__}")
        import traceback
        logger.error(f"Traceback: {traceback.format_exc()}")
        return jsonify({'error': 'Failed to serve audio file'}), 500

@app.route('/text/<session_id>')
@require_auth
def serve_full_text(session_id):
    try:
        logger.info(f"Full text request for session: {session_id}")
        
        if session_id not in session_store:
            logger.warning(f"Session not found: {session_id}")
            return jsonify({'error': 'Text not found for this session'}), 404
        
        session_data = session_store[session_id]
        full_text = session_data.get('full_text', '')
        
        logger.info(f"Serving full text for session {session_id} ({len(full_text)} characters)")
        
        return jsonify({
            'success': True,
            'full_text': full_text,
            'length': len(full_text)
        })
        
    except Exception as e:
        logger.error(f"Full text serving error: {e}")
        return jsonify({'error': 'Failed to serve full text'}), 500

@app.route('/health')
def health_check():
    return jsonify({'status': 'healthy', 'message': 'PDF to Audio service is running'})

if __name__ == '__main__':
    logger.info("Starting PDF to Audio Flask application...")
    app.run(debug=True, host='0.0.0.0', port=5000)

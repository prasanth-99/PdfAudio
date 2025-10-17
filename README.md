# 🎵 PDF to Audio Converter

A web application that converts PDF documents to high-quality audio using advanced text extraction and Text-to-Speech technology. Upload any PDF (including scanned documents with OCR), extract text from tables and images, and get natural-sounding audio output.

## ✨ Features

- **📄 Advanced PDF Processing**: Text extraction from regular PDFs, tables, and images using OCR
- **🗣️ High-Quality TTS**: Coqui TTS for natural-sounding speech synthesis
- **🌐 Web Interface**: Modern, responsive UI with drag-and-drop upload
- **🔐 Secure Authentication**: Protected access with login system
- **☁️ Cloud-Ready**: In-memory processing, session management, no local file storage
- **🌍 Internet Deployment**: One-click deployment with ngrok for worldwide access
- **📱 Cross-Platform**: Works on any device with a web browser

## 🚀 Quick Start

### 1. Setup (One-time)
```bash
# Windows (Recommended)
.\setup.ps1

# Alternative
.\setup.bat
```

### 2. Local Development
```bash
# Start locally
.\start.ps1

# Or use batch file
.\start.bat
```

### 3. Deploy to Internet (Share with friends worldwide)
```bash
# One-click deployment
.\deploy.ps1

# Or use batch file  
.\deploy.bat
```

### 4. Quick Status & Testing
```bash
# Check project status
.\status.ps1

# Test your setup
.\test.bat
```

## 📋 Requirements

- **Python 3.8+**
- **Windows 10/11** (PowerShell support)
- **Internet connection** (for ngrok deployment)
- **2GB+ RAM** (for TTS processing)

## 🔧 Installation

### Automatic Setup (Recommended)
```powershell
# Clone or download this repository
git clone <your-repo-url>
cd PdfAudio

# Run setup script (installs everything automatically)
.\setup.ps1
```

### Manual Setup
```bash
# Create virtual environment
python -m venv .venv

# Activate virtual environment
.\.venv\Scripts\Activate.ps1

# Install dependencies
pip install -r requirements.txt

# Install TTS model (first time only)
tts --text "Test" --out_path test.wav --model_name "tts_models/en/ljspeech/tacotron2-DDC"
```

## 🌐 Deployment Options

### Option 1: Local Development
- Access at `http://localhost:5000`
- Only accessible from your computer

### Option 2: Internet Deployment (ngrok)
- Share with friends anywhere in the world
- Get a public URL like `https://abc123.ngrok-free.app`
- Requires ngrok account (free)

### Option 3: Cloud Deployment
- Deploy to Railway, Render, or Heroku
- Permanent URLs, no need to keep your computer on
- See `DEPLOY_GUIDE.md` for instructions

## 🔐 Authentication

Default credentials:
- **Username:** `admin` **Password:** `pdf2audio123`
- **Username:** `user` **Password:** `convert2024`

To change credentials:
```bash
python scripts\utils\change_credentials.py
```

## 📚 Usage

1. **Start the application** using one of the deployment methods above
2. **Login** with your credentials
3. **Upload a PDF** (drag & drop or click to browse)
4. **Wait for processing** (progress bar shows status)
5. **Play audio** directly in browser or download the file

### Supported PDF Types
- ✅ Text-based PDFs
- ✅ Scanned documents (OCR)
- ✅ PDFs with tables and images
- ✅ Multi-page documents
- ✅ Password-protected PDFs (enter password when prompted)

## 🏗️ Project Structure

```
PdfAudio/
├── 📱 Core Application
│   └── src/
│       ├── app.py             # Main Flask application
│       ├── text_processor.py  # PDF text extraction logic
│       └── config.py         # Configuration management
│
├── 🌐 Frontend
│   ├── templates/
│   │   ├── index.html        # Main application interface
│   │   └── login.html        # Authentication page
│   └── static/
│       └── app.js            # Frontend JavaScript
│
├── 🚀 Scripts
│   ├── setup/
│   │   ├── setup.ps1         # Comprehensive setup script
│   │   └── setup.bat         # Batch setup alternative
│   ├── deployment/
│   │   ├── start.ps1         # Local development server
│   │   ├── start.bat         # Batch start alternative
│   │   ├── deploy_ngrok.ps1  # Internet deployment
│   │   └── deploy_ngrok.bat  # Batch deploy alternative
│   └── utils/
│       ├── test_deployment.ps1 # Verify setup
│       ├── find_url.ps1      # Find current URL
│       ├── status.ps1        # Project overview
│       └── change_credentials.py # Update passwords
│
├── 🔧 Tools
│   └── ngrok.exe             # Internet tunneling executable
│
├── 📖 Documentation
│   ├── README.md             # This file
│   └── docs/
│       ├── DEPLOY_GUIDE.md   # Deployment instructions
│       └── AUTH_SETUP.md     # Authentication setup
│
├── ⚙️ Configuration
│   ├── requirements.txt      # Python dependencies
│   ├── .env                  # Environment variables
│   └── .gitignore           # Git exclusions
│
└── 🎯 Quick Access (Root Level)
    ├── setup.ps1 & setup.bat  # → scripts/setup/
    ├── start.ps1 & start.bat  # → scripts/deployment/
    ├── deploy.ps1 & deploy.bat # → scripts/deployment/
    ├── status.ps1             # → scripts/utils/
    └── test.bat               # → scripts/utils/
```

## 🔧 Configuration

### Environment Variables (.env)
```bash
# Ngrok Configuration
NGROK_AUTHTOKEN=your_ngrok_token_here

# Optional: Flask Configuration
FLASK_SECRET_KEY=your_secret_key
USERNAME_1=admin
PASSWORD_1=your_password
```

### Application Configuration (config.py)
- TTS model settings
- File upload limits
- Session timeout
- Audio quality settings

## 🚨 Troubleshooting

### Common Issues

**ERR_NGROK_8012 - Connection Refused**
```bash
# Check if Flask is running
.\test_deployment.ps1

# Restart deployment
.\deploy_ngrok.ps1
```

**TTS Model Download Fails**
```bash
# Manual model installation
.\.venv\Scripts\Activate.ps1
tts --text "Test" --out_path test.wav --model_name "tts_models/en/ljspeech/tacotron2-DDC"
```

**Port 5000 Already in Use**
```bash
# Kill processes using port 5000
Get-Process python | Stop-Process -Force
```

### Getting Help
1. Run `.\test_deployment.ps1` to diagnose issues
2. Check the terminal output for error messages
3. Ensure your firewall allows Python and ngrok
4. Verify internet connection for ngrok deployment

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🙏 Acknowledgments

- **Coqui TTS** - High-quality text-to-speech
- **Flask** - Web framework
- **PyPDF2** - PDF processing
- **Tesseract** - OCR capabilities
- **ngrok** - Internet tunneling

---

**Ready to convert PDFs to audio? Run `.\setup.ps1` to get started! 🎉**

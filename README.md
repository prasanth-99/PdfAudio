# PDF Text-to-Voice Setup Guide

## Prerequisites
- Python 3.8+ installed
- Git installed

## Setup Instructions

### Option 1: Automated Setup (Recommended)

**Windows (PowerShell):**
```powershell
git clone <your-repo-url>
cd PdfTextToVoice
.\setup.ps1
```

**Windows (Command Prompt):**
```cmd
git clone <your-repo-url>
cd PdfTextToVoice
setup.bat
```

**Linux/macOS:**
```bash
git clone <your-repo-url>
cd PdfTextToVoice
chmod +x setup.sh
./setup.sh
```

### Option 2: Manual Setup

1. **Clone the repository**
```bash
git clone <your-repo-url>
cd PdfTextToVoice
```

2. **Create and activate virtual environment**

**Windows (PowerShell):**
```powershell
python -m venv .venv
& ".\.venv\Scripts\Activate.ps1"
```

**Windows (Command Prompt):**
```cmd
python -m venv .venv
.venv\Scripts\activate.bat
```

**Linux/macOS:**
```bash
python -m venv .venv
source .venv/bin/activate
```

3. **Install dependencies**
```bash
pip install --upgrade pip
pip install -r requirements.txt
```

4. **Test the setup**
```bash
tts --text "Hello World" --model_name "tts_models/en/ljspeech/glow-tts" --out_path test.wav
```

## Project Structure
```
PdfTextToVoice/
├── .venv/              # Virtual environment (not in git)
├── .gitignore          # Git ignore file
├── requirements.txt    # Python dependencies
├── setup.ps1          # PowerShell setup script
├── setup.bat          # Windows batch setup script
├── setup.sh           # Linux/macOS setup script
├── README.md          # This file
└── *.wav              # Generated audio files (not in git)
```

## Available TTS Models
- `tts_models/en/ljspeech/glow-tts` - English, good quality
- `tts_models/en/ljspeech/tacotron2-DDC` - English, alternative model
- Use `tts --list_models` to see all available models

## Usage Examples
```bash
# Basic text-to-speech
tts --text "Your text here" --model_name "tts_models/en/ljspeech/glow-tts" --out_path output.wav

# List available models
tts --list_models

# Get help
tts --help
```

## Troubleshooting
- If you get "TTS not found" error, make sure the virtual environment is activated
- For Windows PowerShell execution policy issues, run: `Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser`
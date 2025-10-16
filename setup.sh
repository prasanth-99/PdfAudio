#!/bin/bash
# Linux/macOS setup script for PDF Text-to-Voice environment

echo "Setting up PDF Text-to-Voice environment..."

# Check if Python is installed
if ! command -v python3 &> /dev/null; then
    echo "ERROR: Python 3 is not installed"
    echo "Please install Python 3.8+ from your package manager or https://python.org"
    exit 1
fi

# Check Python version
python3 -c "import sys; exit(0 if sys.version_info >= (3,8) else 1)"
if [ $? -ne 0 ]; then
    echo "ERROR: Python 3.8+ is required"
    exit 1
fi

echo "Python found, creating virtual environment..."

# Remove existing venv if it exists
if [ -d ".venv" ]; then
    echo "Virtual environment already exists, removing old one..."
    rm -rf .venv
fi

python3 -m venv .venv

echo "Activating virtual environment..."
source .venv/bin/activate

echo "Upgrading pip..."
python -m pip install --upgrade pip

echo "Installing dependencies from requirements.txt..."
pip install -r requirements.txt

echo "Testing TTS installation..."
tts --text "Setup complete!" --model_name "tts_models/en/ljspeech/glow-tts" --out_path setup_test.wav

echo ""
echo "========================================"
echo "Setup completed successfully!"
echo "========================================"
echo ""
echo "To activate the environment in the future, run:"
echo "  source .venv/bin/activate"
echo ""
echo "To test TTS, run:"
echo "  tts --text \"Hello World\" --model_name \"tts_models/en/ljspeech/glow-tts\" --out_path test.wav"
echo ""
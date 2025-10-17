"""
Configuration settings for PDF to Audio Converter
"""

import os

class Config:
    # Flask settings  
    SECRET_KEY = os.environ.get('SECRET_KEY') or 'pdf-audio-converter-secret-key-2024-change-me-in-production'
    
    # File upload settings
    MAX_CONTENT_LENGTH = 50 * 1024 * 1024  # 50MB
    UPLOAD_FOLDER = 'uploads'
    AUDIO_FOLDER = 'audio_output'
    ALLOWED_EXTENSIONS = {'pdf'}
    
    # TTS settings
    TTS_MODEL = None  # Use default model (tts_models/en/ljspeech/tacotron2-DDC)
    TTS_TIMEOUT = 300  # 5 minutes
    MAX_TEXT_LENGTH = 10000  # Increased for file-based approach
    
    # OCR settings
    OCR_LANGUAGES = 'eng+chi_sim+chi_tra+ara+jpn+kor'
    
    # Logging settings
    LOG_LEVEL = 'INFO'
    
    # Development settings
    DEBUG = True
    HOST = '0.0.0.0'
    PORT = 5000

class ProductionConfig(Config):
    DEBUG = False
    LOG_LEVEL = 'WARNING'

class DevelopmentConfig(Config):
    DEBUG = True
    LOG_LEVEL = 'DEBUG'

# Configuration mapping
config = {
    'development': DevelopmentConfig,
    'production': ProductionConfig,
    'default': DevelopmentConfig
}

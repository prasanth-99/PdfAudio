// PDF to Audio Converter - Frontend JavaScript

class PDFAudioConverter {
    constructor() {
        this.selectedFile = null;
        this.initializeEventListeners();
    }

    initializeEventListeners() {
        // File input and upload area
        const uploadArea = document.getElementById('uploadArea');
        const fileInput = document.getElementById('fileInput');
        const convertBtn = document.getElementById('convertBtn');
        const removeFileBtn = document.getElementById('removeFile');
        const resetBtn = document.getElementById('resetBtn');
        const downloadBtn = document.getElementById('downloadBtn');
        const togglePreviewBtn = document.getElementById('togglePreview');

        // Upload area click
        uploadArea.addEventListener('click', () => {
            fileInput.click();
        });

        // File selection
        fileInput.addEventListener('change', (e) => {
            this.handleFileSelect(e.target.files[0]);
        });

        // Drag and drop
        uploadArea.addEventListener('dragover', (e) => {
            e.preventDefault();
            uploadArea.classList.add('dragover');
        });

        uploadArea.addEventListener('dragleave', () => {
            uploadArea.classList.remove('dragover');
        });

        uploadArea.addEventListener('drop', (e) => {
            e.preventDefault();
            uploadArea.classList.remove('dragover');
            const files = e.dataTransfer.files;
            if (files.length > 0) {
                this.handleFileSelect(files[0]);
            }
        });

        // Button events
        removeFileBtn.addEventListener('click', () => {
            this.clearFile();
        });

        convertBtn.addEventListener('click', () => {
            this.convertFile();
        });

        resetBtn.addEventListener('click', () => {
            this.resetApp();
        });

        downloadBtn.addEventListener('click', () => {
            this.downloadAudio();
        });

        togglePreviewBtn.addEventListener('click', () => {
            this.toggleTextPreview();
        });
    }

    handleFileSelect(file) {
        if (!file) return;

        // Validate file type
        if (file.type !== 'application/pdf') {
            this.showError('Please select a PDF file.');
            return;
        }

        // Validate file size (50MB limit)
        const maxSize = 50 * 1024 * 1024;
        if (file.size > maxSize) {
            this.showError('File size must be less than 50MB.');
            return;
        }

        this.selectedFile = file;
        this.showFileInfo(file);
        this.enableConvertButton();
    }

    showFileInfo(file) {
        const fileName = document.getElementById('fileName');
        const fileSize = document.getElementById('fileSize');
        const fileInfo = document.getElementById('fileInfo');

        fileName.textContent = file.name;
        fileSize.textContent = this.formatFileSize(file.size);
        fileInfo.style.display = 'block';
    }

    formatFileSize(bytes) {
        if (bytes === 0) return '0 Bytes';
        const k = 1024;
        const sizes = ['Bytes', 'KB', 'MB', 'GB'];
        const i = Math.floor(Math.log(bytes) / Math.log(k));
        return parseFloat((bytes / Math.pow(k, i)).toFixed(2)) + ' ' + sizes[i];
    }

    clearFile() {
        this.selectedFile = null;
        document.getElementById('fileInput').value = '';
        document.getElementById('fileInfo').style.display = 'none';
        this.disableConvertButton();
    }

    enableConvertButton() {
        const convertBtn = document.getElementById('convertBtn');
        convertBtn.disabled = false;
        convertBtn.innerHTML = '<i class="fas fa-play me-2"></i>Convert to Audio';
    }

    disableConvertButton() {
        const convertBtn = document.getElementById('convertBtn');
        convertBtn.disabled = true;
        convertBtn.innerHTML = '<i class="fas fa-play me-2"></i>Convert to Audio';
    }

    async convertFile() {
        if (!this.selectedFile) return;

        this.showProgress();
        this.updateStep('process');

        const formData = new FormData();
        formData.append('file', this.selectedFile);

        try {
            // Update progress
            this.updateProgress(20, 'Uploading PDF...');

            const response = await fetch('/upload', {
                method: 'POST',
                body: formData
            });

            this.updateProgress(40, 'Extracting text from PDF...');

            if (!response.ok) {
                const errorData = await response.json();
                throw new Error(errorData.error || 'Upload failed');
            }

            const result = await response.json();

            if (result.success) {
                this.updateProgress(70, 'Converting text to speech...');
                this.updateStep('convert');

                // Wait a bit for TTS processing
                await this.waitForAudio(result.session_id);

                this.updateProgress(100, 'Conversion complete!');
                this.updateStep('complete');

                setTimeout(() => {
                    this.showResults(result);
                }, 1000);
            } else {
                throw new Error(result.error || 'Conversion failed');
            }

        } catch (error) {
            console.error('Conversion error:', error);
            this.showError(error.message);
            this.hideProgress();
            this.resetSteps();
        }
    }

    async waitForAudio(sessionId) {
        // Poll for audio availability
        const maxAttempts = 30;
        let attempts = 0;

        while (attempts < maxAttempts) {
            try {
                const response = await fetch(`/audio/${sessionId}`, { method: 'HEAD' });
                if (response.ok) {
                    return true;
                }
            } catch (error) {
                // Continue polling
            }

            await new Promise(resolve => setTimeout(resolve, 2000));
            attempts++;
        }

        throw new Error('Audio generation timed out');
    }

    showProgress() {
        document.getElementById('progressContainer').style.display = 'block';
        document.getElementById('convertBtn').innerHTML = 
            '<div class="loading-spinner me-2"></div>Processing...';
        document.getElementById('convertBtn').disabled = true;
    }

    hideProgress() {
        document.getElementById('progressContainer').style.display = 'none';
        this.enableConvertButton();
    }

    updateProgress(percentage, message) {
        const progressBar = document.getElementById('progressBar');
        const progressMessage = document.getElementById('progressMessage');

        progressBar.style.width = percentage + '%';
        progressMessage.textContent = message;
    }

    updateStep(stepName) {
        // Remove active class from all steps
        document.querySelectorAll('.step').forEach(step => {
            step.classList.remove('active');
        });

        // Add completed class to previous steps
        const steps = ['upload', 'process', 'convert', 'complete'];
        const currentIndex = steps.indexOf(stepName);

        for (let i = 0; i < currentIndex; i++) {
            document.getElementById(`step-${steps[i]}`).classList.add('completed');
        }

        // Add active class to current step
        document.getElementById(`step-${stepName}`).classList.add('active');
    }

    resetSteps() {
        document.querySelectorAll('.step').forEach(step => {
            step.classList.remove('active', 'completed');
        });
        document.getElementById('step-upload').classList.add('active');
    }

    showResults(result) {
        this.hideProgress();

        // Store result for full text retrieval
        this.currentResult = result;

        // Set up audio player
        const audioPlayer = document.getElementById('audioPlayer');
        const audioInfo = document.getElementById('audioInfo');
        const textPreview = document.getElementById('textPreview');
        const toggleBtn = document.getElementById('togglePreview');

        audioPlayer.src = result.audio_url;
        audioInfo.textContent = `Full text: ${result.full_text_length} characters`;
        textPreview.textContent = result.text_preview;

        // Show/hide toggle button based on whether there's more text
        if (result.has_full_text) {
            toggleBtn.style.display = 'inline-block';
            toggleBtn.innerHTML = '<i class="fas fa-expand me-1"></i>Show Full Text';
        } else {
            toggleBtn.style.display = 'none';
        }

        // Reset text preview styling
        textPreview.style.maxHeight = '200px';

        // Store session ID for download
        this.currentSessionId = result.session_id;

        // Show results
        document.getElementById('resultContainer').style.display = 'block';
        document.getElementById('convertAnother').style.display = 'block';

        // Scroll to results
        document.getElementById('resultContainer').scrollIntoView({ 
            behavior: 'smooth' 
        });
    }

    downloadAudio() {
        if (this.currentSessionId) {
            const link = document.createElement('a');
            link.href = `/audio/${this.currentSessionId}`;
            link.download = `pdf_audio_${this.currentSessionId}.wav`;
            document.body.appendChild(link);
            link.click();
            document.body.removeChild(link);
        }
    }

    async toggleTextPreview() {
        const textPreview = document.getElementById('textPreview');
        const toggleBtn = document.getElementById('togglePreview');

        if (textPreview.style.maxHeight === 'none') {
            // Collapse to preview
            textPreview.style.maxHeight = '200px';
            textPreview.textContent = this.currentResult.text_preview;
            toggleBtn.innerHTML = '<i class="fas fa-expand me-1"></i>Show Full Text';
        } else {
            // Expand to show full text
            toggleBtn.innerHTML = '<i class="fas fa-spinner fa-spin me-1"></i>Loading...';
            toggleBtn.disabled = true;

            try {
                // Fetch full text from server
                const response = await fetch(`/text/${this.currentSessionId}`);
                const data = await response.json();

                if (data.success) {
                    textPreview.textContent = data.full_text;
                    textPreview.style.maxHeight = 'none';
                    toggleBtn.innerHTML = '<i class="fas fa-compress me-1"></i>Show Less';
                } else {
                    throw new Error(data.error || 'Failed to load full text');
                }
            } catch (error) {
                console.error('Error loading full text:', error);
                alert('Failed to load full text. Please try again.');
                toggleBtn.innerHTML = '<i class="fas fa-expand me-1"></i>Show Full Text';
            } finally {
                toggleBtn.disabled = false;
            }
        }
    }

    resetApp() {
        // Clear file
        this.clearFile();

        // Hide results and progress
        document.getElementById('resultContainer').style.display = 'none';
        document.getElementById('progressContainer').style.display = 'none';
        document.getElementById('convertAnother').style.display = 'none';

        // Reset steps
        this.resetSteps();

        // Clear session and result data
        this.currentSessionId = null;
        this.currentResult = null;

        // Scroll to top
        document.getElementById('uploadArea').scrollIntoView({ 
            behavior: 'smooth' 
        });
    }

    showError(message) {
        // Create error alert
        const alertDiv = document.createElement('div');
        alertDiv.className = 'alert alert-danger alert-dismissible fade show mt-3';
        alertDiv.innerHTML = `
            <i class="fas fa-exclamation-triangle me-2"></i>
            <strong>Error:</strong> ${message}
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        `;

        // Insert after upload area
        const uploadArea = document.getElementById('uploadArea');
        uploadArea.parentNode.insertBefore(alertDiv, uploadArea.nextSibling);

        // Auto-remove after 5 seconds
        setTimeout(() => {
            if (alertDiv.parentNode) {
                alertDiv.remove();
            }
        }, 5000);
    }

    showSuccess(message) {
        // Create success alert
        const alertDiv = document.createElement('div');
        alertDiv.className = 'alert alert-success alert-dismissible fade show mt-3';
        alertDiv.innerHTML = `
            <i class="fas fa-check-circle me-2"></i>
            <strong>Success:</strong> ${message}
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        `;

        // Insert after upload area
        const uploadArea = document.getElementById('uploadArea');
        uploadArea.parentNode.insertBefore(alertDiv, uploadArea.nextSibling);

        // Auto-remove after 3 seconds
        setTimeout(() => {
            if (alertDiv.parentNode) {
                alertDiv.remove();
            }
        }, 3000);
    }
}

// Initialize the application when DOM is loaded
document.addEventListener('DOMContentLoaded', () => {
    new PDFAudioConverter();
    
    // Health check
    fetch('/health')
        .then(response => response.json())
        .then(data => {
            console.log('PDF to Audio service status:', data.status);
        })
        .catch(error => {
            console.error('Service health check failed:', error);
        });
});

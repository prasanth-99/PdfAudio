# PDF to Audio Converter - Authentication Setup

## 🔐 Security Configuration

### Current Default Credentials:
- **Username:** `admin` | **Password:** `pdf2audio123`
- **Username:** `user` | **Password:** `convert2024`

### ⚠️ IMPORTANT: Change These Before Deployment!

## How to Change Credentials:

### 1. Edit app.py directly:
```python
# Find this section in app.py (around line 37):
AUTH_USERS = {
    'admin': 'pdf2audio123',    # Change this password
    'user': 'convert2024'       # Change this password
}

# Example - Change to your own credentials:
AUTH_USERS = {
    'myusername': 'myStrongPassword123!',
    'friend': 'anotherSecurePass456#'
}
```

### 2. Add more users:
```python
AUTH_USERS = {
    'admin': 'newAdminPassword',
    'user1': 'userPassword1',
    'user2': 'userPassword2',
    'friend_india': 'indiaFriendPass'
}
```

### 3. For Production Security:
```python
# Use environment variables instead:
import os
AUTH_USERS = {
    os.environ.get('APP_USERNAME', 'admin'): os.environ.get('APP_PASSWORD', 'defaultpass')
}
```

## 🌍 For Cloud Deployment:

### Railway/Render:
Set environment variables:
- `APP_USERNAME=yourusername`
- `APP_PASSWORD=yourpassword`

### Ngrok (Local):
Just edit the `AUTH_USERS` dictionary in app.py

## 🛡️ Security Features:
- ✅ Session-based authentication
- ✅ Automatic logout on browser close
- ✅ Protected all API endpoints  
- ✅ Simple hardcoded credentials (no database needed)
- ✅ Logout button in navigation

## 📝 Notes:
- Sessions expire when browser closes
- Multiple users can be logged in simultaneously
- All PDF processing and downloads require authentication
- Change the SECRET_KEY in config.py for production

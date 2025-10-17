# 🚀 Quick Deploy to India - Step by Step

## Prerequisites Setup (First Time Only):

### 1. Get Ngrok Authtoken
1. Sign up at https://ngrok.com (free account)
2. Go to "Your Authtoken" section
3. Copy your authtoken

### 2. Add Authtoken to .env File
Your project already has a `.env` file. Just update it:
```bash
NGROK_AUTHTOKEN=your_actual_token_here
```

**✅ Done!** The deployment scripts will now automatically configure ngrok for you.

## You now have ngrok.exe in your project folder! Here's what to do:

### Option 1: One-Click Deployment (Easiest)
```bash
# Just double-click this file:
deploy_ngrok.bat
```
**→ Automatically configures ngrok from .env and starts everything!**

### Option 2: PowerShell (More Reliable)
```powershell
# Right-click -> Run with PowerShell:
deploy_ngrok.ps1
```
**→ Automatically configures ngrok from .env with better error handling!**

### Option 3: Manual Steps
```bash
# Terminal 1 - Start your app:
.\.venv\Scripts\Activate.ps1
python app.py

# Terminal 2 - Start ngrok:
.\ngrok.exe http 5000
```

## 📋 What Happens:

1. **Flask App Starts** → Running on http://localhost:5000
2. **Ngrok Creates Tunnel** → Gets a public URL like `https://abc123.ngrok-free.app`
3. **Share the URL** → Your friend in India can access it!

## � **WHERE TO FIND YOUR DEPLOYMENT URL:**

### **Option 1: Terminal Window (Main Method)**
When you run the deployment script, look for this line:
```
Forwarding     https://abc123.ngrok-free.app -> http://localhost:5000
```
**↑ This is your URL!** Copy `https://abc123.ngrok-free.app` and send it to your friend.

### **Option 2: Ngrok Web Dashboard**
- Open your browser
- Go to: **http://localhost:4040**
- Your URL will be displayed there

### **Option 3: Quick URL Finder Script**
```powershell
# Run this anytime to find your current URL:
.\find_url.ps1
```

## �🔐 Login Credentials:
- **Username:** `admin` **Password:** `pdf2audio123`
- **Username:** `user` **Password:** `convert2024`

## 🎯 For Your Friend in India:

Send them:
1. **The ngrok URL** (e.g., `https://abc123.ngrok-free.app`)
2. **Login credentials** above
3. **Instructions:** "Go to the URL, login, upload PDF, get audio!"

## ⚠️ Important Notes:

- **Keep your computer running** - The app runs on your machine
- **URL changes each time** - Free ngrok gives new URL on restart
- **Upgrade ngrok** for permanent URLs if needed
- **Change passwords** in app.py before sharing!

## 🔧 If Something Goes Wrong:

1. **Port already in use:** Close other applications using port 5000
2. **Ngrok fails:** Sign up at ngrok.com for better reliability
3. **Friend can't access:** Check your firewall/antivirus

## 🌟 Next Steps:

1. **Run the deployment script**
2. **Copy the ngrok URL**
3. **Send to your friend in India**
4. **Enjoy PDF to Audio conversion!**

---
**You're ready to deploy! 🎉**

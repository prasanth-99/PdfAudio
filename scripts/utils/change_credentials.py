#!/usr/bin/env python3
"""
Simple script to help change authentication credentials
"""
import re
import os
import sys

def change_credentials():
    print("🔐 PDF to Audio Converter - Change Credentials")
    print("=" * 50)
    
    # Change to project root directory
    script_dir = os.path.dirname(os.path.abspath(__file__))
    project_root = os.path.dirname(os.path.dirname(script_dir))
    os.chdir(project_root)
    
    # Get current credentials
    app_file = os.path.join("src", "app.py")
    if not os.path.exists(app_file):
        print("❌ src/app.py not found! Make sure you're in the correct directory.")
        return
    
    print("\n📝 Enter new credentials (or press Enter to keep existing):")
    
    new_users = {}
    
    while True:
        username = input(f"\nUsername (or 'done' to finish): ").strip()
        if username.lower() == 'done' or username == '':
            break
            
        password = input(f"Password for '{username}': ").strip()
        if password:
            new_users[username] = password
        else:
            print("❌ Password cannot be empty!")
            continue
    
    if not new_users:
        print("❌ No credentials provided. Exiting...")
        return
    
    # Read app.py
    with open(app_file, 'r') as f:
        content = f.read()
    
    # Create new AUTH_USERS dict
    auth_dict = "AUTH_USERS = {\n"
    for username, password in new_users.items():
        auth_dict += f"    '{username}': '{password}',\n"
    auth_dict += "}"
    
    # Replace the AUTH_USERS section
    pattern = r'AUTH_USERS = {[^}]*}'
    if re.search(pattern, content):
        new_content = re.sub(pattern, auth_dict, content, flags=re.DOTALL)
        
        # Backup original file
        backup_file = "app.py.backup"
        with open(backup_file, 'w') as f:
            f.write(content)
        print(f"📁 Backup created: {backup_file}")
        
        # Write new content
        with open(app_file, 'w') as f:
            f.write(new_content)
        
        print("\n✅ Credentials updated successfully!")
        print("\n🔐 New credentials:")
        for username, password in new_users.items():
            print(f"   Username: {username} | Password: {password}")
        
        print(f"\n🚀 Restart your application to use the new credentials.")
        
    else:
        print("❌ Could not find AUTH_USERS section in app.py")

if __name__ == "__main__":
    try:
        change_credentials()
    except KeyboardInterrupt:
        print("\n\n👋 Cancelled by user")
    except Exception as e:
        print(f"\n❌ Error: {e}")

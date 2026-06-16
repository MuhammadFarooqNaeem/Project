# Complete Installation Guide - From Scratch

This guide will help you install everything needed to run and test your Mobile Shop Management System.

## 📋 What You'll Install

1. ✅ **Git** - Version control (required by Flutter)
2. ✅ **Flutter SDK** - The framework for building the app
3. ✅ **Android Studio** - For Android development and emulator
4. ✅ **Chrome Browser** - For web testing
5. ✅ **Node.js** - For Firebase Cloud Functions
6. ✅ **Firebase CLI** - For deploying functions

---

## Step 1: Install Git

### Why: Flutter requires Git

1. **Download Git**:
   - Visit: https://git-scm.com/download/win
   - Click "Download for Windows"
   - Download the installer

2. **Install Git**:
   - Run the installer
   - **Important**: Select "Git from the command line and also from 3rd-party software"
   - Click "Next" through all steps (default options are fine)
   - Click "Install"

3. **Verify Installation**:
   - Open PowerShell or Command Prompt
   - Type: `git --version`
   - You should see: `git version 2.x.x`

---

## Step 2: Install Flutter SDK

### Why: This is the main framework for your app

1. **Download Flutter**:
   - Visit: https://docs.flutter.dev/get-started/install/windows
   - Click "Download Flutter SDK"
   - Download the zip file (about 1.5 GB)

2. **Extract Flutter**:
   - Extract to a location **without spaces** in the path
   - **Recommended**: `C:\src\flutter`
   - **Avoid**: `C:\Users\Your Name\flutter` (spaces cause issues)
   - Create `C:\src` folder if it doesn't exist
   - Extract the zip to `C:\src\flutter`

3. **Add Flutter to PATH**:
   - Press `Windows Key` and search "Environment Variables"
   - Click "Edit the system environment variables"
   - Click "Environment Variables" button
   - Under "User variables", find "Path" and click "Edit"
   - Click "New"
   - Add: `C:\src\flutter\bin` (or your Flutter path)
   - Click "OK" on all windows

4. **Verify Installation**:
   - **Close and reopen** PowerShell/Command Prompt (important!)
   - Type: `flutter --version`
   - You should see Flutter version info

5. **Run Flutter Doctor**:
   ```bash
   flutter doctor
   ```
   This shows what's installed and what's missing. Don't worry about errors yet!

---

## Step 3: Install Android Studio

### Why: Provides Android SDK, emulator, and development tools

1. **Download Android Studio**:
   - Visit: https://developer.android.com/studio
   - Click "Download Android Studio"
   - Download the installer (about 1 GB)

2. **Install Android Studio**:
   - Run the installer
   - Click "Next" through setup
   - **Important**: Make sure "Android SDK" and "Android SDK Platform" are checked
   - Click "Next" → "Finish"
   - Android Studio will open

3. **First Time Setup**:
   - Choose "Standard" installation
   - Click "Next" → "Next" → "Finish"
   - Wait for SDK components to download (this takes time, be patient!)

4. **Install Android SDK Components**:
   - Open Android Studio
   - Go to: **Tools → SDK Manager**
   - In "SDK Platforms" tab:
     - ✅ Check "Android 13.0 (Tiramisu)" or latest
     - ✅ Check "Show Package Details"
     - ✅ Check "Android SDK Platform 33"
   - In "SDK Tools" tab:
     - ✅ Check "Android SDK Build-Tools"
     - ✅ Check "Android SDK Platform-Tools"
     - ✅ Check "Android SDK Command-line Tools"
     - ✅ Check "Android Emulator"
     - ✅ Check "Google Play services"
   - Click "Apply" → "OK"
   - Wait for installation (may take 10-20 minutes)

5. **Accept Android Licenses**:
   - Open PowerShell/Command Prompt
   - Run:
     ```bash
     flutter doctor --android-licenses
     ```
   - Type `y` and press Enter for each license
   - Accept all licenses

6. **Verify**:
   ```bash
   flutter doctor
   ```
   You should see ✅ for Android toolchain

---

## Step 4: Install Chrome Browser

### Why: For web testing (fastest way to test your app)

1. **Download Chrome**:
   - Visit: https://www.google.com/chrome/
   - Click "Download Chrome"
   - Install Chrome

2. **Verify**:
   ```bash
   flutter doctor
   ```
   You should see ✅ for Chrome

---

## Step 5: Install Node.js

### Why: Required for Firebase Cloud Functions

1. **Download Node.js**:
   - Visit: https://nodejs.org/
   - Download **LTS version** (recommended)
   - Download the Windows installer (.msi)

2. **Install Node.js**:
   - Run the installer
   - Click "Next" through all steps
   - **Important**: Make sure "Add to PATH" is checked
   - Click "Install"

3. **Verify Installation**:
   - Open new PowerShell/Command Prompt
   - Type: `node --version`
   - You should see: `v18.x.x` or similar
   - Type: `npm --version`
   - You should see: `9.x.x` or similar

---

## Step 6: Install Firebase CLI

### Why: For deploying Cloud Functions

1. **Install Firebase CLI**:
   - Open PowerShell/Command Prompt
   - Run:
     ```bash
     npm install -g firebase-tools
     ```
   - Wait for installation

2. **Verify Installation**:
   ```bash
     firebase --version
     ```
   - You should see version number

3. **Login to Firebase** (later, when setting up Firebase):
   ```bash
     firebase login
     ```
   - This will open browser for authentication

---

## Step 7: Verify Everything is Installed

Run this command to check everything:

```bash
flutter doctor -v
```

You should see checkmarks (✅) for:
- ✅ Flutter
- ✅ Android toolchain
- ✅ Chrome
- ✅ Android Studio (optional but recommended)

**Don't worry about:**
- ❌ Visual Studio (not needed for Android)
- ❌ VS Code extensions (optional)
- ❌ Connected devices (you'll connect later)

---

## Step 8: Initialize Your Flutter Project

Now that everything is installed, set up your project:

1. **Navigate to Project**:
   ```bash
   cd "D:\Uni Notes\6th Semester\DAA\Project"
   ```

2. **Create Flutter Platform Folders**:
   ```bash
   flutter create .
   ```
   - This creates `android/`, `ios/`, `web/`, `windows/` folders
   - It won't overwrite your existing `lib/` folder

3. **Install Dependencies**:
   ```bash
   flutter pub get
   ```

4. **Verify Project**:
   ```bash
   flutter doctor
   flutter devices
   ```

---

## Step 9: Test Installation

### Test 1: Web (Fastest)

```bash
flutter run -d chrome
```

This should:
- Build the web version
- Open Chrome
- Show your app

### Test 2: Check for Devices

```bash
flutter devices
```

This shows available devices (emulators, connected phones, etc.)

---

## 📊 Installation Checklist

Use this to track your progress:

- [ ] Git installed (`git --version`)
- [ ] Flutter SDK installed (`flutter --version`)
- [ ] Flutter added to PATH
- [ ] Android Studio installed
- [ ] Android SDK installed
- [ ] Android licenses accepted (`flutter doctor --android-licenses`)
- [ ] Chrome installed
- [ ] Node.js installed (`node --version`)
- [ ] Firebase CLI installed (`firebase --version`)
- [ ] Flutter doctor shows ✅ for main components
- [ ] Project initialized (`flutter create .`)
- [ ] Dependencies installed (`flutter pub get`)
- [ ] Web test works (`flutter run -d chrome`)

---

## 🆘 Troubleshooting

### "flutter: command not found"
**Solution**: 
- Make sure Flutter is added to PATH
- Close and reopen PowerShell/Command Prompt
- Verify: `echo $env:PATH` (should include Flutter path)

### "Android toolchain not found"
**Solution**:
- Open Android Studio
- Go to Tools → SDK Manager
- Install Android SDK Platform-Tools
- Run: `flutter doctor --android-licenses`

### "Chrome not found"
**Solution**:
- Install Chrome browser
- Make sure it's in default location
- Or specify path: `flutter config --chrome-executable="C:\path\to\chrome.exe"`

### "Node.js not found"
**Solution**:
- Reinstall Node.js
- Make sure "Add to PATH" is checked during installation
- Restart PowerShell/Command Prompt

### "Gradle build failed"
**Solution**:
- Open Android Studio
- Let it download Gradle
- Or manually download from: https://gradle.org/releases/

### Installation takes too long
**Solution**:
- Android Studio first-time setup can take 30-60 minutes
- Be patient, it's downloading many components
- Make sure you have stable internet connection

---

## 📝 Quick Reference

### Verify Installations:
```bash
git --version          # Should show version
flutter --version      # Should show Flutter version
node --version         # Should show Node version
npm --version          # Should show npm version
firebase --version     # Should show Firebase CLI version
```

### Check Flutter Setup:
```bash
flutter doctor         # Shows what's installed
flutter doctor -v      # Detailed information
```

### Initialize Project:
```bash
cd "D:\Uni Notes\6th Semester\DAA\Project"
flutter create .
flutter pub get
```

### Test Installation:
```bash
flutter run -d chrome  # Test on web
flutter devices        # See available devices
```

---

## 🎯 Next Steps After Installation

1. ✅ All tools installed
2. ✅ Project initialized
3. ⏭️ Set up Firebase (see `SETUP.md`)
4. ⏭️ Test on web: `flutter run -d chrome`
5. ⏭️ Test on Android device (see `TESTING_GUIDE.md`)

---

## 💡 Tips

1. **Install in Order**: Follow the steps in order for best results
2. **Restart Terminal**: After adding to PATH, close and reopen terminal
3. **Be Patient**: Android Studio setup takes time
4. **Check Internet**: All downloads require stable connection
5. **Disk Space**: Make sure you have at least 10GB free space

---

## 📚 Additional Resources

- **Flutter Docs**: https://docs.flutter.dev/
- **Android Studio Docs**: https://developer.android.com/studio
- **Firebase Docs**: https://firebase.google.com/docs

---

**Estimated Total Installation Time**: 1-2 hours (depending on internet speed)

**Most Time-Consuming**: Android Studio and SDK downloads (30-60 minutes)

Good luck with installation! 🚀


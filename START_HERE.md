# 🚀 START HERE - Installation Guide

## You Need to Install These (In Order):

### 1️⃣ Git
**What it is**: Version control tool (Flutter needs it)
- **Download**: https://git-scm.com/download/win
- **Install**: Run installer, use defaults
- **Check**: Open PowerShell, type `git --version`

### 2️⃣ Flutter SDK
**What it is**: The framework for building your app
- **Download**: https://docs.flutter.dev/get-started/install/windows
- **Extract to**: `C:\src\flutter` (create folder if needed)
- **Add to PATH**: 
  - Search "Environment Variables" in Windows
  - Edit "Path" → Add `C:\src\flutter\bin`
  - **Close and reopen** PowerShell
- **Check**: Type `flutter --version`

### 3️⃣ Android Studio
**What it is**: Android development tools and emulator
- **Download**: https://developer.android.com/studio
- **Install**: Run installer, choose "Standard" setup
- **After install**: 
  - Open Android Studio
  - Tools → SDK Manager
  - Install: Android SDK Platform 33, Build-Tools, Platform-Tools, Emulator
- **Accept licenses**: Open PowerShell, type `flutter doctor --android-licenses`
- **Check**: Type `flutter doctor`

### 4️⃣ Chrome Browser
**What it is**: For testing app in browser (fastest way!)
- **Download**: https://www.google.com/chrome/
- **Install**: Run installer
- **Check**: Type `flutter doctor`

### 5️⃣ Node.js
**What it is**: For Firebase Cloud Functions
- **Download**: https://nodejs.org/ (get LTS version)
- **Install**: Run installer, make sure "Add to PATH" is checked
- **Check**: Type `node --version`

### 6️⃣ Firebase CLI
**What it is**: For deploying Cloud Functions
- **Install**: Open PowerShell, type `npm install -g firebase-tools`
- **Check**: Type `firebase --version`

---

## ✅ After Installing Everything:

1. **Initialize Project**:
   ```bash
   cd "D:\Uni Notes\6th Semester\DAA\Project"
   flutter create .
   flutter pub get
   ```

2. **Test Installation**:
   ```bash
   flutter run -d chrome
   ```
   This should open your app in Chrome!

---

## 📚 Detailed Guides:

- **Full Installation Guide**: See `INSTALLATION_GUIDE.md`
- **Quick Checklist**: See `INSTALLATION_CHECKLIST.md`
- **Testing Guide**: See `TESTING_GUIDE.md`

---

## ⏱️ Time Estimate:

- **Git**: 5 minutes
- **Flutter**: 10 minutes (download + setup)
- **Android Studio**: 30-60 minutes (large download!)
- **Chrome**: 5 minutes
- **Node.js**: 5 minutes
- **Firebase CLI**: 2 minutes

**Total**: About 1-2 hours (mostly waiting for downloads)

---

## 🆘 Having Issues?

1. Run: `flutter doctor -v` (shows what's wrong)
2. Check: `INSTALLATION_GUIDE.md` (detailed troubleshooting)
3. Make sure: You restarted terminal after adding to PATH

---

## 🎯 Quick Test:

After everything is installed, test with:
```bash
flutter run -d chrome
```

If this works, you're ready to go! 🎉

---

**Next Step**: Follow `INSTALLATION_GUIDE.md` for step-by-step instructions.


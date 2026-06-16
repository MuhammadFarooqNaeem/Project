# Installation Checklist - Quick Reference

Print this or keep it open while installing!

## ✅ Installation Steps

### Step 1: Git
- [ ] Download from: https://git-scm.com/download/win
- [ ] Install with default options
- [ ] Verify: `git --version` ✅

### Step 2: Flutter SDK
- [ ] Download from: https://docs.flutter.dev/get-started/install/windows
- [ ] Extract to `C:\src\flutter` (no spaces!)
- [ ] Add to PATH: `C:\src\flutter\bin`
- [ ] **Close and reopen** terminal
- [ ] Verify: `flutter --version` ✅
- [ ] Run: `flutter doctor` (check what's missing)

### Step 3: Android Studio
- [ ] Download from: https://developer.android.com/studio
- [ ] Install Android Studio
- [ ] Open Android Studio → Complete setup wizard
- [ ] Go to: Tools → SDK Manager
- [ ] Install Android SDK Platform 33
- [ ] Install Android SDK Build-Tools
- [ ] Install Android SDK Platform-Tools
- [ ] Install Android Emulator
- [ ] Accept licenses: `flutter doctor --android-licenses`
- [ ] Verify: `flutter doctor` shows ✅ Android toolchain

### Step 4: Chrome
- [ ] Download from: https://www.google.com/chrome/
- [ ] Install Chrome
- [ ] Verify: `flutter doctor` shows ✅ Chrome

### Step 5: Node.js
- [ ] Download LTS from: https://nodejs.org/
- [ ] Install (make sure "Add to PATH" is checked)
- [ ] Verify: `node --version` ✅
- [ ] Verify: `npm --version` ✅

### Step 6: Firebase CLI
- [ ] Run: `npm install -g firebase-tools`
- [ ] Verify: `firebase --version` ✅

### Step 7: Project Setup
- [ ] Navigate to project: `cd "D:\Uni Notes\6th Semester\DAA\Project"`
- [ ] Initialize: `flutter create .`
- [ ] Install dependencies: `flutter pub get`
- [ ] Verify: `flutter doctor` ✅

### Step 8: Test
- [ ] Test web: `flutter run -d chrome` ✅
- [ ] Check devices: `flutter devices` ✅

---

## 🔍 Verification Commands

Run these to verify each installation:

```bash
# Git
git --version

# Flutter
flutter --version
flutter doctor

# Node.js
node --version
npm --version

# Firebase
firebase --version

# Check devices
flutter devices
```

---

## ⚠️ Common Issues

| Issue | Solution |
|-------|----------|
| "flutter: command not found" | Add to PATH, restart terminal |
| "Android toolchain not found" | Install Android SDK in Android Studio |
| "Chrome not found" | Install Chrome browser |
| "Node.js not found" | Reinstall, check "Add to PATH" |
| Installation slow | Normal! Android Studio takes 30-60 min |

---

## 📞 Need Help?

1. Check `INSTALLATION_GUIDE.md` for detailed steps
2. Run `flutter doctor -v` for detailed diagnostics
3. Check Flutter docs: https://docs.flutter.dev/

---

**Status**: ⬜ Not Started | 🟡 In Progress | ✅ Complete


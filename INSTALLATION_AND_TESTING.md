# Complete Installation & Testing Guide

## Part 1: Install Flutter (If Not Already Installed)

### Windows Installation

1. **Download Flutter SDK**:
   - Visit: https://docs.flutter.dev/get-started/install/windows
   - Download the latest Flutter SDK zip file
   - Extract to a location like `C:\src\flutter` (avoid spaces in path)

2. **Add Flutter to PATH**:
   - Search "Environment Variables" in Windows
   - Edit "Path" variable
   - Add: `C:\src\flutter\bin` (or your Flutter path)
   - Click OK

3. **Install Git** (if not installed):
   - Download from: https://git-scm.com/download/win
   - Install with default settings

4. **Verify Installation**:
   ```bash
   flutter doctor
   ```

5. **Install Android Studio**:
   - Download from: https://developer.android.com/studio
   - Install Android Studio
   - Open Android Studio → More Actions → SDK Manager
   - Install Android SDK, Android SDK Platform-Tools, Android SDK Build-Tools
   - Accept licenses: `flutter doctor --android-licenses`

6. **Install Chrome** (for web testing):
   - Download from: https://www.google.com/chrome/

### Verify Flutter Setup

```bash
flutter doctor
```

You should see checkmarks (✓) for:
- Flutter
- Android toolchain
- Chrome
- Android Studio (optional but recommended)

## Part 2: Initialize Flutter Project

Since we already have the code, we need to create the platform folders:

```bash
# Navigate to project directory
cd "D:\Uni Notes\6th Semester\DAA\Project"

# Create Flutter platform folders (android, ios, web, windows)
flutter create .

# This will create the necessary platform folders
# It won't overwrite your existing lib/ folder
```

## Part 3: Install Dependencies

```bash
flutter pub get
```

This installs all packages from `pubspec.yaml`.

## Part 4: Testing on Laptop

### Option 1: Web Testing (Easiest - No Setup Needed)

```bash
flutter run -d chrome
```

This will:
- Build the web version
- Open Chrome automatically
- Launch your app
- Enable hot reload (press `r` to reload changes)

**Advantages:**
- ✅ Fastest to test
- ✅ No device needed
- ✅ Great for UI testing
- ✅ Hot reload works perfectly

**Note:** Some features (like barcode scanning) won't work on web.

### Option 2: Windows Desktop

```bash
# Enable Windows desktop support
flutter config --enable-windows-desktop

# Run on Windows
flutter run -d windows
```

### Option 3: Android Emulator (On Laptop)

1. **Open Android Studio**
2. **Tools → Device Manager**
3. **Create Virtual Device**:
   - Click "Create Device"
   - Choose device (e.g., Pixel 5)
   - Choose system image (e.g., Android 13)
   - Click "Finish"
4. **Start Emulator**: Click play button ▶️
5. **Run Flutter App**:
   ```bash
   flutter run
   ```

## Part 5: Testing on Physical Android Device

### Step 1: Enable Developer Mode

On your Android phone:

1. **Settings → About Phone**
2. **Find "Build Number"** (usually at bottom)
3. **Tap "Build Number" 7 times**
4. You'll see: "You are now a developer!"

### Step 2: Enable USB Debugging

1. **Settings → Developer Options** (now visible)
2. **Enable "USB Debugging"**
3. **Enable "Install via USB"** (if available)

### Step 3: Connect Device

1. **Connect phone to laptop** via USB cable
2. **On phone**: When prompted, tap "Allow USB debugging"
3. **Check "Always allow from this computer"**
4. **Tap "Allow"**

### Step 4: Verify Connection

```bash
flutter devices
```

You should see your device, for example:
```
sdk gphone64 arm64 (mobile) • emulator-5554 • android-arm64 • Android 13
SM-G991B (mobile)           • R58M123456     • android-arm64 • Android 13
```

### Step 5: Run App on Device

```bash
flutter run
```

Flutter will:
- Build the app
- Install it on your phone
- Launch it automatically
- Show logs in terminal

**Hot Reload**: While app is running, press `r` in terminal to see changes instantly!

## Part 6: Build APK for Manual Installation

If you want to create an APK file to install on any Android device:

### Build Debug APK (For Testing)

```bash
flutter build apk --debug
```

APK location: `build/app/outputs/flutter-apk/app-debug.apk`

### Build Release APK (For Distribution)

```bash
flutter build apk --release
```

APK location: `build/app/outputs/flutter-apk/app-release.apk`

### Transfer APK to Device

**Method 1: USB Transfer**
1. Copy APK to phone via USB (enable File Transfer mode)
2. Open file manager on phone
3. Navigate to APK location
4. Tap APK → Install

**Method 2: ADB Install (Easiest)**
```bash
adb install build/app/outputs/flutter-apk/app-debug.apk
```

**Method 3: Cloud Storage**
1. Upload APK to Google Drive/Dropbox
2. Download on phone
3. Install

**Method 4: Email**
1. Email APK to yourself
2. Download on phone
3. Install

### Install APK on Device

1. **Open APK file** on phone
2. **Allow "Install from Unknown Sources"** if prompted
   - Settings → Security → Enable "Unknown Sources"
3. **Tap "Install"**
4. **Open app** from app drawer

## Part 7: Wireless Debugging (Android 11+)

Test without USB cable:

1. **Connect phone and laptop to same WiFi**

2. **On Phone**:
   - Settings → Developer Options → Wireless Debugging
   - Enable it
   - Tap "Pair device with pairing code"
   - Note IP and port (e.g., 192.168.1.100:12345)

3. **On Laptop**:
   ```bash
   # Pair device
   adb pair 192.168.1.100:12345
   # Enter pairing code when prompted
   
   # Connect
   adb connect 192.168.1.100:PORT
   
   # Verify
   flutter devices
   
   # Run app
   flutter run
   ```

## Part 8: Firebase Setup (Required)

The app needs Firebase to function. Quick setup:

### 1. Create Firebase Project

1. Go to: https://console.firebase.google.com/
2. Click "Add Project"
3. Enter name: "mobile-shop-management"
4. Continue through setup

### 2. Add Android App

1. Click Android icon 📱
2. **Package name**: `com.example.mobile_shop_management`
   - Check in: `android/app/build.gradle` → `applicationId`
3. Download `google-services.json`
4. Place in: `android/app/google-services.json`

### 3. Update Android Build Files

**Edit `android/build.gradle`**:
```gradle
dependencies {
    classpath 'com.android.tools.build:gradle:7.3.0'
    classpath 'com.google.gms:google-services:4.4.0'  // Add this
}
```

**Edit `android/app/build.gradle`**:
```gradle
// Add at the bottom
apply plugin: 'com.google.gms.google-services'

dependencies {
    implementation platform('com.google.firebase:firebase-bom:32.7.0')
    implementation 'com.google.firebase:firebase-firestore'
}
```

### 4. Enable Firestore

1. Firebase Console → Firestore Database
2. Click "Create Database"
3. Start in **Test Mode** (for development)
4. Choose location

### 5. Deploy Cloud Functions

```bash
# Install Node.js first: https://nodejs.org/

# Install Firebase CLI
npm install -g firebase-tools

# Login
firebase login

# Initialize (if not done)
firebase init

# Deploy functions
cd functions
npm install
cd ..
firebase deploy --only functions
```

## Common Issues & Solutions

### Issue: "flutter: command not found"
**Solution**: Add Flutter to PATH (see Part 1)

### Issue: "No devices found"
**Solutions**:
- Enable USB debugging on phone
- Check USB cable
- Try: `adb devices`
- Restart ADB: `adb kill-server && adb start-server`

### Issue: "Build failed"
**Solutions**:
```bash
flutter clean
flutter pub get
cd android && ./gradlew clean && cd ..
flutter run
```

### Issue: "Firebase not initialized"
**Solutions**:
- Check `google-services.json` is in `android/app/`
- Verify package name matches Firebase project
- Check internet connection

### Issue: "Gradle build failed"
**Solutions**:
- Update Android Studio
- Update Gradle: `android/gradle/wrapper/gradle-wrapper.properties`
- Check Java version (need Java 11+)

## Quick Reference Commands

```bash
# Check Flutter setup
flutter doctor

# Check connected devices
flutter devices

# Install dependencies
flutter pub get

# Run on Chrome (web)
flutter run -d chrome

# Run on connected device
flutter run

# Run on specific device
flutter run -d <device-id>

# Build APK
flutter build apk --debug

# Install APK via ADB
adb install build/app/outputs/flutter-apk/app-debug.apk

# View logs
flutter logs

# Hot reload (while app running)
# Press 'r' in terminal

# Hot restart (while app running)
# Press 'R' in terminal

# Quit app (while running)
# Press 'q' in terminal
```

## Testing Checklist

### Basic Tests
- [ ] App launches without errors
- [ ] Role selection screen appears
- [ ] Can navigate to Seller dashboard
- [ ] Can navigate to Buyer home
- [ ] UI looks correct

### Seller Tests
- [ ] Can add mobile model
- [ ] Can view stock list
- [ ] Low stock alert appears
- [ ] Can create payment plan
- [ ] Can record payment
- [ ] Overdue alerts work

### Buyer Tests
- [ ] Can browse devices
- [ ] Can view device details
- [ ] Recommendations appear
- [ ] Can add review

### Offline Tests
- [ ] Enable airplane mode
- [ ] Seller functions work offline
- [ ] Reconnect internet
- [ ] Data syncs automatically

## Next Steps

1. ✅ Install Flutter
2. ✅ Initialize project
3. ✅ Set up Firebase
4. ✅ Test on web/device
5. ✅ Build APK
6. ✅ Test all features
7. ✅ Fix any bugs
8. ✅ Prepare for production

Happy Testing! 🚀

For more details, see:
- **QUICK_START.md** - Quick 5-minute guide
- **TESTING_GUIDE.md** - Detailed testing instructions
- **SETUP.md** - Complete setup documentation


# Testing Guide - Mobile Shop Management System

## Prerequisites Check

First, verify your Flutter setup:

```bash
flutter doctor
```

This will show what's installed and what's missing. Make sure you have:
- ✅ Flutter SDK
- ✅ Android Studio (for Android development)
- ✅ Chrome (for web testing)
- ✅ VS Code or Android Studio (IDE)

## Part 1: Testing on Laptop

### Option A: Web Testing (Easiest)

1. **Install Dependencies**:
   ```bash
   flutter pub get
   ```

2. **Run on Chrome**:
   ```bash
   flutter run -d chrome
   ```
   This will open the app in Chrome browser. Great for quick testing!

3. **Run in Web Server Mode** (for testing on local network):
   ```bash
   flutter run -d chrome --web-port=8080
   ```

### Option B: Windows Desktop Testing

1. **Enable Windows Desktop Support** (if not already enabled):
   ```bash
   flutter config --enable-windows-desktop
   ```

2. **Run on Windows**:
   ```bash
   flutter run -d windows
   ```

### Option C: Android Emulator on Laptop

1. **Open Android Studio**
   - Go to Tools → Device Manager
   - Click "Create Device"
   - Select a device (e.g., Pixel 5)
   - Download a system image (e.g., Android 13)
   - Click "Finish"

2. **Start the Emulator**:
   - Click the play button next to your device in Device Manager
   - Wait for emulator to boot

3. **Run Flutter App**:
   ```bash
   flutter run
   ```
   Flutter will automatically detect the emulator and install the app.

## Part 2: Testing on Physical Android Device

### Step 1: Enable Developer Options on Android Device

1. **Go to Settings** → **About Phone**
2. **Tap "Build Number" 7 times** (you'll see "You are now a developer!")
3. **Go back** to Settings → **Developer Options**
4. **Enable "USB Debugging"**
5. **Enable "Install via USB"** (if available)

### Step 2: Connect Device via USB

1. **Connect your Android device** to laptop using USB cable
2. **On your phone**, when prompted, tap "Allow USB debugging" and check "Always allow from this computer"
3. **Verify connection**:
   ```bash
   flutter devices
   ```
   You should see your device listed (e.g., "sdk gphone64 arm64")

### Step 3: Run App on Device

```bash
flutter run
```

Flutter will:
- Build the app
- Install it on your device
- Launch it automatically
- Enable hot reload for development

### Step 4: Build APK for Manual Installation

If you want to create an APK file to install manually:

1. **Build Debug APK**:
   ```bash
   flutter build apk --debug
   ```
   APK will be at: `build/app/outputs/flutter-apk/app-debug.apk`

2. **Build Release APK** (for final testing):
   ```bash
   flutter build apk --release
   ```
   APK will be at: `build/app/outputs/flutter-apk/app-release.apk`

3. **Transfer APK to Device**:
   - Copy APK to device via USB (enable File Transfer mode)
   - Or use ADB:
     ```bash
     adb install build/app/outputs/flutter-apk/app-debug.apk
     ```
   - Or email it to yourself and download on device
   - Or use Google Drive/Dropbox

4. **Install on Device**:
   - Open file manager on Android
   - Navigate to APK location
   - Tap the APK file
   - Allow "Install from Unknown Sources" if prompted
   - Tap "Install"

## Part 3: Wireless Debugging (Android 11+)

For wireless testing without USB cable:

1. **Connect device and laptop to same WiFi network**

2. **Enable Wireless Debugging**:
   - Settings → Developer Options → Wireless Debugging
   - Enable it
   - Tap "Pair device with pairing code"
   - Note the IP address and port (e.g., 192.168.1.100:12345)

3. **Connect via ADB**:
   ```bash
   adb pair <IP_ADDRESS>:<PORT>
   ```
   Enter the pairing code when prompted

4. **Connect**:
   ```bash
   adb connect <IP_ADDRESS>:<PORT>
   ```

5. **Verify**:
   ```bash
   flutter devices
   ```

6. **Run app**:
   ```bash
   flutter run
   ```

## Part 4: Firebase Setup for Testing

### Quick Firebase Setup (Required for App to Work)

1. **Create Firebase Project**:
   - Go to https://console.firebase.google.com/
   - Click "Add Project"
   - Enter project name: "mobile-shop-management"
   - Continue through setup

2. **Add Android App**:
   - Click Android icon
   - Package name: `com.example.mobile_shop_management` (or your custom package)
   - Download `google-services.json`
   - Place in: `android/app/google-services.json`

3. **Add Web App** (for web testing):
   - Click Web icon
   - Register app
   - Copy Firebase config
   - We'll add this to the code if needed

4. **Enable Firestore**:
   - Go to Firestore Database
   - Click "Create Database"
   - Start in **test mode** (for development)
   - Choose location

5. **Enable Cloud Functions**:
   - Go to Functions
   - Click "Get Started"
   - Follow setup wizard

### Update Android Configuration

1. **Update `android/app/build.gradle`**:
   ```gradle
   dependencies {
       // Add this line
       implementation platform('com.google.firebase:firebase-bom:32.7.0')
       implementation 'com.google.firebase:firebase-firestore'
   }
   ```

2. **Update `android/build.gradle`**:
   ```gradle
   dependencies {
       classpath 'com.google.gms:google-services:4.4.0'
   }
   ```

3. **Update `android/app/build.gradle`**:
   ```gradle
   apply plugin: 'com.google.gms.google-services'
   ```

## Part 5: Testing Checklist

### Basic Functionality Tests

- [ ] App launches without errors
- [ ] Role selection screen appears
- [ ] Can navigate to Seller dashboard
- [ ] Can navigate to Buyer home
- [ ] Can add a mobile model (Seller)
- [ ] Can view stock list (Seller)
- [ ] Low stock alert appears when quantity < 5
- [ ] Can create payment plan (Seller)
- [ ] Can record payment (Seller)
- [ ] Overdue alert appears (Seller)
- [ ] Can browse devices (Buyer)
- [ ] Can view device details (Buyer)
- [ ] Can add review (Buyer)
- [ ] Recommendations appear (Buyer)

### Offline Testing

1. **Enable Airplane Mode** on device
2. **Test Seller Functions**:
   - [ ] Can view stock list
   - [ ] Can add new mobile model
   - [ ] Can update stock
   - [ ] Can create payment plan
   - [ ] Can record payment

3. **Reconnect to Internet**:
   - [ ] Data syncs automatically
   - [ ] Changes appear in Firebase console

## Troubleshooting

### Device Not Detected

```bash
# Check ADB connection
adb devices

# If device shows as "unauthorized":
# - Unplug and replug USB
# - Check phone for "Allow USB debugging" prompt
# - Revoke USB debugging authorizations on phone and reconnect

# Restart ADB server
adb kill-server
adb start-server
```

### Build Errors

```bash
# Clean build
flutter clean
flutter pub get

# Clear Android build cache
cd android
./gradlew clean
cd ..
```

### Firebase Connection Issues

- Verify `google-services.json` is in correct location
- Check Firebase project settings
- Verify internet connection
- Check Firestore rules allow read/write

### App Crashes on Launch

1. **Check logs**:
   ```bash
   flutter run --verbose
   ```

2. **Check Firebase initialization**:
   - Verify Firebase is properly initialized
   - Check for missing dependencies

3. **Check device compatibility**:
   - Minimum Android version: API 21 (Android 5.0)
   - Check `android/app/build.gradle` for minSdkVersion

## Quick Start Commands

```bash
# 1. Install dependencies
flutter pub get

# 2. Check connected devices
flutter devices

# 3. Run on connected device/emulator
flutter run

# 4. Run on specific device
flutter run -d <device-id>

# 5. Build APK
flutter build apk --debug

# 6. Install APK via ADB
adb install build/app/outputs/flutter-apk/app-debug.apk

# 7. View logs
flutter logs
```

## Tips for Development

1. **Hot Reload**: Press `r` in terminal while app is running to hot reload
2. **Hot Restart**: Press `R` for full restart
3. **Quit**: Press `q` to quit
4. **DevTools**: Press `d` to open DevTools in browser
5. **Performance**: Use `flutter run --profile` for performance testing

## Next Steps

Once testing is complete:
1. Fix any bugs found
2. Test on multiple devices
3. Test offline functionality thoroughly
4. Prepare for production build
5. Set up proper Firebase security rules (not test mode)

Happy Testing! 🚀


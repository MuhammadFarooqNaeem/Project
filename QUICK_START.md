# Quick Start Guide - Get Testing in 5 Minutes

## Step 1: Initialize Flutter Project (If Needed)

If you haven't created the Flutter project structure yet:

```bash
# Create Flutter project (if starting fresh)
flutter create .

# This will create android/, ios/, web/, windows/ folders
```

## Step 2: Install Dependencies

```bash
flutter pub get
```

## Step 3: Test on Web (Fastest - No Device Needed)

```bash
flutter run -d chrome
```

This opens the app in Chrome browser. Perfect for quick testing!

## Step 4: Test on Android Device

### A. Using Android Emulator (On Laptop)

1. **Open Android Studio** → Tools → Device Manager
2. **Create Virtual Device** (if you don't have one)
3. **Start Emulator**
4. **Run**:
   ```bash
   flutter run
   ```

### B. Using Physical Android Device

1. **Enable Developer Options** on your Android phone:
   - Settings → About Phone → Tap "Build Number" 7 times

2. **Enable USB Debugging**:
   - Settings → Developer Options → Enable "USB Debugging"

3. **Connect Phone via USB** to laptop

4. **Verify Connection**:
   ```bash
   flutter devices
   ```
   You should see your device listed.

5. **Run App**:
   ```bash
   flutter run
   ```

## Step 5: Build APK for Manual Installation

If you want to create an APK file to install on any Android device:

```bash
# Build debug APK
flutter build apk --debug

# APK location: build/app/outputs/flutter-apk/app-debug.apk
```

Then:
- Transfer APK to phone (USB, email, cloud storage)
- Open APK file on phone
- Install (allow "Install from Unknown Sources" if prompted)

## Firebase Setup (Required for Full Functionality)

The app needs Firebase to work properly. Quick setup:

1. **Create Firebase Project**: https://console.firebase.google.com/
2. **Add Android App**:
   - Package name: `com.example.mobile_shop_management`
   - Download `google-services.json`
   - Place in: `android/app/google-services.json`
3. **Enable Firestore**: Create database in test mode
4. **Deploy Functions**: `cd functions && npm install && cd .. && firebase deploy --only functions`

## Troubleshooting

### "No devices found"
- Make sure USB debugging is enabled
- Check USB cable connection
- Try: `adb devices` to see if device is detected

### "Build failed"
- Run: `flutter clean && flutter pub get`
- Make sure you have Android SDK installed

### "Firebase not initialized"
- Make sure `google-services.json` is in `android/app/`
- Check Firebase project is created

## Quick Commands Reference

```bash
# Check what devices are available
flutter devices

# Run on specific device
flutter run -d <device-id>

# Run on Chrome (web)
flutter run -d chrome

# Build APK
flutter build apk --debug

# Install APK via ADB
adb install build/app/outputs/flutter-apk/app-debug.apk

# View app logs
flutter logs
```

## Testing Checklist

- [ ] App launches
- [ ] Can select Seller/Buyer role
- [ ] Seller dashboard works
- [ ] Can add mobile model
- [ ] Buyer can browse devices
- [ ] Firebase connection works

For detailed testing instructions, see **TESTING_GUIDE.md**


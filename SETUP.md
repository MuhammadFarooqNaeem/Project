# Mobile Shop Management System - Setup Guide

## Prerequisites

1. **Flutter SDK** (3.0.0 or higher)
   - Download from: https://flutter.dev/docs/get-started/install
   - Verify installation: `flutter doctor`

2. **Firebase Account**
   - Create a project at: https://console.firebase.google.com/
   - Enable Firestore Database
   - Enable Authentication (optional, for seller access)
   - Enable Cloud Functions

3. **Node.js** (18 or higher) - For Cloud Functions
   - Download from: https://nodejs.org/

## Setup Steps

### 1. Clone and Install Dependencies

```bash
# Install Flutter dependencies
flutter pub get

# Install Cloud Functions dependencies
cd functions
npm install
cd ..
```

### 2. Firebase Configuration

#### For Android:
1. In Firebase Console, go to Project Settings
2. Add Android app (package name: `com.example.mobile_shop_management`)
3. Download `google-services.json`
4. Place it in `android/app/`

#### For iOS:
1. In Firebase Console, add iOS app (Bundle ID: `com.example.mobileShopManagement`)
2. Download `GoogleService-Info.plist`
3. Place it in `ios/Runner/`

#### For Web:
1. In Firebase Console, add Web app
2. Copy the Firebase configuration
3. Update `lib/main.dart` with your Firebase config (if needed)

### 3. Firestore Setup

1. In Firebase Console, go to Firestore Database
2. Create database in **production mode** (we'll use custom rules)
3. Deploy Firestore rules:
   ```bash
   firebase deploy --only firestore:rules
   ```
4. Deploy Firestore indexes:
   ```bash
   firebase deploy --only firestore:indexes
   ```

### 4. Cloud Functions Setup

1. Install Firebase CLI:
   ```bash
   npm install -g firebase-tools
   ```

2. Login to Firebase:
   ```bash
   firebase login
   ```

3. Initialize Firebase in your project:
   ```bash
   firebase init
   ```
   - Select: Functions, Firestore
   - Use existing project
   - Select your Firebase project

4. Deploy Cloud Functions:
   ```bash
   firebase deploy --only functions
   ```

### 5. Enable Offline Persistence

Offline persistence is already enabled in `lib/main.dart`. Firestore will automatically cache data locally and sync when connectivity is restored.

### 6. Run the Application

```bash
# For Android
flutter run

# For iOS
flutter run

# For Web
flutter run -d chrome

# For Windows
flutter run -d windows
```

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/                   # Data models
│   ├── mobile_model.dart
│   ├── payment_plan.dart
│   ├── review.dart
│   └── stock_history.dart
├── services/                 # Firebase services
│   ├── firestore_service.dart
│   └── cloud_functions_service.dart
├── providers/                # State management
│   ├── stock_provider.dart
│   ├── payment_provider.dart
│   └── recommendation_provider.dart
├── screens/                  # UI screens
│   ├── auth/
│   │   └── role_selection_screen.dart
│   ├── seller/
│   │   ├── seller_dashboard.dart
│   │   ├── stock_management_screen.dart
│   │   ├── add_mobile_screen.dart
│   │   ├── update_mobile_screen.dart
│   │   ├── stock_history_screen.dart
│   │   ├── payment_management_screen.dart
│   │   ├── create_payment_plan_screen.dart
│   │   └── record_payment_screen.dart
│   └── buyer/
│       ├── buyer_home.dart
│       ├── device_details_screen.dart
│       ├── reviews_screen.dart
│       └── add_review_screen.dart
└── widgets/                  # Reusable widgets (to be added)

functions/
└── index.js                  # Cloud Functions
```

## Features Implemented

### Seller Features ✅
- ✅ Stock Management (Add/Update models)
- ✅ Low Stock Alerts
- ✅ Stock History
- ✅ Installment Payment Records
- ✅ Payment Plan Creation
- ✅ Payment Entry & Reconciliation
- ✅ Overdue Payment Alerts
- ✅ Offline Functionality

### Buyer Features ✅
- ✅ AI Recommendation Engine (Phase 1: Top sellers, Trending, High stock)
- ✅ Device Specifications (via Cloud Function)
- ✅ User Reviews with Purchase Verification
- ✅ Browse Devices
- ✅ Device Details View

## Next Steps

1. **Implement GSM Arena API Integration**
   - Update `functions/index.js` with actual API calls
   - Add API key configuration

2. **Add Authentication**
   - Implement Firebase Authentication for sellers
   - Add login/signup screens

3. **Advanced Recommendations (Phase 2)**
   - Implement collaborative filtering
   - Analyze user viewing patterns

4. **Testing**
   - Add unit tests
   - Add integration tests
   - Test offline functionality

5. **UI/UX Enhancements**
   - Add device images
   - Improve animations
   - Add loading states

## Troubleshooting

### Firebase Connection Issues
- Verify `google-services.json` / `GoogleService-Info.plist` are in correct locations
- Check Firebase project settings
- Verify internet connection

### Cloud Functions Not Working
- Check Firebase CLI is installed and logged in
- Verify functions are deployed: `firebase functions:list`
- Check function logs: `firebase functions:log`

### Offline Not Working
- Verify Firestore persistence is enabled in `main.dart`
- Check device storage permissions
- Clear app data and restart

## Support

For issues or questions, please refer to:
- Flutter Documentation: https://flutter.dev/docs
- Firebase Documentation: https://firebase.google.com/docs
- Project README.md


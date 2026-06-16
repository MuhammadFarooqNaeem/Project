# Mobile Shop Management System (MSMS)

A comprehensive Flutter application for managing mobile shop inventory, sales, installment payments, and customer interactions across iOS, Android, Web, and Windows platforms.

## Technology Stack

- **Frontend**: Flutter (Cross-platform)
- **Backend**: Google Firebase
- **Database**: Firestore (NoSQL)
- **Server Logic**: Firebase Cloud Functions

## Features

### Seller Features
- **Stock Management**: Add/update mobile models, low stock alerts, stock history
- **Installment Payment Records**: Create payment plans, track payments, overdue alerts
- **Offline Support**: Full functionality without internet connection

### Buyer Features
- **AI Recommendation Engine**: Personalized device recommendations
- **Device Specifications**: Detailed specs from GSM Arena
- **User Reviews**: Rate and review purchased devices

## Project Structure

```
lib/
├── main.dart
├── models/          # Data models
├── services/        # Firebase services, API calls
├── providers/       # State management
├── screens/         # UI screens
│   ├── seller/     # Seller interface
│   └── buyer/       # Buyer interface
├── widgets/         # Reusable widgets
└── utils/           # Utilities and helpers
```

## Setup Instructions

1. Install Flutter dependencies:
   ```bash
   flutter pub get
   ```

2. Configure Firebase:
   - Add `google-services.json` (Android) to `android/app/`
   - Add `GoogleService-Info.plist` (iOS) to `ios/Runner/`
   - Configure Firebase project in Firebase Console

3. Run the application:
   ```bash
   flutter run
   ```

## License

This project is for educational purposes.


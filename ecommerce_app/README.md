# Ecommerce App

A Flutter e-commerce application with Firebase integration.

## Features

- User authentication (Login/Signup)
- Product browsing and search
- Shopping cart
- Order management
- Admin panel for product and order management
- Wishlist functionality
- Product reviews and ratings
- Real-time chat support
- Notifications

## Setup

1. Install Flutter dependencies:
   ```bash
   flutter pub get
   ```

2. Configure Firebase:
   - Add your `google-services.json` file to `android/app/`
   - Apply Firestore security rules from `FIRESTORE_RULES_COMPLETE_FINAL.md`

3. Run the app:
   ```bash
   flutter run
   ```

## Building APK

```bash
flutter build apk --release
```

The APK will be located at: `build/app/outputs/flutter-apk/app-release.apk`

## Important Files

- `FIRESTORE_RULES_COMPLETE_FINAL.md` - Complete Firestore security rules (apply these in Firebase Console)

# Mobile Google Sign-In Setup

## Problem
"Continue with Google" button shows "cancelled" or "failed" error.

## Solution

### 1. Create Firebase Project
1. Go to: https://console.firebase.google.com/
2. Create new project: "xaliye-phones-app"
3. Add Android app:
   - Package: `com.example.xaliye_phones`
   - Nickname: "Xaliye Phones"

### 2. Get SHA-1 Fingerprint
```bash
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
```

### 3. Add SHA-1 to Firebase
1. Firebase Console → Project Settings
2. Your apps → Add fingerprint
3. Paste SHA-1 and save

### 4. Download google-services.json
1. Firebase Console → Download google-services.json
2. Replace `android/app/google-services.json`

### 5. Enable Google Sign-In
1. Firebase Console → Authentication
2. Sign-in method → Google → Enable
3. Add support email

### 6. Test
```bash
flutter clean
flutter pub get
flutter run
```

## Current Status
- ✅ Google Services plugin added
- ✅ Firebase dependencies added
- ✅ Internet permissions added
- ✅ Mobile Google Sign-In implementation
- ✅ Role-based logic implemented
- ✅ Appeal system implemented
- ⚠️ Need real `google-services.json` file
- ⚠️ Need Firebase project setup


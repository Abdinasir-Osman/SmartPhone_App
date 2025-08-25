# OAuth Google Sign-In Setup

## Backend Configuration

### 1. Environment Variables
Add these to your backend `.env` file:
```env
GOOGLE_CLIENT_ID=your_google_client_id
GOOGLE_CLIENT_SECRET=your_google_client_secret
GOOGLE_REDIRECT_URI=http://localhost:8000/auth/google/callback
GOOGLE_JAVASCRIPT_ORIGIN=http://localhost:3000
FRONTEND_URL=http://localhost:3000
```

### 2. Google Cloud Console Setup
1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create a new project or select existing one
3. Enable Google+ API
4. Go to Credentials → Create Credentials → OAuth 2.0 Client ID
5. Application type: Web application
6. Authorized redirect URIs: `http://localhost:8000/auth/google/callback`
7. Authorized JavaScript origins: `http://localhost:3000`

### 3. Backend Endpoints
Your backend already has these endpoints:
- `GET /auth/google/login` - Starts OAuth flow
- `GET /auth/google/callback` - Handles OAuth callback
- `POST /auth/verify-otp` - Verifies OTP
- `POST /auth/resend-otp` - Resends OTP

## Flutter App Configuration

### 1. Dependencies
The app now uses:
- `url_launcher` - Opens OAuth URL in browser
- `shared_preferences` - Stores user data

### 2. OAuth Flow
1. User clicks "Continue with Google"
2. App opens `http://localhost:8000/auth/google/login` in browser
3. Backend redirects to Google OAuth
4. User signs in with Google
5. Google redirects back to backend callback
6. Backend processes user data and redirects to frontend
7. App handles the callback and stores user data

### 3. User Flow
- **New user**: Gets OTP email, must verify
- **Existing active user**: Gets JWT token, logged in
- **Inactive user**: Gets OTP email, must verify

## Testing

### 1. Start Backend
```bash
cd backend
uvicorn main:app --reload --host 0.0.0.0 --port 8000
```

### 2. Start Flutter App
```bash
flutter clean
flutter pub get
flutter run
```

### 3. Test OAuth Flow
1. Click "Continue with Google"
2. Browser opens with Google login
3. Sign in with Google account
4. Check if redirected back to app

## Current Status
- ✅ OAuth implementation complete
- ✅ Backend endpoints ready
- ✅ Flutter app configured
- ⚠️ Need Google Cloud Console setup
- ⚠️ Need environment variables


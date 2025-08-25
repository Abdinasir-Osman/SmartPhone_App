# Login System with OTP Verification and Role-Based Navigation

## Overview
System-ka login-ka cusub wuxuu u baahan yahay in user-ka uu galo email-ka iyo password-ka, kadibna uu u dhaqaaqo qaybta OTP-ga hadday account-ka uusan active ahayn, ka dibna uu galo markaasna toos loo geeyo qaybta uu leeyahay iyadoo la eegayo role-kiisa.

## Features

### 1. Login Flow
- User-ka wuxuu galayaa email-ka iyo password-ka
- System-ku wuxuu check garaynayaa in account-ka uu active yahay
- Haddii uusan active ahayn, wuxuu u dhaqaaqayaa qaybta OTP-ga
- Ka dib OTP verification, wuxuu u dhaqaaqayaa dashboard-ka ku haboon role-kiisa

### 2. OTP Verification
- User-ka wuxuu helayaa OTP code email-ka ku saabsan
- Wuxuu galayaa OTP-ga qaybta verification-ka
- Ka dib successful verification, wuxuu u dhaqaaqayaa dashboard-ka ku haboon

### 3. Role-Based Navigation
System-ku wuxuu u dhaqaaqayaa users-ka dashboard-ka ku haboon role-kiisa:

- **User (role: "user")** → UserMainWithDrawer (Blue theme, user features)
- **Admin (role: "admin")** → AdminDashboard (Orange theme, admin features)
- **Super Admin (role: "superadmin")** → SuperAdminDashboard (Purple theme, super admin features)
- **Guest** → MainNavPage (Login/Signup navigation)

## File Structure

### Core Files
- `lib/pages/login_page.dart` - Login page with OTP redirect logic
- `lib/pages/otp_page.dart` - OTP verification page with role-based navigation
- `lib/services/auth_service.dart` - Authentication service with role management
- `lib/services/role_management_service.dart` - Role management service
- `lib/navigation/app_router.dart` - Role-based routing system

### Key Changes

#### Login Page (`login_page.dart`)
```dart
// Check for account not active
if (result['status'] == 'account_not_active') {
  setState(() {
    error = 'Account is not active. Please verify your email with OTP.';
  });
  
  // Navigate to OTP page after showing error
  Future.delayed(const Duration(seconds: 2), () {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => OtpPage(
          email: emailController.text.trim(),
          onLoginStateChanged: widget.onLoginStateChanged,
        ),
      ),
    );
  });
}
```

#### Auth Service (`auth_service.dart`)
```dart
// Check for account not active
} else if (response.statusCode == 401) {
  final data = json.decode(response.body);
  if (data['message']?.toString().toLowerCase().contains('not active') == true ||
      data['message']?.toString().toLowerCase().contains('inactive') == true) {
    return {'success': false, 'status': 'account_not_active', 'message': 'Account is not active'};
  }
  return {'success': false, 'message': data['message'] ?? 'Login failed'};
}
```

#### OTP Page (`otp_page.dart`)
```dart
// Navigate to appropriate dashboard based on user role
Future.delayed(const Duration(seconds: 1), () {
  RoleManagementService.navigateToAppropriateDashboard(
    context: context,
    onLoginStateChanged: widget.onLoginStateChanged ?? () {},
  );
});
```

#### Role Management Service (`role_management_service.dart`)
```dart
static Future<Widget> getAppropriateDashboard({
  required VoidCallback onLoginStateChanged,
}) async {
  final role = await getCurrentUserRole();
  
  switch (role) {
    case UserRole.superadmin:
      return SuperAdminDashboard(onLoginStateChanged: onLoginStateChanged);
    case UserRole.admin:
      return AdminDashboard(onLoginStateChanged: onLoginStateChanged);
    case UserRole.user:
      return UserMainWithDrawer(onLoginStateChanged: onLoginStateChanged);
    case UserRole.guest:
    default:
      return MainNavPage(isLoggedIn: false, onLoginStateChanged: onLoginStateChanged);
  }
}
```

## API Response Handling

### Login API Responses
- **200 OK**: Login successful, user role determined
- **401 Unauthorized**: Account not active, redirect to OTP
- **422 Unprocessable Entity**: OTP required

### OTP API Responses
- **200 OK**: OTP verified, user role determined and stored
- **400 Bad Request**: Invalid OTP

## Token Management

System-ku wuxuu isticmaalaayaa different tokens based on user role:

- `access_token` - Regular users
- `admin_token` - Admin users  
- `superadmin_token` - Super admin users

## Usage

### For Users
1. Gal email-ka iyo password-ka
2. Haddii account-ka uusan active ahayn, wuxuu helayaa message
3. U dhaqaaq qaybta OTP-ga
4. Gal OTP-ka ka dibna u dhaqaaq dashboard-ka ku haboon

### For Developers
```dart
// Check user role
final role = await RoleManagementService.getCurrentUserRole();

// Navigate to appropriate dashboard
RoleManagementService.navigateToAppropriateDashboard(
  context: context,
  onLoginStateChanged: () {},
);

// Check if user is admin
final isAdmin = await RoleManagementService.isAdmin();
```

## Backend Requirements

Backend-ka wuxuu u baahan yahay inuu return garayno:

### Login Response
```json
{
  "access_token": "token_here",
  "role": "user|admin|superadmin",
  "message": "Login successful"
}
```

### OTP Response
```json
{
  "access_token": "token_here", 
  "role": "user|admin|superadmin",
  "message": "OTP verified successfully"
}
```

### Error Responses
```json
{
  "message": "Account is not active",
  "status": "inactive"
}
```

```json
{
  "message": "OTP verification required",
  "status": "otp_required"
}
```

## Testing

1. Test login with inactive account
2. Test OTP verification flow
3. Test role-based navigation
4. Test token management
5. Test error handling

## Security Features

- Role-based access control
- Token-based authentication
- OTP verification for inactive accounts
- Secure token storage in SharedPreferences
- Automatic token cleanup on logout 
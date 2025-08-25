# Sacid App Settings System

## Overview

The Sacid App Settings System is a comprehensive, role-based settings management system that provides different levels of access and functionality for users, admins, and super admins. The system is built with Flutter and follows modern UI/UX practices.

## Features

### 🎯 Role-Based Access Control
- **User**: Basic settings and personal preferences
- **Admin**: User management and analytics
- **Super Admin**: System-wide settings and admin management

### 📱 Settings Categories

#### 1. Notifications
- Push Notifications (`Push_Notifications.dart`)
- Email Notifications (`Email_Notifications.dart`)

#### 2. Appearance
- Language Settings (`Language.dart`)
- Dark Mode Settings (`Dark_Mode.dart`)

#### 3. Security
- Change Password (`Change_Password.dart`)
- Privacy Settings (`Privacy_Settings.dart`)

#### 4. Data & Storage
- Clear Cache (`Clear_Cache.dart`)
- Download Data (`Download_Data.dart`)

#### 5. Support
- Help Center (`Help_Center.dart`)
- Send Feedback (`Send_Feedback.dart`)
- About (`About.dart`)

## File Structure

```
lib/
├── pages/
│   ├── profile_setting.dart              # Main settings entry point
│   ├── notifications/
│   │   ├── Push_Notifications.dart
│   │   └── Email_Notifications.dart
│   ├── appearance/
│   │   ├── Language.dart
│   │   └── Dark_Mode.dart
│   ├── security/
│   │   ├── Change_Password.dart
│   │   └── Privacy_Settings.dart
│   ├── data_storage/
│   │   ├── Clear_Cache.dart
│   │   └── Download_Data.dart
│   └── support/
│       ├── Help_Center.dart
│       ├── Send_Feedback.dart
│       └── About.dart
├── services/
│   ├── settings_api.dart                 # API service for settings
│   └── settings_service.dart            # Local settings service
├── context/
│   └── settings_provider.dart           # State management
└── models/
    └── settings_model.dart              # Settings data model
```

## API Endpoints

### User Settings
- `GET /settings/user` - Get user settings
- `PUT /settings/user` - Update user settings
- `PATCH /settings/user/{key}` - Update specific setting

### Admin Settings
- `GET /settings/admin` - Get admin settings
- `PUT /settings/admin` - Update admin settings

### Super Admin Settings
- `GET /settings/super-admin` - Get super admin settings
- `PUT /settings/super-admin` - Update super admin settings

### Specialized Settings
- `GET /settings/notifications` - Get notification settings
- `PUT /settings/notifications` - Update notification settings
- `GET /settings/privacy` - Get privacy settings
- `PUT /settings/privacy` - Update privacy settings
- `GET /settings/appearance` - Get appearance settings
- `PUT /settings/appearance` - Update appearance settings
- `GET /settings/security` - Get security settings
- `PUT /settings/security` - Update security settings
- `GET /settings/data-storage` - Get data storage settings
- `PUT /settings/data-storage` - Update data storage settings

### Utility Endpoints
- `POST /settings/clear-cache` - Clear app cache
- `POST /settings/download-data` - Download user data
- `DELETE /settings/delete-account` - Delete user account
- `GET /settings/user-role` - Get user role and permissions
- `GET /settings/languages` - Get available languages
- `GET /settings/themes` - Get available themes
- `POST /settings/feedback` - Send feedback

## Usage

### 1. Main Settings Page
```dart
Navigator.pushNamed(context, '/profile-settings');
```

### 2. Individual Settings Pages
```dart
// Notifications
Navigator.pushNamed(context, '/push-notifications');
Navigator.pushNamed(context, '/email-notifications');

// Appearance
Navigator.pushNamed(context, '/language-settings');
Navigator.pushNamed(context, '/dark-mode-settings');

// Security
Navigator.pushNamed(context, '/change-password');
Navigator.pushNamed(context, '/privacy-settings');

// Data & Storage
Navigator.pushNamed(context, '/clear-cache');
Navigator.pushNamed(context, '/download-data');

// Support
Navigator.pushNamed(context, '/help-center');
Navigator.pushNamed(context, '/send-feedback');
Navigator.pushNamed(context, '/about');
```

### 3. API Integration
```dart
// Get user settings
final settings = await SettingsApi.getUserSettings();

// Update specific setting
await SettingsApi.updateSetting('dark_mode', true);

// Check permissions
final hasPermission = await SettingsApi.hasPermission('admin_settings');
```

## Role-Based Features

### User Features
- ✅ Personal profile settings
- ✅ Notification preferences
- ✅ Appearance customization
- ✅ Security settings
- ✅ Data management
- ✅ Support access

### Admin Features
- ✅ All user features
- ✅ User management
- ✅ Analytics and reports
- ✅ Content moderation
- ✅ Order management

### Super Admin Features
- ✅ All admin features
- ✅ Admin account management
- ✅ System-wide settings
- ✅ Database management
- ✅ API configuration
- ✅ Security policies

## UI Components

### Common Components
- `_buildSectionTitle()` - Section headers
- `_buildSettingsCard()` - Card containers
- `_buildSettingTile()` - Setting items
- `_buildDivider()` - Visual separators

### Form Components
- `_buildTextField()` - Text input fields
- `_buildPasswordField()` - Password input fields
- `_buildDropdown()` - Dropdown selections

### Dialog Components
- `_showConfirmationDialog()` - Confirmation dialogs
- `_showColorPicker()` - Color selection
- `_showHelpDialog()` - Help information

## State Management

### SettingsProvider
The `SettingsProvider` manages the global state of settings:

```dart
class SettingsProvider extends ChangeNotifier {
  SettingsModel _settings;
  bool _isLoading;
  String? _error;

  // Getters
  SettingsModel get settings => _settings;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Methods
  Future<void> loadSettings();
  Future<void> updateSettings(SettingsModel newSettings);
  Future<void> updatePushNotifications(bool value);
  Future<void> updateEmailNotifications(bool value);
  Future<void> updateDarkMode(bool value);
  Future<void> updateLanguage(String language);
  Future<void> updateBiometricLogin(bool value);
  Future<bool> changePassword({...});
  Future<void> clearCache();
  Future<void> downloadData();
}
```

## Data Models

### SettingsModel
```dart
class SettingsModel {
  final bool pushNotifications;
  final bool emailNotifications;
  final bool darkMode;
  final String language;
  final bool biometricLogin;
  final String? profileImage;
  final String fullName;
  final String email;
  final String role;
  final String phone;

  // Methods
  factory SettingsModel.fromJson(Map<String, dynamic> json);
  Map<String, dynamic> toJson();
  SettingsModel copyWith({...});
}
```

## Error Handling

The system includes comprehensive error handling:

1. **Network Errors**: Graceful fallback to local storage
2. **Validation Errors**: User-friendly error messages
3. **Permission Errors**: Role-based access control
4. **API Errors**: Retry mechanisms and error reporting

## Security Features

- 🔐 Token-based authentication
- 🛡️ Role-based access control
- 🔒 Secure password change
- 🚫 Account deletion with confirmation
- 📱 Biometric authentication support
- 🔐 Privacy settings management

## Performance Optimizations

- 📦 Local storage caching
- 🔄 Incremental updates
- 🎯 Lazy loading of settings
- 💾 Efficient data models
- ⚡ Optimized API calls

## Testing

### Unit Tests
```dart
// Test settings model
test('SettingsModel.fromJson should parse correctly', () {
  final json = {'push_notifications': true, 'dark_mode': false};
  final settings = SettingsModel.fromJson(json);
  expect(settings.pushNotifications, true);
  expect(settings.darkMode, false);
});
```

### Widget Tests
```dart
// Test settings page
testWidgets('Settings page should display correctly', (tester) async {
  await tester.pumpWidget(MaterialApp(home: ProfileSettingPage()));
  expect(find.text('Settings'), findsOneWidget);
});
```

## Deployment

### Production Checklist
- [ ] API endpoints configured
- [ ] Error handling implemented
- [ ] Role permissions set
- [ ] UI/UX reviewed
- [ ] Performance tested
- [ ] Security audited

### Environment Variables
```env
API_BASE_URL=https://api.sacid.com
SETTINGS_CACHE_DURATION=3600
MAX_SETTINGS_RETRIES=3
```

## Contributing

1. Follow the existing code structure
2. Add proper error handling
3. Include unit tests
4. Update documentation
5. Follow Flutter best practices

## Support

For technical support or questions about the settings system:
- 📧 Email: dev@sacid.com
- 📱 App: Settings > Support > Send Feedback
- 📖 Documentation: This README

---

**Version**: 1.0.0  
**Last Updated**: January 15, 2024  
**Maintainer**: Sacid Technologies 
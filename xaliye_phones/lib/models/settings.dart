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

  SettingsModel({
    required this.pushNotifications,
    required this.emailNotifications,
    required this.darkMode,
    required this.language,
    required this.biometricLogin,
    this.profileImage,
    required this.fullName,
    required this.email,
    required this.role,
    required this.phone,
  });

  factory SettingsModel.fromJson(Map<String, dynamic> json) {
    return SettingsModel(
      pushNotifications: json['push_notifications'] ?? false,
      emailNotifications: json['email_notifications'] ?? false,
      darkMode: json['dark_mode'] ?? false,
      language: json['language'] ?? 'en',
      biometricLogin: json['biometric_login'] ?? false,
      profileImage: json['profile_image'],
      fullName: json['full_name'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'user',
      phone: json['phone'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'push_notifications': pushNotifications,
      'email_notifications': emailNotifications,
      'dark_mode': darkMode,
      'language': language,
      'biometric_login': biometricLogin,
      'profile_image': profileImage,
      'full_name': fullName,
      'email': email,
      'role': role,
      'phone': phone,
    };
  }

  SettingsModel copyWith({
    bool? pushNotifications,
    bool? emailNotifications,
    bool? darkMode,
    String? language,
    bool? biometricLogin,
    String? profileImage,
    String? fullName,
    String? email,
    String? role,
    String? phone,
  }) {
    return SettingsModel(
      pushNotifications: pushNotifications ?? this.pushNotifications,
      emailNotifications: emailNotifications ?? this.emailNotifications,
      darkMode: darkMode ?? this.darkMode,
      language: language ?? this.language,
      biometricLogin: biometricLogin ?? this.biometricLogin,
      profileImage: profileImage ?? this.profileImage,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      role: role ?? this.role,
      phone: phone ?? this.phone,
    );
  }
}

class NotificationModel {
  final int id;
  final String title;
  final String body;
  final String status;
  final String timestamp;
  final String? notificationType;

  NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.status,
    required this.timestamp,
    this.notificationType,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'],
      title: json['title'],
      body: json['body'],
      status: json['status'],
      timestamp: json['timestamp'],
      notificationType: json['notification_type'],
    );
  }
}

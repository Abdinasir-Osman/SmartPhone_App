class Admin {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String role; // 'admin' or 'superadmin'
  final String? profileImage;
  final DateTime createdAt;
  final DateTime? lastLogin;
  final bool isActive;
  final List<String> permissions;

  Admin({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    required this.role,
    this.profileImage,
    required this.createdAt,
    this.lastLogin,
    this.isActive = true,
    this.permissions = const [],
  });

  factory Admin.fromJson(Map<String, dynamic> json) {
    print('DEBUG: Admin.fromJson called with: $json');
    print('DEBUG: All available fields: ${json.keys.toList()}');

    // Backend uses 'full_name' instead of 'name'
    String name =
        json['full_name']?.toString() ?? json['name']?.toString() ?? '';

    // Try different possible field names for phone
    String? phone;
    if (json['phone'] != null &&
        json['phone'].toString().isNotEmpty &&
        json['phone'].toString() != 'null') {
      phone = json['phone'].toString();
    } else if (json['phone_number'] != null &&
        json['phone_number'].toString().isNotEmpty &&
        json['phone_number'].toString() != 'null') {
      phone = json['phone_number'].toString();
    } else if (json['mobile'] != null &&
        json['mobile'].toString().isNotEmpty &&
        json['mobile'].toString() != 'null') {
      phone = json['mobile'].toString();
    } else if (json['contact'] != null &&
        json['contact'].toString().isNotEmpty &&
        json['contact'].toString() != 'null') {
      phone = json['contact'].toString();
    }

    // Try different possible field names for profile image
    String? profileImage;
    if (json['profile_image'] != null &&
        json['profile_image'].toString().isNotEmpty &&
        json['profile_image'].toString() != 'null') {
      profileImage = json['profile_image'].toString();
    } else if (json['avatar'] != null &&
        json['avatar'].toString().isNotEmpty &&
        json['avatar'].toString() != 'null') {
      profileImage = json['avatar'].toString();
    } else if (json['image'] != null &&
        json['image'].toString().isNotEmpty &&
        json['image'].toString() != 'null') {
      profileImage = json['image'].toString();
    } else if (json['photo'] != null &&
        json['photo'].toString().isNotEmpty &&
        json['photo'].toString() != 'null') {
      profileImage = json['photo'].toString();
    } else if (json['picture'] != null &&
        json['picture'].toString().isNotEmpty &&
        json['picture'].toString() != 'null') {
      profileImage = json['picture'].toString();
    }

    print(
        'DEBUG: Extracted name: "$name", phone: "$phone", profileImage: "$profileImage"');

    return Admin(
      id: json['id']?.toString() ?? '',
      name: name,
      email: json['email']?.toString() ?? '',
      phone: phone,
      role: json['role']?.toString() ?? 'admin',
      profileImage: profileImage,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      lastLogin: json['last_login'] != null
          ? DateTime.parse(json['last_login'])
          : null,
      isActive: json['is_active'] ?? json['status'] == 'active' ?? true,
      permissions: (json['permissions'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'role': role,
      'profile_image': profileImage,
      'created_at': createdAt.toIso8601String(),
      'last_login': lastLogin?.toIso8601String(),
      'is_active': isActive,
      'permissions': permissions,
    };
  }

  bool get isSuperAdmin => role == 'superadmin';
  bool get isAdmin => role == 'admin';

  bool hasPermission(String permission) {
    return permissions.contains(permission) || isSuperAdmin;
  }

  String get displayName => name.isNotEmpty ? name : email;

  String get initials {
    if (name.isNotEmpty) {
      List<String> nameParts = name.split(' ');
      if (nameParts.length >= 2) {
        return '${nameParts[0][0]}${nameParts[1][0]}'.toUpperCase();
      } else {
        return name.substring(0, 1).toUpperCase();
      }
    }
    return email.substring(0, 1).toUpperCase();
  }

  Admin copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? role,
    String? profileImage,
    DateTime? createdAt,
    DateTime? lastLogin,
    bool? isActive,
    List<String>? permissions,
  }) {
    return Admin(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      profileImage: profileImage ?? this.profileImage,
      createdAt: createdAt ?? this.createdAt,
      lastLogin: lastLogin ?? this.lastLogin,
      isActive: isActive ?? this.isActive,
      permissions: permissions ?? this.permissions,
    );
  }
}

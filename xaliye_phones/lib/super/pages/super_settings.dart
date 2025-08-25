import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../colors.dart';
import '../../models/admin.dart';
import '../../admin/pages/edit_profile.dart';
import '../../admin/pages/change_password.dart';
import 'super_edit_profile.dart';

class SuperSettings extends StatefulWidget {
  final Admin? superAdmin;
  final VoidCallback? onLoginStateChanged;

  const SuperSettings({
    super.key,
    this.superAdmin,
    this.onLoginStateChanged,
  });

  @override
  State<SuperSettings> createState() => _SuperSettingsState();
}

class _SuperSettingsState extends State<SuperSettings> {
  Admin? currentSuperAdmin;

  @override
  void initState() {
    super.initState();
    _loadSuperAdminData();
  }

  Future<void> _loadSuperAdminData() async {
    final prefs = await SharedPreferences.getInstance();
    final superAdminData = prefs.getString('superadmin_data');

    if (superAdminData != null) {
      try {
        final adminMap = Map<String, dynamic>.from(
          json.decode(superAdminData) as Map,
        );
        setState(() {
          currentSuperAdmin = Admin.fromJson(adminMap);
        });
      } catch (e) {
        print('Error loading superadmin data: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.light,
      appBar: AppBar(
        title: const Text(
          'Settings',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: AppColors.dark,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // User Profile Card
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // Profile Image
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: AppColors.primary.withOpacity(0.1),
                      backgroundImage: currentSuperAdmin?.profileImage != null
                          ? NetworkImage(currentSuperAdmin!.profileImage!)
                          : null,
                      child: currentSuperAdmin?.profileImage == null
                          ? Icon(
                              Icons.person,
                              size: 50,
                              color: AppColors.primary,
                            )
                          : null,
                    ),
                    const SizedBox(height: 16),

                    // SuperAdmin Name
                    Text(
                      currentSuperAdmin?.name ?? 'Super Admin',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.dark,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // SuperAdmin Email
                    Text(
                      currentSuperAdmin?.email ?? 'superadmin@example.com',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 8),

                    // SuperAdmin Role Badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'SUPER ADMIN',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Settings Options
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  // Edit Profile Card
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.edit,
                        color: AppColors.primary,
                        size: 24,
                      ),
                    ),
                    title: const Text(
                      'Edit Profile',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: const Text(
                      'Update your personal information',
                      style: TextStyle(fontSize: 14),
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios,
                      color: AppColors.primary,
                    ),
                    onTap: () {
                      if (currentSuperAdmin != null) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SuperEditProfile(
                              superAdmin: currentSuperAdmin!,
                            ),
                          ),
                        );
                      }
                    },
                  ),

                  const Divider(height: 1),

                  // Change Password Card
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.lock,
                        color: AppColors.primary,
                        size: 24,
                      ),
                    ),
                    title: const Text(
                      'Change Password',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: const Text(
                      'Update your password',
                      style: TextStyle(fontSize: 14),
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios,
                      color: AppColors.primary,
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ChangePassword(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // App Info Card
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'App Information',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: AppColors.dark,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildInfoRow('App Version', '1.0.0'),
                    _buildInfoRow('Build Number', '1'),
                    _buildInfoRow('Platform', 'Android/iOS'),
                    _buildInfoRow('Last Updated', '2024'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.dark,
            ),
          ),
        ],
      ),
    );
  }
}

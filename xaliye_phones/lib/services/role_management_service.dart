import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import '../navigation/app_router.dart';
import '../admin/pages/admin_dashboard.dart';
import '../super/pages/super_admin_dashboard.dart';
import '../users/pages/user_main_with_drawer.dart';
import '../pages/main_nav_page.dart';

class RoleManagementService {
  static Future<UserRole> getCurrentUserRole() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Check for different token types in order of priority
      final superAdminToken = prefs.getString('superadmin_token');
      final adminToken = prefs.getString('admin_token');
      final userToken = prefs.getString('access_token');

      if (superAdminToken != null && superAdminToken.isNotEmpty) {
        return UserRole.superadmin;
      } else if (adminToken != null && adminToken.isNotEmpty) {
        return UserRole.admin;
      } else if (userToken != null && userToken.isNotEmpty) {
        return UserRole.user;
      }

      return UserRole.guest;
    } catch (e) {
      print('Error getting current user role: $e');
      return UserRole.guest;
    }
  }

  static Future<Widget> getAppropriateDashboard({
    required VoidCallback onLoginStateChanged,
  }) async {
    final role = await getCurrentUserRole();

    switch (role) {
      case UserRole.superadmin:
        return SuperAdminDashboard(
          onLoginStateChanged: onLoginStateChanged,
        );
      case UserRole.admin:
        return AdminDashboard(
          onLoginStateChanged: onLoginStateChanged,
        );
      case UserRole.user:
        return UserMainWithDrawer(
          onLoginStateChanged: onLoginStateChanged,
        );
      case UserRole.guest:
      default:
        return MainNavPage(
          isLoggedIn: false,
          onLoginStateChanged: onLoginStateChanged,
        );
    }
  }

  static Future<void> navigateToAppropriateDashboard({
    required BuildContext context,
    required VoidCallback onLoginStateChanged,
  }) async {
    final dashboard = await getAppropriateDashboard(
      onLoginStateChanged: onLoginStateChanged,
    );

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => dashboard),
      (route) => false,
    );
  }

  static Future<bool> isUserActive() async {
    final role = await getCurrentUserRole();
    return role != UserRole.guest;
  }

  static Future<bool> isAdmin() async {
    final role = await getCurrentUserRole();
    return role == UserRole.admin || role == UserRole.superadmin;
  }

  static Future<bool> isSuperAdmin() async {
    final role = await getCurrentUserRole();
    return role == UserRole.superadmin;
  }

  static Future<void> clearAllTokens() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('access_token');
      await prefs.remove('admin_token');
      await prefs.remove('superadmin_token');
      print('DEBUG: All tokens cleared successfully');
    } catch (e) {
      print('ERROR: Failed to clear tokens: $e');
    }
  }

  static String getRoleDisplayName(UserRole role) {
    switch (role) {
      case UserRole.superadmin:
        return 'Super Admin';
      case UserRole.admin:
        return 'Admin';
      case UserRole.user:
        return 'User';
      case UserRole.guest:
      default:
        return 'Guest';
    }
  }

  static Color getRoleColor(UserRole role) {
    switch (role) {
      case UserRole.superadmin:
        return Colors.purple;
      case UserRole.admin:
        return Colors.red;
      case UserRole.user:
        return Colors.blue;
      case UserRole.guest:
      default:
        return Colors.grey;
    }
  }
}

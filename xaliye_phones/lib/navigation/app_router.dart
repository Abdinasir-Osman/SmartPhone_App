import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xaliye_phones/super/pages/super_admin_dashboard.dart';
import '../users/pages/user_main_with_drawer.dart';
import '../admin/pages/admin_dashboard.dart';
import '../pages/main_nav_page.dart';

enum UserRole {
  guest,
  user,
  admin,
  superadmin,
}

class AppRouter extends StatefulWidget {
  final VoidCallback? onLoginStateChanged;

  const AppRouter({
    super.key,
    this.onLoginStateChanged,
  });

  @override
  State<AppRouter> createState() => _AppRouterState();
}

class _AppRouterState extends State<AppRouter> {
  UserRole currentRole = UserRole.guest;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _determineUserRole();
  }

  Future<void> _determineUserRole() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Check for different token types in order of priority
      final superAdminToken = prefs.getString('superadmin_token');
      final adminToken = prefs.getString('admin_token');
      final userToken = prefs.getString('access_token');

      UserRole role = UserRole.guest;

      if (superAdminToken != null && superAdminToken.isNotEmpty) {
        role = UserRole.superadmin;
      } else if (adminToken != null && adminToken.isNotEmpty) {
        role = UserRole.admin;
      } else if (userToken != null && userToken.isNotEmpty) {
        role = UserRole.user;
      }

      if (mounted) {
        setState(() {
          currentRole = role;
          isLoading = false;
        });
      }
    } catch (e) {
      print('Error determining user role: $e');
      if (mounted) {
        setState(() {
          currentRole = UserRole.guest;
          isLoading = false;
        });
      }
    }
  }

  void _refreshRole() {
    if (mounted) {
      setState(() {
        isLoading = true;
      });
      _determineUserRole();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    // Route users based on their role with specific sidebars
    switch (currentRole) {
      case UserRole.superadmin:
        // Users with "role": "superadmin" → Super Admin Dashboard with super_sidebar.dart
        return SuperAdminDashboard(
          onLoginStateChanged: _refreshRole,
        );
      case UserRole.admin:
        // Users with "role": "admin" → Admin Dashboard with admin_sidebar.dart
        return AdminDashboard(
          onLoginStateChanged: _refreshRole,
        );
      case UserRole.user:
        // Users with "role": "user" → User Dashboard with user_sidebar.dart
        return UserMainWithDrawer(
          onLoginStateChanged: _refreshRole,
        );
      case UserRole.guest:
      default:
        // Users with "role": "guest" → Main navigation (login/signup)
        return MainNavPage(
          isLoggedIn: false,
          onLoginStateChanged: _refreshRole,
        );
    }
  }
}

/*
 * ROLE-BASED SIDEBAR ROUTING SYSTEM
 * 
 * This system routes users to different dashboards and sidebars based on their role:
 * 
 * 1. Users with "role": "user" → user_sidebar.dart (Blue theme, user features)
 * 2. Users with "role": "admin" → admin_sidebar.dart (Orange theme, admin features) 
 * 3. Users with "role": "superadmin" → super_admin_sidebar.dart (Purple theme, super admin features)
 * 4. Users with "role": "guest" → main_nav_page.dart (Login/Signup navigation)
 * 
 * The role is determined from the backend API response and stored in SharedPreferences
 * with different token keys (access_token, admin_token, superadmin_token).
 */

// Service class for role management
class RoleService {
  static Future<UserRole> getCurrentRole() async {
    try {
      final prefs = await SharedPreferences.getInstance();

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
      print('Error getting current role: $e');
      return UserRole.guest;
    }
  }

  static Future<bool> hasRole(UserRole role) async {
    final currentRole = await getCurrentRole();
    return currentRole == role;
  }

  static Future<bool> hasAnyRole(List<UserRole> roles) async {
    final currentRole = await getCurrentRole();
    return roles.contains(currentRole);
  }

  static Future<bool> isAuthenticated() async {
    final role = await getCurrentRole();
    return role != UserRole.guest;
  }

  static Future<bool> isAdmin() async {
    return await hasAnyRole([UserRole.admin, UserRole.superadmin]);
  }

  static Future<bool> isSuperAdmin() async {
    return await hasRole(UserRole.superadmin);
  }

  static Future<void> logout() async {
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

  static Future<void> setUserToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('access_token', token);
    // Remove other tokens to ensure clean state
    await prefs.remove('admin_token');
    await prefs.remove('superadmin_token');
  }

  static Future<void> setAdminToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('admin_token', token);
    // Remove other tokens to ensure clean state
    await prefs.remove('access_token');
    await prefs.remove('superadmin_token');
  }

  static Future<void> setSuperAdminToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('superadmin_token', token);
    // Remove other tokens to ensure clean state
    await prefs.remove('access_token');
    await prefs.remove('admin_token');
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

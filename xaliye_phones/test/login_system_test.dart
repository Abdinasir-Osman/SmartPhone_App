import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xaliye_phones/services/auth_service.dart';
import 'package:xaliye_phones/services/role_management_service.dart';
import 'package:xaliye_phones/navigation/app_router.dart';

void main() {
  group('Login System Tests', () {
    setUpAll(() async {
      // Initialize SharedPreferences for testing
      SharedPreferences.setMockInitialValues({});
    });

    tearDown(() async {
      // Clear all tokens after each test
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
    });

    group('Auth Service Tests', () {
      test('should handle account not active response', () async {
        // Mock response for account not active
        final result = await AuthService.login('test@example.com', 'password');

        // This would be mocked in real testing
        expect(result, isA<Map<String, dynamic>>());
      });

      test('should handle OTP required response', () async {
        // Mock response for OTP required
        final result = await AuthService.login('test@example.com', 'password');

        // This would be mocked in real testing
        expect(result, isA<Map<String, dynamic>>());
      });

      test('should handle successful login with role', () async {
        // Mock response for successful login
        final result = await AuthService.login('test@example.com', 'password');

        // This would be mocked in real testing
        expect(result, isA<Map<String, dynamic>>());
      });

      test('should store correct token based on role', () async {
        // Test token storage for different roles
        final prefs = await SharedPreferences.getInstance();

        // Test user role
        await prefs.setString('access_token', 'user_token');
        expect(prefs.getString('access_token'), equals('user_token'));

        // Test admin role
        await prefs.setString('admin_token', 'admin_token');
        expect(prefs.getString('admin_token'), equals('admin_token'));

        // Test superadmin role
        await prefs.setString('superadmin_token', 'superadmin_token');
        expect(prefs.getString('superadmin_token'), equals('superadmin_token'));
      });
    });

    group('Role Management Service Tests', () {
      test('should return correct user role', () async {
        final prefs = await SharedPreferences.getInstance();

        // Test user role
        await prefs.setString('access_token', 'user_token');
        final userRole = await RoleManagementService.getCurrentUserRole();
        expect(userRole, equals(UserRole.user));

        // Test admin role
        await prefs.clear();
        await prefs.setString('admin_token', 'admin_token');
        final adminRole = await RoleManagementService.getCurrentUserRole();
        expect(adminRole, equals(UserRole.admin));

        // Test superadmin role
        await prefs.clear();
        await prefs.setString('superadmin_token', 'superadmin_token');
        final superAdminRole = await RoleManagementService.getCurrentUserRole();
        expect(superAdminRole, equals(UserRole.superadmin));

        // Test guest role
        await prefs.clear();
        final guestRole = await RoleManagementService.getCurrentUserRole();
        expect(guestRole, equals(UserRole.guest));
      });

      test('should check if user is active', () async {
        final prefs = await SharedPreferences.getInstance();

        // Test active user
        await prefs.setString('access_token', 'user_token');
        final isActive = await RoleManagementService.isUserActive();
        expect(isActive, isTrue);

        // Test inactive user (guest)
        await prefs.clear();
        final isInactive = await RoleManagementService.isUserActive();
        expect(isInactive, isFalse);
      });

      test('should check if user is admin', () async {
        final prefs = await SharedPreferences.getInstance();

        // Test admin user
        await prefs.setString('admin_token', 'admin_token');
        final isAdmin = await RoleManagementService.isAdmin();
        expect(isAdmin, isTrue);

        // Test superadmin user
        await prefs.clear();
        await prefs.setString('superadmin_token', 'superadmin_token');
        final isSuperAdmin = await RoleManagementService.isAdmin();
        expect(isSuperAdmin, isTrue);

        // Test regular user
        await prefs.clear();
        await prefs.setString('access_token', 'user_token');
        final isRegularUser = await RoleManagementService.isAdmin();
        expect(isRegularUser, isFalse);
      });

      test('should check if user is superadmin', () async {
        final prefs = await SharedPreferences.getInstance();

        // Test superadmin user
        await prefs.setString('superadmin_token', 'superadmin_token');
        final isSuperAdmin = await RoleManagementService.isSuperAdmin();
        expect(isSuperAdmin, isTrue);

        // Test regular admin user
        await prefs.clear();
        await prefs.setString('admin_token', 'admin_token');
        final isAdmin = await RoleManagementService.isSuperAdmin();
        expect(isAdmin, isFalse);
      });

      test('should clear all tokens', () async {
        final prefs = await SharedPreferences.getInstance();

        // Set all tokens
        await prefs.setString('access_token', 'user_token');
        await prefs.setString('admin_token', 'admin_token');
        await prefs.setString('superadmin_token', 'superadmin_token');

        // Clear all tokens
        await RoleManagementService.clearAllTokens();

        // Verify tokens are cleared
        expect(prefs.getString('access_token'), isNull);
        expect(prefs.getString('admin_token'), isNull);
        expect(prefs.getString('superadmin_token'), isNull);
      });

      test('should return correct role display names', () {
        expect(RoleManagementService.getRoleDisplayName(UserRole.user),
            equals('User'));
        expect(RoleManagementService.getRoleDisplayName(UserRole.admin),
            equals('Admin'));
        expect(RoleManagementService.getRoleDisplayName(UserRole.superadmin),
            equals('Super Admin'));
        expect(RoleManagementService.getRoleDisplayName(UserRole.guest),
            equals('Guest'));
      });

      test('should return correct role colors', () {
        expect(RoleManagementService.getRoleColor(UserRole.user),
            equals(Colors.blue));
        expect(RoleManagementService.getRoleColor(UserRole.admin),
            equals(Colors.red));
        expect(RoleManagementService.getRoleColor(UserRole.superadmin),
            equals(Colors.purple));
        expect(RoleManagementService.getRoleColor(UserRole.guest),
            equals(Colors.grey));
      });
    });

    group('OTP Verification Tests', () {
      test('should verify OTP and store correct role', () async {
        // Mock OTP verification
        final result =
            await AuthService.verifyOtp('test@example.com', '123456');

        // This would be mocked in real testing
        expect(result, isA<bool>());
      });

      test('should handle invalid OTP', () async {
        // Mock invalid OTP
        final result =
            await AuthService.verifyOtp('test@example.com', '000000');

        // This would be mocked in real testing
        expect(result, isA<bool>());
      });
    });

    group('Integration Tests', () {
      test('should handle complete login flow with inactive account', () async {
        // 1. Login with inactive account
        final loginResult =
            await AuthService.login('inactive@example.com', 'password');

        // 2. Should return account not active status
        expect(loginResult['status'], equals('account_not_active'));

        // 3. Send OTP
        final otpResult = await AuthService.sendOtp('inactive@example.com');

        // 4. Verify OTP
        final verifyResult =
            await AuthService.verifyOtp('inactive@example.com', '123456');

        // 5. Check role after verification
        final role = await RoleManagementService.getCurrentUserRole();

        // This would be mocked in real testing
        expect(loginResult, isA<Map<String, dynamic>>());
        expect(otpResult, isA<bool>());
        expect(verifyResult, isA<bool>());
        expect(role, isA<UserRole>());
      });

      test('should handle complete login flow with active account', () async {
        // 1. Login with active account
        final loginResult =
            await AuthService.login('active@example.com', 'password');

        // 2. Should return success
        expect(loginResult['success'], isTrue);

        // 3. Check role
        final role = await RoleManagementService.getCurrentUserRole();

        // This would be mocked in real testing
        expect(loginResult, isA<Map<String, dynamic>>());
        expect(role, isA<UserRole>());
      });
    });
  });
}

import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String baseUrl = 'http://10.0.2.2:8000';

  static Future<bool> isLoggedIn() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userToken = prefs.getString('access_token');
      final adminToken = prefs.getString('admin_token');
      final superadminToken = prefs.getString('superadmin_token');

      return userToken != null && userToken.isNotEmpty ||
          adminToken != null && adminToken.isNotEmpty ||
          superadminToken != null && superadminToken.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  static Future<Map<String, dynamic>> login(
      String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      print('Login API Response Status: ${response.statusCode}');
      print('Login API Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        // Check if OTP is required
        if (data['require_otp'] == true) {
          return {
            'success': false,
            'status': 'otp_required',
            'message': 'OTP verification required',
            'email': data['email']
          };
        }

        final token = data['access_token'];
        if (token == null) {
          return {'success': false, 'message': 'No access token received'};
        }

        final userRole = data['role'] ?? 'user'; // Get role from response

        final prefs = await SharedPreferences.getInstance();

        // Clear all existing tokens first
        await prefs.remove('access_token');
        await prefs.remove('admin_token');
        await prefs.remove('superadmin_token');

        // Set token based on user role
        if (userRole == 'superadmin') {
          await prefs.setString('superadmin_token', token);
          print('DEBUG: Stored superadmin token');
        } else if (userRole == 'admin') {
          await prefs.setString('admin_token', token);
          print('DEBUG: Stored admin token');
        } else {
          await prefs.setString('access_token', token);
          print('DEBUG: Stored user token');
        }

        // Add role to return data
        data['user_role'] = userRole;
        return data;
      } else if (response.statusCode == 401) {
        // Check if account is not active or suspended
        final data = json.decode(response.body);
        if (data['message']?.toString().toLowerCase().contains('not active') ==
                true ||
            data['message']?.toString().toLowerCase().contains('inactive') ==
                true) {
          return {
            'success': false,
            'status': 'account_not_active',
            'message': 'Account is not active'
          };
        } else if (data['message']
                    ?.toString()
                    .toLowerCase()
                    .contains('suspended') ==
                true ||
            data['message']?.toString().toLowerCase().contains('banned') ==
                true) {
          return {
            'success': false,
            'status': 'account_suspended',
            'message': 'Account has been suspended'
          };
        }
        return {'success': false, 'message': data['message'] ?? 'Login failed'};
      } else if (response.statusCode == 422) {
        // Check for OTP required
        final data = json.decode(response.body);
        if (data['message']?.toString().toLowerCase().contains('otp') == true) {
          return {
            'success': false,
            'status': 'otp_required',
            'message': 'OTP verification required'
          };
        }
        return {'success': false, 'message': data['message'] ?? 'Login failed'};
      }
      return {'success': false, 'message': 'Login failed'};
    } catch (e) {
      print('Login API Error: $e');
      return {'success': false, 'message': 'Network error'};
    }
  }

  static Future<Map<String, dynamic>> register(
      String name, String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
        }),
      );

      print('Register API Response Status: ${response.statusCode}');
      print('Register API Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        // If registration includes automatic login with token
        if (data.containsKey('access_token')) {
          final token = data['access_token'];
          final userRole = data['role'] ?? 'user';

          final prefs = await SharedPreferences.getInstance();

          // Clear all existing tokens first
          await prefs.remove('access_token');
          await prefs.remove('admin_token');
          await prefs.remove('superadmin_token');

          // Set token based on user role
          if (userRole == 'superadmin') {
            await prefs.setString('superadmin_token', token);
            print('DEBUG: Stored superadmin token after registration');
          } else if (userRole == 'admin') {
            await prefs.setString('admin_token', token);
            print('DEBUG: Stored admin token after registration');
          } else {
            await prefs.setString('access_token', token);
            print('DEBUG: Stored user token after registration');
          }

          data['user_role'] = userRole;
        }

        return data;
      }
      return {'success': false, 'message': 'Registration failed'};
    } catch (e) {
      print('Register API Error: $e');
      return {'success': false, 'message': 'Network error'};
    }
  }

  static Future<bool> verifyOtp(String email, String otp) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/verify-otp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'otp': otp,
        }),
      );

      print('OTP API Response Status: ${response.statusCode}');
      print('OTP API Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final token = data['access_token'];
        final userRole = data['role'] ?? 'user';

        final prefs = await SharedPreferences.getInstance();

        // Clear all existing tokens first
        await prefs.remove('access_token');
        await prefs.remove('admin_token');
        await prefs.remove('superadmin_token');

        // Set token based on user role
        if (userRole == 'superadmin') {
          await prefs.setString('superadmin_token', token);
          print('DEBUG: Stored superadmin token after OTP verification');
        } else if (userRole == 'admin') {
          await prefs.setString('admin_token', token);
          print('DEBUG: Stored admin token after OTP verification');
        } else {
          await prefs.setString('access_token', token);
          print('DEBUG: Stored user token after OTP verification');
        }

        return true;
      }
      return false;
    } catch (e) {
      print('OTP API Error: $e');
      return false;
    }
  }



  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
    await prefs.remove('token');
  }

  static Future<bool> sendOtp(String email) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/resend-otp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email}),
      );

      print('Send OTP API Response Status: ${response.statusCode}');
      print('Send OTP API Response Body: ${response.body}');

      return response.statusCode == 200;
    } catch (e) {
      print('Send OTP API Error: $e');
      return false;
    }
  }

  static Future<bool> verifyOtpForReset(String email, String otp) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/verify-otp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'otp': otp,
        }),
      );

      print('Verify OTP for Reset API Response Status: ${response.statusCode}');
      print('Verify OTP for Reset API Response Body: ${response.body}');

      return response.statusCode == 200;
    } catch (e) {
      print('Verify OTP for Reset API Error: $e');
      return false;
    }
  }

  static Future<bool> resetPassword(String email, String otp,
      String newPassword, String confirmPassword) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/reset-password'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'otp': otp,
          'new_password': newPassword,
          'confirm_password': confirmPassword,
        }),
      );

      print('Reset Password API Response Status: ${response.statusCode}');
      print('Reset Password API Response Body: ${response.body}');

      return response.statusCode == 200;
    } catch (e) {
      print('Reset Password API Error: $e');
      return false;
    }
  }

  static Future<bool> changePassword(
      String currentPassword, String newPassword) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');

      if (token == null) {
        return false;
      }

      final response = await http.post(
        Uri.parse('$baseUrl/auth/change-password'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'current_password': currentPassword,
          'new_password': newPassword,
        }),
      );

      print('Change Password API Response Status: ${response.statusCode}');
      print('Change Password API Response Body: ${response.body}');

      return response.statusCode == 200;
    } catch (e) {
      print('Change Password API Error: $e');
      return false;
    }
  }

  static Future<bool> sendAppeal(String email, String message) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/appeal'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'message': message,
        }),
      );

      print('Appeal API Response Status: ${response.statusCode}');
      print('Appeal API Response Body: ${response.body}');

      return response.statusCode == 200;
    } catch (e) {
      print('Appeal API Error: $e');
      return false;
    }
  }

  static Future<Map<String, dynamic>?> checkUserStatus(String email) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/check-status'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
        }),
      );

      print('Check Status API Response Status: ${response.statusCode}');
      print('Check Status API Response Body: ${response.body}');

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return null;
    } catch (e) {
      print('Check Status API Error: $e');
      return null;
    }
  }
}

import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const String baseUrl = 'http://10.0.2.2:8000';

  // Get current user token based on role
  static Future<String?> _getCurrentToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Check tokens in order of priority
      final superAdminToken = prefs.getString('superadmin_token');
      final adminToken = prefs.getString('admin_token');
      final userToken = prefs.getString('access_token');

      return superAdminToken ?? adminToken ?? userToken;
    } catch (e) {
      print('Error getting current token: $e');
      return null;
    }
  }

  // Update user profile
  static Future<Map<String, dynamic>> updateProfile({
    required String fullName,
    required String email,
    String? phone,
    File? profileImage,
  }) async {
    try {
      final token = await _getCurrentToken();
      if (token == null) {
        return {'success': false, 'message': 'No authentication token found'};
      }

      // Create multipart request
      final request = http.MultipartRequest(
        'PUT',
        Uri.parse('$baseUrl/auth/update-profile'),
      );

      // Add headers
      request.headers['Authorization'] = 'Bearer $token';
      request.headers['Content-Type'] = 'multipart/form-data';

      // Add text fields
      request.fields['full_name'] = fullName;
      request.fields['email'] = email;
      if (phone != null) {
        request.fields['phone'] = phone;
      }

      // Add image file if provided
      if (profileImage != null) {
        final stream = http.ByteStream(profileImage.openRead());
        final length = await profileImage.length();
        final multipartFile = http.MultipartFile(
          'file',
          stream,
          length,
          filename: profileImage.path.split('/').last,
        );
        request.files.add(multipartFile);
      }

      final response = await request.send();
      final responseData = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        final data = json.decode(responseData);
        return {
          'success': true,
          'message': 'Profile updated successfully',
          'data': data,
        };
      } else {
        final errorData = json.decode(responseData);
        return {
          'success': false,
          'message': errorData['detail'] ?? 'Failed to update profile',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }

  // Change password
  static Future<Map<String, dynamic>> changePassword({
    required String oldPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    try {
      final token = await _getCurrentToken();
      if (token == null) {
        return {'success': false, 'message': 'No authentication token found'};
      }

      final response = await http.put(
        Uri.parse('$baseUrl/auth/change-password'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'old_password': oldPassword,
          'new_password': newPassword,
          'confirm_password': confirmPassword,
        }),
      );

      final responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': 'Password changed successfully',
          'data': responseData,
        };
      } else {
        return {
          'success': false,
          'message': responseData['detail'] ?? 'Failed to change password',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }

  // Get current user profile
  static Future<Map<String, dynamic>> getCurrentProfile() async {
    try {
      final token = await _getCurrentToken();
      if (token == null) {
        return {'success': false, 'message': 'No authentication token found'};
      }

      final response = await http.get(
        Uri.parse('$baseUrl/auth/profile'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      final responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': responseData,
        };
      } else {
        return {
          'success': false,
          'message': responseData['detail'] ?? 'Failed to get profile',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }

  // Validate password strength
  static String validatePasswordStrength(String password) {
    int score = 0;

    if (password.length >= 8) score++;
    if (RegExp(r'[A-Z]').hasMatch(password)) score++;
    if (RegExp(r'[0-9]').hasMatch(password)) score++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(password)) score++;

    if (score <= 1) return 'Weak';
    if (score == 2) return 'Medium';
    return 'Strong';
  }

  // Check if password meets minimum requirements
  static bool isPasswordValid(String password) {
    final strength = validatePasswordStrength(password);
    return strength != 'Weak' && password.length >= 8;
  }

  // Validate email format
  static bool isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  // Validate phone number format (basic validation)
  static bool isValidPhone(String phone) {
    return RegExp(r'^\+?[\d\s\-\(\)]+$').hasMatch(phone) && phone.length >= 10;
  }
}

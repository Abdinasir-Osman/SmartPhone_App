import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/settings.dart';
import 'api_service.dart';

class SettingsApi {
  static const String baseUrl = ApiService.baseUrl;

  // Get user settings from API
  static Future<SettingsModel> getUserSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token') ?? prefs.getString('token');

      if (token == null) {
        throw Exception('No token found');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/settings/user'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return SettingsModel.fromJson(data);
      } else {
        throw Exception('Failed to load settings: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error loading settings: $e');
    }
  }

  // Update user settings
  static Future<String> updateUserSettings(SettingsModel settings) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token') ?? prefs.getString('token');

      if (token == null) {
        throw Exception('No token found');
      }

      final response = await http.put(
        Uri.parse('$baseUrl/settings/user'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode(settings.toJson()),
      );

      if (response.statusCode == 200) {
        return response.body;
      } else {
        throw Exception('Failed to update settings: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error updating settings: $e');
    }
  }

  // Update specific setting
  static Future<String> updateSetting(String settingKey, dynamic value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token') ?? prefs.getString('token');

      if (token == null) {
        throw Exception('No token found');
      }

      final response = await http.patch(
        Uri.parse('$baseUrl/settings/user/$settingKey'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode({'value': value}),
      );

      if (response.statusCode == 200) {
        return response.body;
      } else {
        throw Exception('Failed to update setting: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error updating setting: $e');
    }
  }

  // Get admin settings (for admin users)
  static Future<Map<String, dynamic>> getAdminSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token') ?? prefs.getString('token');

      if (token == null) {
        throw Exception('No token found');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/settings/admin'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception(
            'Failed to load admin settings: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error loading admin settings: $e');
    }
  }

  // Update admin settings
  static Future<String> updateAdminSettings(
      Map<String, dynamic> settings) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token') ?? prefs.getString('token');

      if (token == null) {
        throw Exception('No token found');
      }

      final response = await http.put(
        Uri.parse('$baseUrl/settings/admin'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode(settings),
      );

      if (response.statusCode == 200) {
        return response.body;
      } else {
        throw Exception(
            'Failed to update admin settings: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error updating admin settings: $e');
    }
  }

  // Get super admin settings (for super admin users)
  static Future<Map<String, dynamic>> getSuperAdminSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token') ?? prefs.getString('token');

      if (token == null) {
        throw Exception('No token found');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/settings/super-admin'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception(
            'Failed to load super admin settings: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error loading super admin settings: $e');
    }
  }

  // Update super admin settings
  static Future<String> updateSuperAdminSettings(
      Map<String, dynamic> settings) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token') ?? prefs.getString('token');

      if (token == null) {
        throw Exception('No token found');
      }

      final response = await http.put(
        Uri.parse('$baseUrl/settings/super-admin'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode(settings),
      );

      if (response.statusCode == 200) {
        return response.body;
      } else {
        throw Exception(
            'Failed to update super admin settings: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error updating super admin settings: $e');
    }
  }

  // Get notification settings
  static Future<Map<String, dynamic>> getNotificationSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token') ?? prefs.getString('token');

      if (token == null) {
        throw Exception('No token found');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/settings/notifications'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception(
            'Failed to load notification settings: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error loading notification settings: $e');
    }
  }

  // Update notification settings
  static Future<String> updateNotificationSettings(
      Map<String, dynamic> settings) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token') ?? prefs.getString('token');

      if (token == null) {
        throw Exception('No token found');
      }

      final response = await http.put(
        Uri.parse('$baseUrl/settings/notifications'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode(settings),
      );

      if (response.statusCode == 200) {
        return response.body;
      } else {
        throw Exception(
            'Failed to update notification settings: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error updating notification settings: $e');
    }
  }

  // Get privacy settings
  static Future<Map<String, dynamic>> getPrivacySettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token') ?? prefs.getString('token');

      if (token == null) {
        throw Exception('No token found');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/settings/privacy'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception(
            'Failed to load privacy settings: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error loading privacy settings: $e');
    }
  }

  // Update privacy settings
  static Future<String> updatePrivacySettings(
      Map<String, dynamic> settings) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token') ?? prefs.getString('token');

      if (token == null) {
        throw Exception('No token found');
      }

      final response = await http.put(
        Uri.parse('$baseUrl/settings/privacy'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode(settings),
      );

      if (response.statusCode == 200) {
        return response.body;
      } else {
        throw Exception(
            'Failed to update privacy settings: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error updating privacy settings: $e');
    }
  }

  // Get appearance settings
  static Future<Map<String, dynamic>> getAppearanceSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token') ?? prefs.getString('token');

      if (token == null) {
        throw Exception('No token found');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/settings/appearance'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception(
            'Failed to load appearance settings: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error loading appearance settings: $e');
    }
  }

  // Update appearance settings
  static Future<String> updateAppearanceSettings(
      Map<String, dynamic> settings) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token') ?? prefs.getString('token');

      if (token == null) {
        throw Exception('No token found');
      }

      final response = await http.put(
        Uri.parse('$baseUrl/settings/appearance'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode(settings),
      );

      if (response.statusCode == 200) {
        return response.body;
      } else {
        throw Exception(
            'Failed to update appearance settings: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error updating appearance settings: $e');
    }
  }

  // Get security settings
  static Future<Map<String, dynamic>> getSecuritySettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token') ?? prefs.getString('token');

      if (token == null) {
        throw Exception('No token found');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/settings/security'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception(
            'Failed to load security settings: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error loading security settings: $e');
    }
  }

  // Update security settings
  static Future<String> updateSecuritySettings(
      Map<String, dynamic> settings) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token') ?? prefs.getString('token');

      if (token == null) {
        throw Exception('No token found');
      }

      final response = await http.put(
        Uri.parse('$baseUrl/settings/security'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode(settings),
      );

      if (response.statusCode == 200) {
        return response.body;
      } else {
        throw Exception(
            'Failed to update security settings: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error updating security settings: $e');
    }
  }

  // Get data storage settings
  static Future<Map<String, dynamic>> getDataStorageSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token') ?? prefs.getString('token');

      if (token == null) {
        throw Exception('No token found');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/settings/data-storage'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception(
            'Failed to load data storage settings: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error loading data storage settings: $e');
    }
  }

  // Update data storage settings
  static Future<String> updateDataStorageSettings(
      Map<String, dynamic> settings) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token') ?? prefs.getString('token');

      if (token == null) {
        throw Exception('No token found');
      }

      final response = await http.put(
        Uri.parse('$baseUrl/settings/data-storage'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode(settings),
      );

      if (response.statusCode == 200) {
        return response.body;
      } else {
        throw Exception(
            'Failed to update data storage settings: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error updating data storage settings: $e');
    }
  }

  // Clear cache
  static Future<String> clearCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token') ?? prefs.getString('token');

      if (token == null) {
        throw Exception('No token found');
      }

      final response = await http.post(
        Uri.parse('$baseUrl/settings/clear-cache'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        return response.body;
      } else {
        throw Exception('Failed to clear cache: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error clearing cache: $e');
    }
  }

  // Download user data
  static Future<String> downloadUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token') ?? prefs.getString('token');

      if (token == null) {
        throw Exception('No token found');
      }

      final response = await http.post(
        Uri.parse('$baseUrl/settings/download-data'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        return response.body;
      } else {
        throw Exception('Failed to download data: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error downloading data: $e');
    }
  }

  // Delete user account
  static Future<String> deleteUserAccount(String reason) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token') ?? prefs.getString('token');

      if (token == null) {
        throw Exception('No token found');
      }

      final response = await http.delete(
        Uri.parse('$baseUrl/settings/delete-account'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode({'reason': reason}),
      );

      if (response.statusCode == 200) {
        return response.body;
      } else {
        throw Exception('Failed to delete account: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error deleting account: $e');
    }
  }

  // Get user role and permissions
  static Future<Map<String, dynamic>> getUserRoleAndPermissions() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token') ?? prefs.getString('token');

      if (token == null) {
        throw Exception('No token found');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/settings/user-role'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load user role: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error loading user role: $e');
    }
  }

  // Check if user has permission for specific setting
  static Future<bool> hasPermission(String permission) async {
    try {
      final roleData = await getUserRoleAndPermissions();
      final permissions = roleData['permissions'] as List<dynamic>;
      return permissions.contains(permission);
    } catch (e) {
      return false;
    }
  }

  // Get available languages
  static Future<List<Map<String, dynamic>>> getAvailableLanguages() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/settings/languages'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Failed to load languages: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error loading languages: $e');
    }
  }

  // Get available themes
  static Future<List<Map<String, dynamic>>> getAvailableThemes() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/settings/themes'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Failed to load themes: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error loading themes: $e');
    }
  }

  // Send feedback
  static Future<String> sendFeedback({
    required String category,
    required String subject,
    required String message,
    bool includeScreenshot = false,
    bool includeLogs = false,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token') ?? prefs.getString('token');

      if (token == null) {
        throw Exception('No token found');
      }

      final response = await http.post(
        Uri.parse('$baseUrl/settings/feedback'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'category': category,
          'subject': subject,
          'message': message,
          'include_screenshot': includeScreenshot,
          'include_logs': includeLogs,
        }),
      );

      if (response.statusCode == 200) {
        return response.body;
      } else {
        throw Exception('Failed to send feedback: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error sending feedback: $e');
    }
  }
}

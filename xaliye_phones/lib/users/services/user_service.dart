import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../models/user.dart';

class UserService {
  static const String baseUrl = 'http://localhost:8000/api';

  // Get user profile
  static Future<User?> getUserProfile(String token) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/user/profile'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return User.fromJson(data);
      } else {
        print('Failed to get user profile: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Error getting user profile: $e');
      return null;
    }
  }

  // Update user profile
  static Future<bool> updateUserProfile(
      String token, Map<String, dynamic> data) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/user/profile'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode(data),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error updating user profile: $e');
      return false;
    }
  }

  // Change password
  static Future<bool> changePassword(
      String token, String currentPassword, String newPassword) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/user/change-password'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'current_password': currentPassword,
          'new_password': newPassword,
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error changing password: $e');
      return false;
    }
  }

  // Get user orders
  static Future<List<Map<String, dynamic>>> getUserOrders(String token) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/user/orders'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.cast<Map<String, dynamic>>();
      } else {
        print('Failed to get user orders: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('Error getting user orders: $e');
      return [];
    }
  }

  // Get user favorites
  static Future<List<Map<String, dynamic>>> getUserFavorites(
      String token) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/user/favorites'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.cast<Map<String, dynamic>>();
      } else {
        print('Failed to get user favorites: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('Error getting user favorites: $e');
      return [];
    }
  }

  // Add to favorites
  static Future<bool> addToFavorites(String token, int phoneId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/user/favorites'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'phone_id': phoneId,
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error adding to favorites: $e');
      return false;
    }
  }

  // Remove from favorites
  static Future<bool> removeFromFavorites(String token, int phoneId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/user/favorites/$phoneId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error removing from favorites: $e');
      return false;
    }
  }

  // Get user notifications
  static Future<List<Map<String, dynamic>>> getUserNotifications(
      String token) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/user/notifications'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.cast<Map<String, dynamic>>();
      } else {
        print('Failed to get user notifications: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('Error getting user notifications: $e');
      return [];
    }
  }

  // Mark notification as read
  static Future<bool> markNotificationAsRead(
      String token, int notificationId) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/user/notifications/$notificationId/read'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error marking notification as read: $e');
      return false;
    }
  }

  // Update user settings
  static Future<bool> updateUserSettings(
      String token, Map<String, dynamic> settings) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/user/settings'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode(settings),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error updating user settings: $e');
      return false;
    }
  }

  // Get user settings
  static Future<Map<String, dynamic>?> getUserSettings(String token) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/user/settings'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        print('Failed to get user settings: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Error getting user settings: $e');
      return null;
    }
  }

  // Cancel order
  static Future<bool> cancelOrder(
      String token, String orderId, String reason) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/user/orders/$orderId/cancel'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'reason': reason,
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error cancelling order: $e');
      return false;
    }
  }
}

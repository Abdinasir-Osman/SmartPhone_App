import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/phone.dart';

class ApiService {
  static const String baseUrl = 'http://10.0.2.2:8000';

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('access_token');
  }

  static Future<List<Phone>> getPhones() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/recommend/phones'));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
  
        return data.map((json) => Phone.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Get phones error: $e');
      return [];
    }
  }

  static Future<List<Map<String, dynamic>>> getAllPhonesWithIds() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/recommend/phones'));
      print('DEBUG: Get all phones response status: ${response.statusCode}');
      print('DEBUG: Get all phones response body: ${response.body}');
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.cast<Map<String, dynamic>>();
      }
      return [];
    } catch (e) {
      print('Get all phones error: $e');
      return [];
    }
  }

  static Future<Map<String, dynamic>> getPhoneByModel(String modelName) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/phones/search?model=$modelName'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data;
      }
      return {};
    } catch (e) {
      print('Get phone by model error: $e');
      return {};
    }
  }

  static Future<int?> getPhoneIdFromDatabase(String modelName) async {
    try {
      // Try to get phone ID from database using model name
      final response = await http.get(
        Uri.parse(
            '$baseUrl/phones/database?model=${Uri.encodeComponent(modelName)}'),
      );

      print(
          'DEBUG: Get phone ID from database response status: ${response.statusCode}');
      print(
          'DEBUG: Get phone ID from database response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final phoneId = data['id'] ?? data['phone_id'];
        print(
            'DEBUG: Found phone ID from database: $phoneId for model: $modelName');
        return phoneId;
      }

      return null;
    } catch (e) {
      print('Get phone ID from database error: $e');
      return null;
    }
  }

  static Future<int?> getPhoneIdByModel(String modelName) async {
    try {
      // Try to get phone ID from database using model name
      final response = await http.get(
        Uri.parse(
            '$baseUrl/phones/search?model=${Uri.encodeComponent(modelName)}'),
      );

      print('DEBUG: Get phone ID response status: ${response.statusCode}');
      print('DEBUG: Get phone ID response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        // Try to get ID from different possible fields
        final phoneId = data['id'] ?? data['phone_id'];
        print('DEBUG: Found phone ID: $phoneId for model: $modelName');
        return phoneId;
      }

      // If search endpoint doesn't work, try recommend endpoint
      final recommendResponse = await http.get(
        Uri.parse(
            '$baseUrl/recommend/one?model=${Uri.encodeComponent(modelName)}'),
      );

      print(
          'DEBUG: Recommend response status: ${recommendResponse.statusCode}');
      print('DEBUG: Recommend response body: ${recommendResponse.body}');

      if (recommendResponse.statusCode == 200) {
        final recommendData = json.decode(recommendResponse.body);
        final recommendPhoneId =
            recommendData['id'] ?? recommendData['phone_id'];
        print(
            'DEBUG: Found phone ID from recommend: $recommendPhoneId for model: $modelName');
        return recommendPhoneId;
      }

      return null;
    } catch (e) {
      print('Get phone ID error: $e');
      return null;
    }
  }

  static Future<Map<String, dynamic>> placeBulkOrder({
    required String fullName,
    required String email,
    required String phone,
    required String address,
    required double totalPrice,
    required List<Map<String, dynamic>> items,
  }) async {
    try {
      final token = await getToken();
      final headers = {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

      final requestBody = {
        'full_name': fullName,
        'email': email,
        'phone': phone, // Use 'phone' to match schema
        'address': address,
        'total_price': totalPrice,
        'items': items, // items now contain phone_id and quantity
      };

      print('DEBUG: Bulk order request body: ${json.encode(requestBody)}');

      final response = await http.post(
        Uri.parse('$baseUrl/orders/bulk'),
        headers: headers,
        body: json.encode(requestBody),
      );

      print('Bulk Order API Response Status: ${response.statusCode}');
      print('Bulk Order API Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('DEBUG: Bulk order response data: $data');

        // Check if order was created successfully
        if (data['id'] != null) {
          print('DEBUG: Order created with ID: ${data['id']}');
          return {'success': true, 'data': data};
        } else {
          return {'success': false, 'message': 'Order creation failed'};
        }
      } else {
        print('DEBUG: Backend error response: ${response.body}');
        return {'success': false, 'message': 'Order failed'};
      }
    } catch (e) {
      print('Bulk order error: $e');
      return {'success': false, 'message': 'Network error'};
    }
  }

  static Future<List<Phone>> fetchPhones() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/recommend/phones'));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Phone.fromJson(json)).toList();
      } else {
        print('Failed to load phones: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('Network error loading phones: $e');
      // Return empty list instead of throwing
      return [];
    }
  }

  static Future<List<Phone>> fetchRecommendedPhones(String model) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/recommend/card?model=$model&top_n=6'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Phone.fromJson(json)).toList();
      } else {
        print('Failed to load recommended phones: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('Network error loading recommended phones: $e');
      // Return empty list instead of throwing
      return [];
    }
  }

  static Future<List<Phone>> fetchUserLikeYouPhones() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/recommend/likeYou'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Phone.fromJson(json)).toList();
      } else {
        print('Failed to load user like you phones: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('Network error loading user like you phones: $e');
      // Return empty list instead of throwing
      return [];
    }
  }
}

class ApiServicePayment {
  static const String baseUrl = 'http://10.0.2.2:8000';

  static Future<bool> processPayment({
    required String orderId,
    required String paymentMethod,
    required double amount,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/payment/process'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'order_id': orderId,
          'payment_method': paymentMethod,
          'amount': amount,
        }),
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['success'] == true;
      }
      return false;
    } catch (e) {
      print('Payment error: $e');
      return false;
    }
  }

  static Future<String?> getUserPhoneNumber() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/user/phone'),
        headers: {'Content-Type': 'application/json'},
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['phone_number'];
      }
      return null;
    } catch (e) {
      print('Get user phone error: $e');
      return null;
    }
  }
}

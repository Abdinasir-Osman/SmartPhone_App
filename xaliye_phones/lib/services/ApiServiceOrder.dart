import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/order.dart';

class ApiServiceOrder {
  static const String baseUrl = 'http://10.0.2.2:8000';

  static Future<Map<String, String>?> _buildHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');

    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
      return headers;
    } else {
      return null;
    }
  }

  static Future<Map<String, dynamic>?> placeBulkOrder({
    required String fullName,
    required String email,
    required String phoneNo,
    required String address,
    required List<Map<String, dynamic>> items,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/orders/bulk');
      final headers = await _buildHeaders();
      if (headers == null) return {'error': 'No token found. Please login.'};

      // Calculate total price from items
      double totalPrice = 0.0;
      for (var item in items) {
        double price = (item['price'] ?? 0.0).toDouble();
        int quantity = (item['quantity'] ?? 1);
        totalPrice += price * quantity;
      }

      final payload = {
        'full_name': fullName,
        'email': email,
        'phone': phoneNo,
        'address': address,
        'total_price': totalPrice,
        'items': items,
      };

      print('DEBUG: Sending Bulk Order Payload: $payload');

      final response =
          await http.post(url, headers: headers, body: jsonEncode(payload));

      print('DEBUG: Bulk Order Response Status: ${response.statusCode}');
      print('DEBUG: Bulk Order Response Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else if (response.statusCode == 401) {
        return {'error': 'Unauthorized. Please login again.'};
      }
      return null;
    } catch (e) {
      print('DEBUG: Bulk order exception: $e');
      return null;
    }
  }

  static Future<bool> placeOrder({
    int? phoneId,
    required String modelName,
    required int quantity,
    required String fullName,
    required String email,
    required String phoneNo,
    required String address,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/orders/');
      final headers = await _buildHeaders();

      // Check if headers is null (no token)
      if (headers == null) {
        print('ERROR: No token found. User needs to login.');
        return false;
      }

      final payload = {
        if (phoneId != null) 'phone_id': phoneId,
        'model_name': modelName,
        'quantity': quantity,
        'full_name': fullName,
        'email': email,
        'phone_No': phoneNo,
        'address': address,
      };

      print('DEBUG: Sending Single Order Payload: $payload');

      final response =
          await http.post(url, headers: headers, body: jsonEncode(payload));

      print(
          'DEBUG: Single Order Response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else if (response.statusCode == 401) {
        print('ERROR: Unauthorized (Invalid/Expired Token)');
      }
      return false;
    } catch (e) {
      print('ERROR: Single order exception: $e');
      return false;
    }
  }

  // Get user orders by status
  static Future<List<Order>> getMyOrders(String status) async {
    try {
      // Map frontend status to backend status
      String backendStatus = status;
      if (status == 'approved') {
        backendStatus = 'approved';
      } else if (status == 'canceled') {
        backendStatus = 'cancelled'; // Try 'cancelled' instead of 'canceled'
      } else if (status == 'rejected') {
        backendStatus = 'rejected';
      }
      final url = Uri.parse('$baseUrl/orders/my-orders/$backendStatus');
      final headers = await _buildHeaders();

      if (headers == null) {
        print('ERROR: No token found. User needs to login.');
        return [];
      }

      print(
          'DEBUG: Fetching orders with status: $status (backend: $backendStatus)');

      final response = await http.get(url, headers: headers);

      print(
          'DEBUG: Get My Orders Response:  [33m${response.statusCode} [0m - ${response.body}');

      if (response.statusCode == 200) {
        final List<dynamic> ordersJson = jsonDecode(response.body);
        return ordersJson.map((json) => Order.fromJson(json)).toList();
      } else if (response.statusCode == 401) {
        print('ERROR: Unauthorized (Invalid/Expired Token)');
        return [];
      } else {
        print('ERROR: Failed to fetch orders. Status: ${response.statusCode}');
        print('ERROR: Response body: ${response.body}');
        return [];
      }
    } catch (e) {
      print('ERROR: Get my orders exception: $e');
      return [];
    }
  }

  // Get all user orders (without status filter)
  static Future<List<Order>> getAllMyOrders() async {
    try {
      final url = Uri.parse('$baseUrl/orders/my-orders');
      final headers = await _buildHeaders();

      if (headers == null) {
        print('ERROR: No token found. User needs to login.');
        return [];
      }

      print('DEBUG: Fetching all orders');

      final response = await http.get(url, headers: headers);

      print(
          'DEBUG: Get All My Orders Response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        final List<dynamic> ordersJson = jsonDecode(response.body);
        print(
            'DEBUG: Found ${ordersJson.length} orders in getAllMyOrders response');
        return ordersJson.map((json) => Order.fromJson(json)).toList();
      } else if (response.statusCode == 401) {
        print('ERROR: Unauthorized (Invalid/Expired Token)');
        return [];
      } else {
        print('ERROR: Failed to fetch orders. Status: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('ERROR: Get all my orders exception: $e');
      return [];
    }
  }

  // Cancel order with reason
  static Future<bool> cancelOrder(String orderId, String reason) async {
    try {
      // Try different endpoints
      final endpoints = [
        '$baseUrl/user/orders/$orderId/cancel',
        '$baseUrl/orders/$orderId/cancel',
        '$baseUrl/orders/$orderId/status',
      ];

      final headers = await _buildHeaders();

      if (headers == null) {
        print('ERROR: No token found. User needs to login.');
        return false;
      }

      final payload = {
        'reason': reason,
        'status': 'cancelled',
      };

      print('DEBUG: Cancelling order: $orderId with reason: $reason');

      for (final endpoint in endpoints) {
        try {
          final url = Uri.parse(endpoint);
          print('DEBUG: Trying endpoint: $endpoint');

          final response = await http.put(
            url,
            headers: headers,
            body: jsonEncode(payload),
          );

          print(
              'DEBUG: Cancel Order Response: ${response.statusCode} - ${response.body}');

          if (response.statusCode == 200) {
            print('DEBUG: Success with endpoint: $endpoint');
            return true;
          } else if (response.statusCode == 401) {
            print('ERROR: Unauthorized (Invalid/Expired Token)');
            return false;
          } else {
            print(
                'DEBUG: Failed with endpoint: $endpoint (${response.statusCode})');
          }
        } catch (e) {
          print('DEBUG: Error with endpoint: $endpoint - $e');
        }
      }

      print('ERROR: All endpoints failed for cancel order');
      return false;
    } catch (e) {
      print('ERROR: Cancel order exception: $e');
      return false;
    }
  }
}

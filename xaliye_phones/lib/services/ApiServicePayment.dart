import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiServicePayment {
  static const String baseUrl = 'http://10.0.2.2:8000';

  static Future<Map<String, dynamic>> processPayment({
    required String orderId,
    required String paymentMethod,
    required double amount,
    required String phoneNumber,
  }) async {
    try {
      // ✅ 1) Validate phone number format
      if (!phoneNumber.startsWith("252") || phoneNumber.length < 12) {
        return {
          'success': false,
          'message':
              'Phone number must start with 252 and be at least 12 digits',
        };
      }

      final referenceId = "REF${DateTime.now().millisecondsSinceEpoch}";
      final invoiceId = "INV${DateTime.now().millisecondsSinceEpoch}";

      // ✅ 2) Send as query parameters (like web version)
      final response = await http.post(
        Uri.parse('$baseUrl/payment/checkout').replace(queryParameters: {
          'account_no': phoneNumber,
          'reference_id': referenceId,
          'invoice_id': invoiceId,
          'amount': amount.toStringAsFixed(2),
        }),
        headers: {'Content-Type': 'application/json'},
      );

      print('Payment API Response Status: ${response.statusCode}');
      print('Payment API Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        // ✅ 3) Handle different response scenarios
        if (data['success'] == true) {
          return {
            'success': true,
            'message': 'Payment successful! Your order has been placed.',
            'data': data['data'],
          };
        } else {
          // ✅ 4) Extract error description
          String errorMessage =
              data['message'] ?? 'Payment failed. Please try again.';

          if (data['data'] != null &&
              data['data']['params'] != null &&
              data['data']['params']['description'] != null) {
            errorMessage = data['data']['params']['description'];
          }

          return {
            'success': false,
            'message': errorMessage,
            'data': data['data'],
          };
        }
      } else if (response.statusCode == 422) {
        // ✅ 5) Handle validation errors
        final errorData = json.decode(response.body);
        String errorMessage =
            'Invalid payment data. Please check your phone number.';

        if (errorData['detail'] != null) {
          errorMessage = errorData['detail'].toString();
        }

        return {
          'success': false,
          'message': errorMessage,
        };
      } else {
        return {
          'success': false,
          'message': 'Payment failed. Please try again.',
        };
      }
    } catch (e) {
      print('Payment error: $e');
      return {
        'success': false,
        'message': 'Network error. Please try again.',
      };
    }
  }

  // Simulated payment for testing
  static Future<bool> simulatePayment({
    required String paymentMethod,
    required double amount,
  }) async {
    try {
      // Simulate API call delay
      await Future.delayed(const Duration(seconds: 2));

      // Simulate success (90% success rate)
      final random = DateTime.now().millisecond % 10;
      return random < 9; // 90% success rate
    } catch (e) {
      print('Simulated payment error: $e');
      return false;
    }
  }
}

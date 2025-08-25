import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/phone.dart';
import '../colors.dart';
import '../pages/order_form_page.dart';
import '../pages/login_page.dart';

class OrderNowButton extends StatelessWidget {
  final Phone phone;
  final VoidCallback? onLoginStateChanged;
  final bool isLoading;

  const OrderNowButton({
    super.key,
    required this.phone,
    this.onLoginStateChanged,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: isLoading
          ? null
          : () async {
              // Check if user is logged in
              final prefs = await SharedPreferences.getInstance();
              final token = prefs.getString('access_token');

              if (token == null || token.isEmpty) {
                // Show login required dialog for guests
                _showLoginRequiredDialog(context);
                return;
              }

              // Always navigate to OrderFormPage
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => OrderFormPage(
                    phone: phone,
                    onLoginStateChanged: onLoginStateChanged,
                  ),
                ),
              );
            },
      icon: const Icon(Icons.payment),
      label: isLoading
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: Colors.white),
            )
          : const Text('Order Now'),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  void _showLoginRequiredDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.payment, color: AppColors.primary),
              const SizedBox(width: 8),
              const Text('Login Required'),
            ],
          ),
          content: const Text(
            'You need to login to place an order. Please login to continue with your purchase.',
            style: TextStyle(fontSize: 16),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                // Navigate to login page
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const LoginPage(),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Login'),
            ),
          ],
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../context/cart_context.dart';
import '../models/phone.dart';
import '../colors.dart';
import '../pages/login_page.dart';

class AddToCartButton extends StatelessWidget {
  final Phone phone;

  const AddToCartButton({super.key, required this.phone});

  @override
  Widget build(BuildContext context) {
    return Consumer<CartContext>(
      builder: (context, cart, child) {
        final isInCart = cart.items.any((item) => item.phone.id == phone.id);

        return OutlinedButton.icon(
          onPressed: () async {
            // Check if user is logged in
            final prefs = await SharedPreferences.getInstance();
            final token = prefs.getString('access_token');

            if (token == null || token.isEmpty) {
              // Show login required dialog for guests
              _showLoginRequiredDialog(context);
              return;
            }

            cart.addToCart(phone);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('${phone.brand} ${phone.model} added to cart'),
                backgroundColor: Colors.green,
                action: SnackBarAction(
                  label: 'View Cart',
                  onPressed: () {
                    Navigator.of(context).pushNamed('/cart');
                  },
                ),
              ),
            );
          },
          icon: Icon(
            isInCart ? Icons.check : Icons.shopping_cart,
            color: AppColors.primary,
          ),
          label: Text(
            isInCart ? 'In Cart' : 'Add to Cart',
            style: const TextStyle(color: AppColors.primary),
          ),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            side: BorderSide(color: AppColors.primary),
          ),
        );
      },
    );
  }

  void _showLoginRequiredDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.shopping_cart, color: AppColors.primary),
              const SizedBox(width: 8),
              const Text('Login Required'),
            ],
          ),
          content: const Text(
            'You need to login to add items to cart. Please login to continue shopping.',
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

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/phone.dart';
import '../colors.dart';
import '../context/cart_context.dart';
import 'order_now_button.dart';

class PhoneCard extends StatelessWidget {
  final Phone phone;
  final VoidCallback? onTap;
  final VoidCallback? onLoginStateChanged;
  final bool showOrderButtons;

  const PhoneCard({
    super.key,
    required this.phone,
    this.onTap,
    this.onLoginStateChanged,
    this.showOrderButtons = true, // Default to true for backward compatibility
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.grey[200]!,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 8,
              offset: const Offset(0, 3),
              spreadRadius: 1,
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(12.0), // Reduced padding
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min, // Added to prevent overflow
            children: [
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    phone.imageUrl,
                    width: 60, // Reduced size
                    height: 60, // Reduced size
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      print(
                          'Image loading error for ${phone.imageUrl}: $error');
                      return Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.phone_android,
                          color: Colors.grey,
                          size: 30,
                        ),
                      );
                    },
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 8), // Reduced spacing
              Flexible(
                // Added Flexible to prevent overflow
                child: Text(
                  '${phone.brand} – ${phone.model}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14, // Reduced font size
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 4), // Reduced spacing
              Row(
                children: [
                  Text('Rating: ',
                      style: TextStyle(color: Colors.black87, fontSize: 12)),
                  Text(
                    phone.rating.toStringAsFixed(2),
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                        fontSize: 12),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.star, color: Colors.amber, size: 14),
                ],
              ),
              const SizedBox(height: 2), // Reduced spacing
              Text('Price: \$${phone.price}',
                  style: TextStyle(color: Colors.black87, fontSize: 12)),
              Text('RAM: ${phone.ram}',
                  style: TextStyle(color: Colors.black87, fontSize: 12)),
              Text('Storage: ${phone.storage}',
                  style: TextStyle(color: Colors.black87, fontSize: 12)),
              const SizedBox(height: 8), // Reduced spacing
              if (showOrderButtons) ...[
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          // Check if user is logged in
                          final prefs = await SharedPreferences.getInstance();
                          final token = prefs.getString('access_token');

                          if (token == null || token.isEmpty) {
                            // Show login required dialog for guests
                            _showLoginRequiredDialog(context);
                            return;
                          }

                          context.read<CartContext>().addToCart(phone);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                  '${phone.brand} ${phone.model} added to cart'),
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
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey.shade200,
                          foregroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(
                              vertical: 8), // Reduced padding
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.shopping_cart,
                                color: AppColors.primary, size: 16),
                            const SizedBox(width: 4),
                            const Text('Add to Cart',
                                style: TextStyle(
                                    color: AppColors.primary, fontSize: 12)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8), // Reduced spacing
                    Expanded(
                      child: OrderNowButton(
                        phone: phone,
                        onLoginStateChanged: onLoginStateChanged,
                      ),
                    ),
                  ],
                ),
              ] else ...[
                // Show login prompt instead of order buttons
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(8), // Reduced padding
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.lock, color: Colors.grey.shade600, size: 16),
                      const SizedBox(width: 6),
                      Text(
                        'Login to order',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w500,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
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
              Icon(Icons.lock, color: AppColors.primary),
              const SizedBox(width: 8),
              const Text('Login Required'),
            ],
          ),
          content: const Text(
            'You need to login to add items to cart. Would you like to login now?',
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
                Navigator.pushReplacementNamed(context, '/login');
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

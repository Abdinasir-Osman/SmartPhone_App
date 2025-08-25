import 'package:flutter/material.dart';
import '../models/phone.dart';
import '../colors.dart';
import '../widgets/order_now_button.dart';
import '../widgets/add_to_cart_button.dart';
import '../widgets/favorite_button.dart';
import 'recommended_page.dart';
import '../services/auth_service.dart';

class PhoneDetailsPage extends StatefulWidget {
  final Phone phone;
  final VoidCallback? onLoginStateChanged;
  const PhoneDetailsPage({
    super.key,
    required this.phone,
    this.onLoginStateChanged,
  });

  @override
  State<PhoneDetailsPage> createState() => _PhoneDetailsPageState();
}

class _PhoneDetailsPageState extends State<PhoneDetailsPage> {
  bool _isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  void _checkLoginStatus() async {
    final isLoggedIn = await AuthService.isLoggedIn();
    if (mounted) {
      setState(() {
        _isLoggedIn = isLoggedIn;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.light,
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.primary, AppColors.dark],
            ),
          ),
        ),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Phone Details',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: AppColors.primary),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Main phone details
            Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 400),
                margin:
                    const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.light,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                  border: Border.all(
                      color: AppColors.primary.withOpacity(0.3), width: 1),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Phone Image with Favorite Button
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.network(
                            widget.phone.imageUrl,
                            width: 180,
                            height: 180,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: 180,
                                height: 180,
                                decoration: BoxDecoration(
                                  color: Colors.grey[200],
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Icon(
                                  Icons.phone_android,
                                  color: Colors.grey,
                                  size: 80,
                                ),
                              );
                            },
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Container(
                                width: 180,
                                height: 180,
                                decoration: BoxDecoration(
                                  color: Colors.grey[200],
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Center(
                                  child: CircularProgressIndicator(
                                    strokeWidth: 3,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        // Favorite button removed from phone details page
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Title
                    Text(
                      '${widget.phone.brand} – ${widget.phone.model}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                        color: AppColors.dark,
                        fontFamily: 'Segoe',
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    // Details Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border(
                          left: BorderSide(color: AppColors.primary, width: 4),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Waxaan kuu haynaa xulashada ugu fiican!",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                              fontSize: 16,
                              fontFamily: 'Segoe',
                            ),
                          ),
                          const SizedBox(height: 12),
                          _detailRow("Brand:", widget.phone.brand),
                          _detailRow("Model:", widget.phone.model),
                          _detailRow("RAM:", widget.phone.ram.toString()),
                          _detailRow(
                              "Storage:", widget.phone.storage.toString()),
                          _detailRow("Rating:", widget.phone.rating.toString()),
                          _detailRow("Price:", "\$${widget.phone.price}"),
                        ],
                      ),
                    ),
                    // Action Buttons
                    Row(
                      children: [
                        Expanded(
                          child: AddToCartButton(phone: widget.phone),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OrderNowButton(
                            phone: widget.phone,
                            onLoginStateChanged: widget.onLoginStateChanged,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16), // Extra space at bottom
                  ],
                ),
              ),
            ),

            // Recommended phones section
            RecommendedPage(model: widget.phone.model),
          ],
        ),
      ),
    );
  }

  static Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(
                fontWeight: FontWeight.bold, color: AppColors.primary),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: const TextStyle(
                color: AppColors.dark, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

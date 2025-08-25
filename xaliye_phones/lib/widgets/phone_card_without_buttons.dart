import 'package:flutter/material.dart';
import '../models/phone.dart';
import '../colors.dart';
import '../pages/phone_details_page.dart';
import 'favorite_button.dart';
import '../services/auth_service.dart';

class PhoneCardWithoutButtons extends StatefulWidget {
  final Phone phone;

  const PhoneCardWithoutButtons({
    super.key,
    required this.phone,
  });

  @override
  State<PhoneCardWithoutButtons> createState() =>
      _PhoneCardWithoutButtonsState();
}

class _PhoneCardWithoutButtonsState extends State<PhoneCardWithoutButtons> {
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
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          // Navigate to phone details page for both users and guests
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PhoneDetailsPage(phone: widget.phone),
            ),
          );
        },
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
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Center(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          widget.phone.imageUrl,
                          width: 70,
                          height: 70,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 70,
                              height: 70,
                              decoration: BoxDecoration(
                                color: Colors.grey[200],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.phone_android,
                                    color: Colors.grey[400],
                                    size: 25,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    widget.phone.brand,
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 8,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Container(
                              width: 70,
                              height: 70,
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
                    const SizedBox(height: 4),
                    Text(
                      '${widget.phone.brand} – ${widget.phone.model}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Text('Rating: ',
                            style:
                                TextStyle(color: Colors.black87, fontSize: 8)),
                        Text(
                          widget.phone.rating.toStringAsFixed(2),
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                              fontSize: 8),
                        ),
                        const SizedBox(width: 2),
                        Icon(Icons.star, color: Colors.amber, size: 8),
                      ],
                    ),
                    const SizedBox(height: 1),
                    Text('Price: \$${widget.phone.price}',
                        style: TextStyle(color: Colors.black87, fontSize: 8)),
                    Text('RAM: ${widget.phone.ram}',
                        style: TextStyle(color: Colors.black87, fontSize: 8)),
                    Text('Storage: ${widget.phone.storage}',
                        style: TextStyle(color: Colors.black87, fontSize: 8)),
                  ],
                ),
              ),
              // Favorite button removed from horizontal cards
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../models/phone.dart';
import '../services/api_service.dart';
import '../widgets/horizontal_phone_list.dart';

class RecommendedPage extends StatefulWidget {
  final String model;

  const RecommendedPage({super.key, required this.model});

  @override
  State<RecommendedPage> createState() => _RecommendedPageState();
}

class _RecommendedPageState extends State<RecommendedPage> {
  List<Phone> recommendedPhones = [];
  List<Phone> userLikeYouPhones = [];
  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _loadRecommendedPhones();
  }

  Future<void> _loadRecommendedPhones() async {
    try {
      setState(() {
        isLoading = true;
        error = null;
      });

      // Load both sections separately like the web app
      final recommendedResult =
          await ApiService.fetchRecommendedPhones(widget.model);
      final userLikeYouResult = await ApiService.fetchUserLikeYouPhones();

      setState(() {
        recommendedPhones = recommendedResult;
        userLikeYouPhones = userLikeYouResult;
        isLoading = false;
      });
    } catch (e) {
      print('Error loading recommended phones: $e');
      setState(() {
        // If API fails, use fallback phones
        recommendedPhones = _createFallbackPhones();
        userLikeYouPhones = _createFallbackPhones();
        isLoading = false;
      });
    }
  }

  List<Phone> _createFallbackPhones() {
    return [
      Phone(
        id: 1,
        brand: 'Apple',
        model: 'iPhone 13',
        ram: 4.0,
        storage: 128.0,
        rating: 4.5,
        price: 999.0,
        imageUrl: 'https://example.com/iphone13.jpg',
        description: 'Latest iPhone with advanced features',
      ),
      Phone(
        id: 2,
        brand: 'Samsung',
        model: 'Galaxy S21',
        ram: 8.0,
        storage: 256.0,
        rating: 4.3,
        price: 799.0,
        imageUrl: 'https://example.com/galaxys21.jpg',
        description: 'Premium Android smartphone',
      ),
      Phone(
        id: 3,
        brand: 'Google',
        model: 'Pixel 6',
        ram: 8.0,
        storage: 128.0,
        rating: 4.4,
        price: 599.0,
        imageUrl: 'https://example.com/pixel6.jpg',
        description: 'Google\'s flagship phone',
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              error!,
              style: const TextStyle(color: Colors.red),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadRecommendedPhones,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        // People also viewed these phones - Horizontal scroll
        if (recommendedPhones.isNotEmpty)
          HorizontalPhoneList(
            title: 'Realted phones',
            phones: recommendedPhones,
          ),

        const SizedBox(height: 32),

        // Users like you also bought - Horizontal scroll
        if (userLikeYouPhones.isNotEmpty)
          HorizontalPhoneList(
            title: 'Users like you also bought',
            phones: userLikeYouPhones,
          ),

        // Show message if no recommendations
        if (recommendedPhones.isEmpty && userLikeYouPhones.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Text(
                'No recommendations available',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

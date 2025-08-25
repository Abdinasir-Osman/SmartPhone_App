import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/phone.dart';
import '../services/api_service.dart';
import '../colors.dart';
import '../widgets/phone_card_home.dart';
import 'phone_details_page.dart';

class FavoritePage extends StatefulWidget {
  final VoidCallback? onLoginStateChanged;

  const FavoritePage({super.key, this.onLoginStateChanged});

  @override
  State<FavoritePage> createState() => _FavoritePageState();
}

class _FavoritePageState extends State<FavoritePage> {
  List<Phone> favoritePhones = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFavoritePhones();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Automatic refresh when page becomes visible
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadFavoritePhones();
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _loadFavoritePhones() async {
    setState(() {
      isLoading = true;
    });

    try {
      final allPhones = await ApiService.fetchPhones();

      final prefs = await SharedPreferences.getInstance();
      final favoriteIds = prefs.getStringList('favorites') ?? [];
      // Also check favorite_ids for compatibility
      final favoriteIdsAlt = prefs.getStringList('favorite_ids') ?? [];
      final allFavoriteIds = [...favoriteIds, ...favoriteIdsAlt];

      // Filter phones that exist in API response
      final favorites = allPhones.where((phone) {
        // Create a consistent ID based on brand and model
        final consistentId = '${phone.brand}_${phone.model}'
            .replaceAll(' ', '_')
            .replaceAll('.', '_')
            .toLowerCase();
        final isFavorite = allFavoriteIds.contains(consistentId);

        return isFavorite;
      }).toList();

      setState(() {
        favoritePhones = favorites;
        isLoading = false;
      });

      // Debug: Print favorite phones for verification
      print(
          'DEBUG: Favorite page - loaded ${favorites.length} favorite phones');
      print('DEBUG: All favorite IDs: $allFavoriteIds');
      print('DEBUG: Looking for these exact IDs in API response...');
      print('DEBUG: Total phones from API: ${allPhones.length}');

      // Debug: Check each favorite ID against available phones
      for (String favoriteId in allFavoriteIds) {
        print('DEBUG: Looking for favorite ID: "$favoriteId"');
        final matchingPhone = allPhones.where((phone) {
          final consistentId = '${phone.brand}_${phone.model}'
              .replaceAll(' ', '_')
              .replaceAll('.', '_')
              .toLowerCase();
          print(
              'DEBUG: Comparing with phone: "${phone.brand}" "${phone.model}" -> "$consistentId"');
          return consistentId == favoriteId;
        }).toList();
        if (matchingPhone.isNotEmpty) {
          print(
              'DEBUG: ✅ MATCH FOUND: Favorite ID $favoriteId matches phone: ${matchingPhone.first.brand} ${matchingPhone.first.model}');
        } else {
          print(
              'DEBUG: ❌ NO MATCH: Favorite ID $favoriteId has NO MATCHING PHONE in API response');
        }
      }

      for (int i = 0; i < favorites.length; i++) {
        final phone = favorites[i];
        print(
            'DEBUG: Favorite ${i + 1} - ID: ${phone.id}, Brand: ${phone.brand}, Model: ${phone.model}, ImageUrl: "${phone.imageUrl}"');
      }

      // Debug: Print first 5 phones to see what's available
      for (int i = 0; i < allPhones.length && i < 5; i++) {
        final phone = allPhones[i];
        final consistentId = '${phone.brand}_${phone.model}'
            .replaceAll(' ', '_')
            .replaceAll('.', '_')
            .toLowerCase();
        print(
            'DEBUG: API Phone ${i + 1} - ID: ${phone.id}, Brand: "${phone.brand}", Model: "${phone.model}", Consistent ID: "$consistentId"');
      }
    } catch (e) {
      print('DEBUG: Favorite page - error loading phones: $e');
      setState(() {
        isLoading = false;
      });

      // Show error message to user
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading favorites: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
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
        title: RichText(
          text: const TextSpan(
            children: [
              TextSpan(
                text: 'My ',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                  fontFamily: 'Segoe',
                ),
              ),
              TextSpan(
                text: 'Favorites',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                  fontFamily: 'Segoe',
                ),
              ),
            ],
          ),
        ),
        centerTitle: true,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () {
              setState(() {
                isLoading = true;
              });
              _loadFavoritePhones();
            },
            tooltip: 'Refresh phones list',
          ),
          IconButton(
            icon: const Icon(Icons.clear_all, color: Colors.white),
            onPressed: () async {
              // Show confirmation dialog
              final shouldClear = await showDialog<bool>(
                context: context,
                builder: (BuildContext context) {
                  return AlertDialog(
                    title: const Text('Clear All Favorites'),
                    content: const Text(
                        'Are you sure you want to remove all your favorite phones? This action cannot be undone.'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        child: const Text('Clear All',
                            style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  );
                },
              );

              if (shouldClear == true) {
                final prefs = await SharedPreferences.getInstance();
                await prefs.remove('favorites');

                // Clear all favorite IDs to ensure home page icons are updated
                await prefs.remove('favorite_ids');

                _loadFavoritePhones();

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('All favorites cleared'),
                    backgroundColor: Colors.orange,
                    duration: Duration(seconds: 2),
                  ),
                );
              }
            },
            tooltip: 'Clear all favorites',
          ),
        ],
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.favorite_border,
              size: 80,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'Favorites Section Removed',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'This section has been cleared',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

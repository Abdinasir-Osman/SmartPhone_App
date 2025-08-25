import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/phone.dart';

class FavoriteButton extends StatefulWidget {
  final Phone phone;
  final double size;
  final Color? color;

  const FavoriteButton({
    super.key,
    required this.phone,
    this.size = 24,
    this.color,
  });

  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton> {
  bool isFavorite = false;

  @override
  void initState() {
    super.initState();
    _checkFavoriteStatus();
  }

  Future<void> _checkFavoriteStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = prefs.getStringList('favorites') ?? [];
    final favoriteIds = prefs.getStringList('favorite_ids') ?? [];

    // Create a consistent ID based on brand and model
    final consistentId = '${widget.phone.brand}_${widget.phone.model}'
        .replaceAll(' ', '_')
        .replaceAll('.', '_')
        .toLowerCase();

    // Check both keys for compatibility
    final isInFavorites = favorites.contains(consistentId);
    final isInFavoriteIds = favoriteIds.contains(consistentId);

    setState(() {
      isFavorite = isInFavorites || isInFavoriteIds;
    });
  }

  Future<void> _toggleFavorite() async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = prefs.getStringList('favorites') ?? [];
    final favoriteIds = prefs.getStringList('favorite_ids') ?? [];

    // Create a consistent ID based on brand and model
    final consistentId = '${widget.phone.brand}_${widget.phone.model}'
        .replaceAll(' ', '_')
        .replaceAll('.', '_')
        .toLowerCase();

    print(
        'DEBUG: Before toggle - Phone ID: ${widget.phone.id}, Consistent ID: $consistentId, isFavorite: $isFavorite');
    print('DEBUG: Before toggle - favorites: $favorites');
    print('DEBUG: Before toggle - favoriteIds: $favoriteIds');

    setState(() {
      if (isFavorite) {
        favorites.remove(consistentId);
        favoriteIds.remove(consistentId);
      } else {
        favorites.add(consistentId);
        favoriteIds.add(consistentId);
      }
      isFavorite = !isFavorite;
    });

    print('DEBUG: After toggle - isFavorite: $isFavorite');
    print('DEBUG: After toggle - favorites: $favorites');
    print('DEBUG: After toggle - favoriteIds: $favoriteIds');

    // Save to both keys for compatibility
    await prefs.setStringList('favorites', favorites);
    await prefs.setStringList('favorite_ids', favoriteIds);

    // Verify the save worked
    final savedFavorites = prefs.getStringList('favorites') ?? [];
    final savedFavoriteIds = prefs.getStringList('favorite_ids') ?? [];
    print('DEBUG: After save - savedFavorites: $savedFavorites');
    print('DEBUG: After save - savedFavoriteIds: $savedFavoriteIds');

    // Force rebuild of parent widget to update favorite page
    if (mounted) {
      setState(() {});
    }

    // Show snackbar with navigation option
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isFavorite
            ? '${widget.phone.brand} ${widget.phone.model} added to favorites'
            : '${widget.phone.brand} ${widget.phone.model} removed from favorites'),
        backgroundColor: isFavorite ? Colors.green : Colors.orange,
        duration: const Duration(seconds: 3),
        action: isFavorite
            ? SnackBarAction(
                label: 'View Favorites',
                textColor: Colors.white,
                onPressed: () {
                  // Navigate to favorite page
                  Navigator.pushNamed(context, '/favorites');
                },
              )
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _toggleFavorite,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(
          isFavorite ? Icons.favorite : Icons.favorite_border,
          color: isFavorite ? Colors.red : (widget.color ?? Colors.grey),
          size: widget.size,
        ),
      ),
    );
  }
}

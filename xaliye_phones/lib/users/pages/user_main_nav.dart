import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../colors.dart';
import '../../pages/home_page.dart';
import '../../pages/cart_page.dart';
import '../../pages/favorite_page.dart';
import '../../pages/notification_page.dart';
import '../../models/user.dart';

class UserMainNav extends StatefulWidget {
  final VoidCallback? onLoginStateChanged;

  const UserMainNav({
    super.key,
    this.onLoginStateChanged,
  });

  @override
  State<UserMainNav> createState() => _UserMainNavState();
}

class _UserMainNavState extends State<UserMainNav> {
  int _currentIndex = 0;
  User? currentUser;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final userData = prefs.getString('user_data');

    if (userData != null) {
      try {
        final userMap = Map<String, dynamic>.from(
          json.decode(userData) as Map,
        );
        setState(() {
          currentUser = User.fromJson(userMap);
        });
      } catch (e) {
        print('Error loading user data: $e');
      }
    }
  }

  List<Widget> get _userTabs => [
        const HomePage(),
        const CartPage(),
        // const FavoritePage(), // Favorite page removed
        NotificationPage(
          userId: currentUser?.id?.toString() ?? '0',
          userRole: 'user',
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _userTabs[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: Colors.grey,
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart),
            label: 'Cart',
          ),
          // BottomNavigationBarItem(
          //   icon: Icon(Icons.favorite),
          //   label: 'Favorites',
          // ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: 'Notifications',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

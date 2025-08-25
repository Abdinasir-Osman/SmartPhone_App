import 'package:flutter/material.dart';
import '../colors.dart';
import 'home_page.dart';
import 'login_page.dart';
import 'signup_page.dart';
import '../users/pages/user_main_with_drawer.dart';

class MainNavPage extends StatefulWidget {
  final bool isLoggedIn;
  final VoidCallback onLoginStateChanged;

  const MainNavPage({
    super.key,
    required this.isLoggedIn,
    required this.onLoginStateChanged,
  });

  @override
  State<MainNavPage> createState() => _MainNavPageState();
}

class _MainNavPageState extends State<MainNavPage> {
  int _selectedIndex = 0;

  @override
  void didUpdateWidget(MainNavPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reset index when login state changes
    if (oldWidget.isLoggedIn != widget.isLoggedIn) {
      setState(() {
        _selectedIndex = 0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // If user is logged in, show sidebar version with dashboard, orders, settings
    if (widget.isLoggedIn) {
      return UserMainWithDrawer(
        onLoginStateChanged: widget.onLoginStateChanged,
      );
    }

    // Tabs for guest user - show only home, login, signup
    List<Widget> guestTabs = [
      HomePage(onLoginStateChanged: widget.onLoginStateChanged),
      LoginPage(onLoginStateChanged: widget.onLoginStateChanged),
      SignupPage(onLoginStateChanged: widget.onLoginStateChanged),
    ];

    return Scaffold(
      body: guestTabs[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: AppColors.dark,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: Colors.white,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
        currentIndex: _selectedIndex,
        onTap: (index) async {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.login),
            label: 'Login',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_add),
            label: 'Signup',
          ),
        ],
      ),
    );
  }
}

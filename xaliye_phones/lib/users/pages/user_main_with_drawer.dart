import 'package:flutter/material.dart';
import 'package:flutter_zoom_drawer/flutter_zoom_drawer.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import '../../colors.dart';
import '../../models/user.dart';
import '../services/user_service.dart';
import '../widgets/user_sidebar.dart';
import '../../pages/home_page.dart';
import '../../pages/cart_page.dart';
import '../../pages/my_orders_page.dart';
import '../../context/cart_context.dart';
import 'user_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserMainWithDrawer extends StatefulWidget {
  final VoidCallback? onLoginStateChanged;

  const UserMainWithDrawer({
    super.key,
    this.onLoginStateChanged,
  });

  @override
  State<UserMainWithDrawer> createState() => _UserMainWithDrawerState();
}

class _UserMainWithDrawerState extends State<UserMainWithDrawer> {
  final ZoomDrawerController _drawerController = ZoomDrawerController();
  User? currentUser;
  int _currentIndex = 0;
  String? userToken;
  Timer? _refreshTimer;

  List<Widget> get _pages => [
        HomePage(
            onLoginStateChanged: widget.onLoginStateChanged, showAppBar: false),
        const CartPage(),
        MyOrdersPage(onRefresh: _refreshOrders),
        const UserSettings(),
      ];

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _startAutoRefresh();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');

    if (token != null && token.isNotEmpty) {
      setState(() {
        userToken = token;
      });

      try {
        final user = await UserService.getUserProfile(token);
        if (mounted) {
          setState(() {
            currentUser = user;
          });
        }
      } catch (e) {
        print('DEBUG: Error loading user data: $e');
        // If API call fails, still show dashboard but with limited functionality
      }
    } else {
      // If no token, show login required immediately
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showLoginRequiredDialog();
      });
    }
  }

  void _refreshOrders() {
    setState(() {
      // This will trigger a rebuild of the MyOrdersPage
      // The MyOrdersPage will reload its data when widget is rebuilt
    });
  }

  void _startAutoRefresh() {
    // Start automatic refresh every 30 seconds
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (mounted && _currentIndex == 2) {
        // Only refresh when on Orders tab
        _refreshOrders();
      }
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  void _showLoginRequiredDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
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
            'You need to login to access the dashboard. Please login first.',
            style: TextStyle(fontSize: 16),
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                if (widget.onLoginStateChanged != null) {
                  widget.onLoginStateChanged!();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Go to Login'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ZoomDrawer(
      controller: _drawerController,
      menuScreen: UserSidebar(
        controller: _drawerController,
        user: currentUser,
        onLoginStateChanged: widget.onLoginStateChanged,
      ),
      mainScreen: _buildMainScreen(),
      borderRadius: 24.0,
      showShadow: true,
      angle: 0.0,
      slideWidth: MediaQuery.of(context).size.width * 0.85,
      menuBackgroundColor: AppColors.dark,
    );
  }

  Widget _buildMainScreen() {
    return Scaffold(
      backgroundColor: AppColors.light,
      appBar: _buildAppBar(),
      body: userToken == null
          ? _buildLoginRequired()
          : IndexedStack(
              index: _currentIndex,
              children: _pages,
            ),
      bottomNavigationBar: userToken != null
          ? BottomNavigationBar(
              type: BottomNavigationBarType.fixed,
              backgroundColor: AppColors.dark,
              selectedItemColor: AppColors.primary,
              unselectedItemColor: Colors.white,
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
                BottomNavigationBarItem(
                  icon: Icon(Icons.shopping_bag),
                  label: 'Orders',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.settings),
                  label: 'Settings',
                ),
              ],
            )
          : null,
    );
  }

  PreferredSizeWidget _buildAppBar() {
    switch (_currentIndex) {
      case 0: // Home
        return AppBar(
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.primary, AppColors.dark],
              ),
            ),
          ),
          foregroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () {
              _drawerController.toggle?.call();
            },
          ),
          title: RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: 'Xaliye ',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 22,
                    fontFamily: 'Segoe',
                  ),
                ),
                TextSpan(
                  text: 'Phones',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 22,
                    fontFamily: 'Segoe',
                  ),
                ),
              ],
            ),
          ),
        );
      case 1: // Cart
        return AppBar(
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.primary, AppColors.dark],
              ),
            ),
          ),
          foregroundColor: Colors.white,
          elevation: 0,
          title: const Text(
            'Cart',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),
          centerTitle: true,
          actions: [
            Consumer<CartContext>(
              builder: (context, cart, child) {
                if (cart.items.isEmpty) return const SizedBox.shrink();
                return IconButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Clear Cart'),
                        content: const Text(
                            'Are you sure you want to clear all items from your cart?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('Cancel'),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              cart.clearCart();
                              Navigator.of(context).pop();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Cart cleared successfully'),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Clear'),
                          ),
                        ],
                      ),
                    );
                  },
                  icon: const Icon(Icons.clear_all, color: Colors.white),
                );
              },
            ),
          ],
        );
      case 2: // Orders
        return AppBar(
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.primary, AppColors.dark],
              ),
            ),
          ),
          foregroundColor: Colors.white,
          elevation: 0,
          title: const Text(
            'My Orders',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),
          centerTitle: true,
          // Automatic refresh - no manual refresh button needed
        );
      case 3: // Settings
        return AppBar(
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.primary, AppColors.dark],
              ),
            ),
          ),
          foregroundColor: Colors.white,
          elevation: 0,
          title: const Text(
            'Settings',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),
          centerTitle: true,
        );
      default:
        return AppBar(
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.primary, AppColors.dark],
              ),
            ),
          ),
          foregroundColor: Colors.white,
          elevation: 0,
          title: const Text('User Panel'),
        );
    }
  }

  Widget _buildLoginRequired() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.lock,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'Dashboard Access',
            style: TextStyle(
              fontSize: 20,
              color: Colors.grey[600],
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Login required to access dashboard features',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              if (widget.onLoginStateChanged != null) {
                widget.onLoginStateChanged!();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: const Text('Login to Continue'),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:xaliye_phones/super/pages/super_admin_dashboard.dart';
import '../pages/super_users.dart';
import '../pages/super_settings.dart';
import '../pages/add_user_page.dart';
import '../pages/reports_page.dart';
import '../pages/analytics_page.dart';
import '../../pages/notification_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SuperSidebar extends StatelessWidget {
  final String? currentPage;
  final VoidCallback? onPageChanged;

  const SuperSidebar({
    super.key,
    this.currentPage,
    this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    // Custom colors for Super Admin
    final Color softIvory = Color(0xFFECE5D8); // Coffee color
    final Color darkCocoa = Color(0xFF321B15);
    final Color coffeeColor = Color(0xFF4A2C20);

    return Container(
      width: 250,
      color: coffeeColor, // Coffee color for entire sidebar
      child: Column(
        children: [
          // Header with Text
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(left: 30, right: 70, top: 60, bottom: 20),
            color: coffeeColor, // Coffee background for header
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Xaliye  Phones',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Segoe',
                    decoration: TextDecoration.underline,
                    decorationColor: Colors.yellow,
                    decorationThickness: 2,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Super Admin',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontFamily: 'Segoe',
                    decoration: TextDecoration.underline,
                    decorationColor: Colors.yellow,
                    decorationThickness: 2,
                  ),
                ),
              ],
            ),
          ),

          // Menu Items - coffee background with white text
          Expanded(
            child: Container(
              width: double.infinity,
              color: coffeeColor, // Coffee color for menu area
              child: ListView(
                padding: EdgeInsets.only(top: 10), // Reduced top padding
                children: [
                  _buildMenuItem(
                    context,
                    Icons.dashboard,
                    'Dashboard',
                    'SuperDashboard',
                    Colors.white, // White text on coffee background
                    Colors.white.withOpacity(0.2), // Selected background
                  ),
                  _buildMenuItem(
                    context,
                    Icons.people,
                    'Users',
                    'SuperUsers',
                    Colors.white, // White text on coffee background
                    Colors.white.withOpacity(0.2), // Selected background
                  ),
                  _buildMenuItem(
                    context,
                    Icons.analytics,
                    'Analytics',
                    'Analytics',
                    Colors.white, // White text on coffee background
                    Colors.white.withOpacity(0.2), // Selected background
                  ),
                  _buildMenuItem(
                    context,
                    Icons.assessment,
                    'Reports',
                    'Reports',
                    Colors.white, // White text on coffee background
                    Colors.white.withOpacity(0.2), // Selected background
                  ),
                  _buildMenuItem(
                    context,
                    Icons.settings,
                    'Settings',
                    'SuperSettings',
                    Colors.white, // White text on coffee background
                    Colors.white.withOpacity(0.2), // Selected background
                  ),
                  _buildMenuItem(
                    context,
                    Icons.notifications_active,
                    'Notifications',
                    'Notifications',
                    Colors.white, // White text on coffee background
                    Colors.white.withOpacity(0.2), // Selected background
                  ),
                  _buildMenuItem(
                    context,
                    Icons.person_add,
                    'Add User',
                    'AddUser',
                    Colors.white, // White text on coffee background
                    Colors.white.withOpacity(0.2), // Selected background
                  ),
                ],
              ),
            ),
          ),

          // Logout Section - coffee background
          Container(
            width: double.infinity,
            color: coffeeColor, // Coffee color for logout area
            padding: EdgeInsets.all(16),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => _showLogoutDialog(context),
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.logout,
                        color: coffeeColor, // Coffee color icon
                        size: 20,
                      ),
                      SizedBox(width: 12),
                      Text(
                        'Logout',
                        style: TextStyle(
                          color: coffeeColor, // Coffee color text
                          fontSize: 16,
                          fontFamily: 'Segoe',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context,
    IconData icon,
    String title,
    String pageName,
    Color textColor,
    Color selectedColor,
  ) {
    final isSelected = currentPage == pageName;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => _handleNavigation(context, pageName),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: isSelected ? selectedColor : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: ListTile(
            contentPadding: EdgeInsets.only(
                left: 20, right: 16), // Add left padding for tabs
            leading: Icon(
              icon,
              color: isSelected ? Colors.white : textColor,
              size: 20,
            ),
            title: Text(
              title,
              style: TextStyle(
                color: isSelected ? Colors.white : textColor,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                fontSize: 14,
                fontFamily: 'Segoe',
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _handleNavigation(BuildContext context, String pageName) {
    if (pageName == 'super_logout') {
      _showLogoutDialog(context);
    } else {
      _navigateToPage(context, pageName);
    }
  }

  void _navigateToPage(BuildContext context, String pageName) {
    if (onPageChanged != null) {
      onPageChanged!();
    }

    switch (pageName) {
      case 'SuperDashboard':
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const SuperAdminDashboard()),
        );
        break;
      case 'SuperUsers':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const SuperUsers()),
        );
        break;
      case 'SuperSettings':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const SuperSettings()),
        );
        break;
      case 'Analytics':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const AnalyticsPage()),
        );
        break;
      case 'Reports':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ReportsPage()),
        );
        break;
      case 'AddUser':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const AddUserPage()),
        );
        break;
      case 'Notifications':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => NotificationPage(
              userId: 'superadmin', // Superadmin doesn't have specific user ID
              userRole: 'superadmin',
            ),
          ),
        );
        break;
    }
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.logout, color: Colors.red),
              const SizedBox(width: 8),
              Text('Logout', style: TextStyle(color: Colors.red)),
            ],
          ),
          content: const Text(
            'Are you sure you want to logout from Super Admin?',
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
                _performLogout(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );
  }

  void _performLogout(BuildContext context) async {
    // Clear super admin token
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('super_admin_token');
    await prefs.remove('superadmin_token');

    // Show logout success message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Successfully logged out from Super Admin'),
        backgroundColor: Colors.green,
      ),
    );

    // Trigger role refresh if callback is provided
    if (onPageChanged != null) {
      onPageChanged!();
    }

    // Navigate to main page
    Navigator.of(context).pushNamedAndRemoveUntil(
      '/',
      (route) => false,
    );
  }
}

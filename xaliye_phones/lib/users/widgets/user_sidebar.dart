import 'package:flutter/material.dart';
import 'package:flutter_zoom_drawer/flutter_zoom_drawer.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../colors.dart';
import '../../models/user.dart';
import '../../pages/favorite_page.dart';
import '../../pages/contact_page.dart';
import '../../pages/notification_page.dart';
import '../../widgets/notification_dropdown.dart';
import 'package:shared_preferences/shared_preferences.dart';

// USER SIDEBAR - For users with "role": "user" from backend
// This sidebar provides user-specific features like orders, favorites, contacts
class UserSidebar extends StatefulWidget {
  final ZoomDrawerController controller;
  final User? user;
  final VoidCallback? onLoginStateChanged;

  const UserSidebar({
    super.key,
    required this.controller,
    this.user,
    this.onLoginStateChanged,
  });

  @override
  State<UserSidebar> createState() => _UserSidebarState();
}

class _UserSidebarState extends State<UserSidebar> {
  String? userToken;

  @override
  void initState() {
    super.initState();
    _loadUserToken();
  }

  Future<void> _loadUserToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(
        'access_token'); // Changed from 'user_token' to 'access_token'
    setState(() {
      userToken = token;
    });
  }

  @override
  Widget build(BuildContext context) {
    // If no user token, show login required
    if (userToken == null) {
      return Container(
        width: 300,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.dark,
              AppColors.primary.withOpacity(0.8),
            ],
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 60),
            const SizedBox(height: 20),
            Text(
              'Login Required',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                fontFamily: 'Segoe UI',
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Please login to access the sidebar',
              style: TextStyle(
                fontSize: 16,
                color: Colors.white.withOpacity(0.8),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    widget.controller.close?.call();
                    if (widget.onLoginStateChanged != null) {
                      widget.onLoginStateChanged!();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Login to Continue',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      width: 300,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.dark,
            AppColors.primary.withOpacity(0.9),
          ],
        ),
      ),
      child: Column(
        children: [
          // Header with user info
          Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const SizedBox(height: 40),
                // Logo
                Image.asset(
                  'assets/images/logo.png',
                  width: 120,
                  height: 120,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    // Fallback to icon if logo is not found
                    return Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.phone_android,
                        size: 60,
                        color: AppColors.primary,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Navigation menu
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 20),

                  // Menu items
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: [
                        _buildMenuItem(
                          icon: Icons.home,
                          title: 'Home',
                          subtitle: 'Main page',
                          onTap: () {
                            widget.controller.close?.call();
                            // Navigate to home
                          },
                        ),
                        // My Orders removed from sidebar
                        // Favorite menu item removed
                        _buildMenuItem(
                          icon: Icons.phone,
                          title: 'Contact Us',
                          subtitle: 'Call or WhatsApp support',
                          onTap: () {
                            widget.controller.close?.call();
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => const ContactPage(),
                              ),
                            );
                          },
                        ),
                        _buildMenuItem(
                          icon: Icons.notifications,
                          title: 'Notifications',
                          subtitle: 'Manage notifications',
                          onTap: () {
                            widget.controller.close?.call();
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => NotificationPage(
                                  userId: widget.user?.id?.toString() ?? '',
                                  userRole: 'user',
                                ),
                              ),
                            );
                          },
                        ),
                        // Text App removed from sidebar
                      ],
                    ),
                  ),

                  // Logout button
                  if (userToken != null)
                    Container(
                      padding: const EdgeInsets.all(16),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            _showLogoutDialog();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          icon: const Icon(Icons.logout, size: 20),
                          label: const Text(
                            'Logout',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.transparent,
        child: ListTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: AppColors.primary,
              size: 22,
            ),
          ),
          title: Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.dark,
              fontFamily: 'Segoe UI',
            ),
          ),
          subtitle: Text(
            subtitle,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.dark.withOpacity(0.7),
              fontFamily: 'Segoe UI',
            ),
          ),
          trailing: Icon(
            Icons.arrow_forward_ios,
            size: 18,
            color: AppColors.primary,
          ),
          onTap: onTap,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }

  void _showContactOptions() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Contact Us'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.phone, color: Colors.green),
                title: const Text('Call Support'),
                subtitle: const Text('252614301289'),
                onTap: () async {
                  Navigator.of(context).pop();
                  // Launch phone call
                  final Uri phoneUri = Uri(scheme: 'tel', path: '252614301289');
                  if (await canLaunchUrl(phoneUri)) {
                    await launchUrl(phoneUri);
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.chat, color: Colors.green),
                title: const Text('WhatsApp'),
                subtitle: const Text('252614301289'),
                onTap: () async {
                  Navigator.of(context).pop();
                  // Launch WhatsApp
                  final Uri whatsappUri =
                      Uri.parse('https://wa.me/252614301289');
                  if (await canLaunchUrl(whatsappUri)) {
                    await launchUrl(whatsappUri);
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.email, color: Colors.blue),
                title: const Text('Email'),
                subtitle: const Text('mlteam161@gmail.com'),
                onTap: () async {
                  Navigator.of(context).pop();
                  // Launch email
                  final Uri emailUri = Uri(
                    scheme: 'mailto',
                    path: 'mlteam161@gmail.com',
                  );
                  if (await canLaunchUrl(emailUri)) {
                    await launchUrl(emailUri);
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  // Text App dialog removed

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text('Are you sure you want to logout?'),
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
    // Clear user token
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');

    // Show logout success message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Successfully logged out from User'),
        backgroundColor: Colors.green,
      ),
    );

    // Close drawer first
    widget.controller.close?.call();

    // Trigger role refresh if callback is provided
    if (widget.onLoginStateChanged != null) {
      widget.onLoginStateChanged!();
    }

    // Navigate to main page
    Navigator.of(context).pushNamedAndRemoveUntil(
      '/',
      (route) => false,
    );
  }
}

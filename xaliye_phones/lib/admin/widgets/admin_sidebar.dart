import 'package:flutter/material.dart';
import 'package:flutter_zoom_drawer/flutter_zoom_drawer.dart';
import '../../colors.dart';
import '../../models/admin.dart';
import '../pages/admin_user_orders.dart';
import '../pages/admin_notification_page.dart';
import '../pages/admin_settings.dart';
import '../../pages/notification_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ADMIN SIDEBAR - For users with "role": "admin" from backend
// This sidebar provides admin-specific features like user management, order management
class AdminSidebar extends StatefulWidget {
  final ZoomDrawerController controller;
  final Admin? admin;
  final VoidCallback? onLoginStateChanged;

  const AdminSidebar({
    super.key,
    required this.controller,
    this.admin,
    this.onLoginStateChanged,
  });

  @override
  State<AdminSidebar> createState() => _AdminSidebarState();
}

class _AdminSidebarState extends State<AdminSidebar> {
  String? adminToken;

  @override
  void initState() {
    super.initState();
    _loadAdminToken();
  }

  Future<void> _loadAdminToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('admin_token');
    setState(() {
      adminToken = token;
    });
  }

  Widget _buildLogo() {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.asset(
          'assets/Images/logo.png',
          width: 80,
          height: 80,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            // Fallback if logo is not found
            return Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.phone_android,
                size: 40,
                color: AppColors.primary,
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildLargeLogo() {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.asset(
          'assets/Images/logo.png',
          width: 120,
          height: 120,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            // Fallback if logo is not found
            return Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                Icons.phone_android,
                size: 60,
                color: AppColors.primary,
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // If no admin token, show login required
    if (adminToken == null) {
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
            _buildLogo(),
            const SizedBox(height: 20),
            Icon(
              Icons.admin_panel_settings,
              size: 50,
              color: Colors.white,
            ),
            const SizedBox(height: 12),
            Text(
              'Admin Login Required',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                fontFamily: 'Segoe UI',
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Please login to access admin panel',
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
                    'Admin Login',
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
      decoration: const BoxDecoration(
        color: Colors.white,
      ),
      child: Column(
        children: [
          // Header section removed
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

                  // Xaliye Phones Header section with gradient background
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Xaliye Phones',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                        fontFamily: 'Segoe UI',
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Menu items - Updated to match requirements
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: [
                        _buildMenuItem(
                          icon: Icons.dashboard,
                          title: 'Dashboard',
                          subtitle: 'Overview & Statistics',
                          onTap: () {
                            widget.controller.close?.call();
                            // Navigate to dashboard
                          },
                        ),
                        _buildMenuItem(
                          icon: Icons.shopping_bag,
                          title: 'UsersOrder',
                          subtitle: 'View and manage orders',
                          onTap: () {
                            widget.controller.close?.call();
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => const AdminUserOrders(),
                              ),
                            );
                          },
                        ),
                        _buildMenuItem(
                          icon: Icons.notifications,
                          title: 'Notification',
                          subtitle: 'Send app & push notification',
                          onTap: () {
                            widget.controller.close?.call();
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) =>
                                    const AdminNotificationPage(),
                              ),
                            );
                          },
                        ),
                        _buildMenuItem(
                          icon: Icons.notifications_active,
                          title: 'My Notifications',
                          subtitle: 'View my notifications',
                          onTap: () {
                            widget.controller.close?.call();
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => NotificationPage(
                                  userId: widget.admin?.id?.toString() ?? '',
                                  userRole: 'admin',
                                ),
                              ),
                            );
                          },
                        ),
                        _buildMenuItem(
                          icon: Icons.settings,
                          title: 'Setting',
                          subtitle: 'System configuration',
                          onTap: () {
                            widget.controller.close?.call();
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => AdminSettings(
                                  admin: widget.admin,
                                  onLoginStateChanged:
                                      widget.onLoginStateChanged,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  // Logout section
                  Container(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        const Divider(),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () => _performLogout(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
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
                      ],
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
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: Colors.grey[50],
      ),
      child: Material(
        color: Colors.transparent,
        child: ListTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: AppColors.primary,
              size: 24,
            ),
          ),
          title: Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          subtitle: Text(
            subtitle,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 12,
            ),
          ),
          onTap: onTap,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
      ),
    );
  }

  void _performLogout(BuildContext context) async {
    // Clear admin token
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('admin_token');

    // Show logout success message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Successfully logged out from Admin'),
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

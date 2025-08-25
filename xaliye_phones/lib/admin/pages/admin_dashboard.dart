import 'package:flutter/material.dart';
import 'package:flutter_zoom_drawer/flutter_zoom_drawer.dart';
import '../../colors.dart';
import '../../models/admin.dart';
import '../services/admin_service.dart';
import '../widgets/admin_sidebar.dart';
import '../pages/admin_user_orders.dart';
import '../pages/admin_notification_page.dart';
import '../pages/admin_settings.dart';

import 'package:shared_preferences/shared_preferences.dart';

class AdminDashboard extends StatefulWidget {
  final VoidCallback? onLoginStateChanged;

  const AdminDashboard({
    super.key,
    this.onLoginStateChanged,
  });

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final ZoomDrawerController _drawerController = ZoomDrawerController();
  Admin? currentAdmin;
  String? adminToken;
  Map<String, dynamic>? dashboardStats;
  List<Map<String, dynamic>> recentOrders = [];
  List<Map<String, dynamic>> orderActivity = [];
  bool isLoading = true;
  bool isRefreshing = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _loadAdminData();
  }

  Future<void> _loadAdminData() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('admin_token');

    if (token != null && token.isNotEmpty) {
      setState(() {
        adminToken = token;
        errorMessage = null;
      });

      try {
        // Load admin profile from real API
        final admin = await AdminService.getAdminProfile(token);
        if (mounted) {
          setState(() {
            currentAdmin = admin;
          });
        }

        // Load dashboard stats and recent orders from real API
        await _loadDashboardData(token);
      } catch (e) {
        print('DEBUG: Error loading admin data: $e');
        setState(() {
          isLoading = false;
          errorMessage = e.toString();
        });

        // Show error message to user
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error loading data: $e'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 5),
            ),
          );
        }
      }
    } else {
      // If no token, show login required immediately
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showLoginRequiredDialog();
      });
    }
  }

  Future<void> _loadDashboardData(String token) async {
    try {
      setState(() {
        errorMessage = null;
      });

      // Load dashboard stats from real API
      final stats = await AdminService.getDashboardStats(token);

      // Load recent orders from real API
      final orders = await AdminService.getAllOrders(token);

      // Load order activity from real API
      final activity = await AdminService.getOrderActivity(token);

      if (mounted) {
        setState(() {
          dashboardStats = stats;
          recentOrders = orders.take(5).toList(); // Show last 5 orders
          orderActivity = activity;
          isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading dashboard data: $e');
      if (mounted) {
        setState(() {
          isLoading = false;
          errorMessage = e.toString();
        });

        // Show error message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading dashboard data: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  Future<void> _refreshDashboard() async {
    if (adminToken == null) return;

    setState(() {
      isRefreshing = true;
      errorMessage = null;
    });

    try {
      await _loadDashboardData(adminToken!);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Dashboard refreshed successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error refreshing dashboard: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }

    setState(() {
      isRefreshing = false;
    });
  }

  void _showLoginRequiredDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.admin_panel_settings, color: AppColors.primary),
              const SizedBox(width: 8),
              const Text('Admin Login Required'),
            ],
          ),
          content: const Text(
            'You need to login as admin to access the admin dashboard.',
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
      menuScreen: AdminSidebar(
        controller: _drawerController,
        admin: currentAdmin,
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
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.primary,
                AppColors.dark,
              ],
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
        title: Row(
          children: [
            Icon(Icons.admin_panel_settings, color: Colors.white),
            const SizedBox(width: 8),
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: 'Admin ',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                      fontFamily: 'Segoe',
                    ),
                  ),
                  TextSpan(
                    text: 'Dashboard',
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
          ],
        ),
      ),
      body: adminToken == null
          ? _buildLoginRequired()
          : isLoading
              ? const Center(child: CircularProgressIndicator())
              : errorMessage != null
                  ? _buildErrorState()
                  : _buildDashboardContent(),
    );
  }

  Widget _buildLoginRequired() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.admin_panel_settings,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'Admin Dashboard Access',
            style: TextStyle(
              fontSize: 20,
              color: Colors.grey[600],
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Admin login required to access dashboard',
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
            child: const Text('Admin Login'),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 80,
            color: Colors.red[400],
          ),
          const SizedBox(height: 16),
          Text(
            'Connection Error',
            style: TextStyle(
              fontSize: 20,
              color: Colors.red[600],
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              'Unable to connect to backend server. Please check your internet connection and try again.',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _refreshDashboard,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Error Details:',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.symmetric(horizontal: 32),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              errorMessage ?? 'Unknown error',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[700],
                fontFamily: 'monospace',
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardContent() {
    if (dashboardStats == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No Dashboard Data Available',
              style: TextStyle(
                fontSize: 20,
                color: Colors.grey[600],
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Unable to load dashboard statistics',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[500],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _refreshDashboard,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refreshDashboard,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome message
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary,
                    AppColors.primary.withOpacity(0.7)
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome back, ${currentAdmin?.name ?? 'Admin'}!',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Here\'s what\'s happening with your business today.',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Statistics cards - Real data from backend
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.2,
              children: [
                _buildStatCard(
                  'Total Orders',
                  '${dashboardStats!['total_orders'] ?? 0}',
                  Icons.shopping_bag,
                  Colors.green,
                ),
                _buildStatCard(
                  'Pending Orders',
                  '${dashboardStats!['pending_orders'] ?? 0}',
                  Icons.hourglass_empty,
                  Colors.orange,
                ),
                _buildStatCard(
                  'Rejected Orders',
                  '${dashboardStats!['rejected_orders'] ?? 0}',
                  Icons.cancel,
                  Colors.red,
                ),
                _buildStatCard(
                  'Approved Orders',
                  '${dashboardStats!['approved_orders'] ?? 0}',
                  Icons.check_circle,
                  Colors.blue,
                ),
                _buildStatCard(
                  'Canceled Orders',
                  '${dashboardStats!['cancelled_orders'] ?? 0}',
                  Icons.block,
                  Colors.grey,
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Recent Orders Section - Real data from backend
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    spreadRadius: 2,
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Recent Orders',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.dark,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const AdminUserOrders(),
                              ),
                            );
                          },
                          child: Text(
                            'View All',
                            style: TextStyle(color: AppColors.primary),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (recentOrders.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            children: [
                              Icon(
                                Icons.shopping_bag_outlined,
                                size: 60,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No Recent Orders',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Orders will appear here once they are created',
                                style: TextStyle(
                                  color: Colors.grey[500],
                                  fontSize: 14,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      ...recentOrders
                          .take(3)
                          .map((order) => _buildOrderItem(order)),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Order Activity Chart
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    spreadRadius: 2,
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Order Activity',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.dark,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 200,
                      child: _buildOrderActivityChart(),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Quick actions
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    spreadRadius: 2,
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Quick Actions',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.dark,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildQuickActionButton(
                            'Manage Orders',
                            Icons.shopping_cart,
                            () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const AdminUserOrders(),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildQuickActionButton(
                            'Notifications',
                            Icons.notifications,
                            () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const AdminNotificationPage(),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildQuickActionButton(
                            'Settings',
                            Icons.settings,
                            () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => AdminSettings(
                                    admin: currentAdmin,
                                    onLoginStateChanged:
                                        widget.onLoginStateChanged,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderItem(Map<String, dynamic> order) {
    final status = order['status'] ?? 'pending';
    final statusColor = _getStatusColor(status);
    final statusIcon = _getStatusIcon(status);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(statusIcon, color: statusColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order['model_name'] ?? 'Unknown Phone',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  order['full_name'] ?? 'Unknown Customer',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '\$${order['total_price']?.toString() ?? '0'}',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  status.toUpperCase(),
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _formatDate(order['created_at']),
                style: TextStyle(
                  color: Colors.grey[500],
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'rejected':
        return Colors.red;
      case 'cancelled':
        return Colors.grey;
      default:
        return Colors.blue;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Icons.check_circle;
      case 'pending':
        return Icons.hourglass_empty;
      case 'rejected':
        return Icons.cancel;
      case 'cancelled':
        return Icons.block;
      default:
        return Icons.info;
    }
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return 'Unknown date';
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return 'Invalid date';
    }
  }

  Widget _buildStatCard(
      String title, String value, IconData icon, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 2,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: color, size: 28),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
              ],
            ),
            const Spacer(),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.dark,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionButton(
      String title, IconData icon, VoidCallback onTap) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ElevatedButton.icon(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: AppColors.primary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        icon: Icon(icon, size: 20),
        label: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildOrderActivityChart() {
    // Days of week starting with Saturday and ending with Friday
    final List<String> daysOfWeek = [
      "Sat",
      "Sun",
      "Mon",
      "Tue",
      "Wed",
      "Thu",
      "Fri"
    ];

    print(
        'DEBUG: Building order activity chart with ${orderActivity.length} items');
    if (orderActivity.isNotEmpty) {
      print('DEBUG: First order activity item: ${orderActivity[0]}');
    }

    // Process order activity data to match expected format
    List<Map<String, dynamic>> processedActivity = [];

    if (orderActivity.isNotEmpty) {
      // Check if the data is in the expected format
      if (orderActivity[0].containsKey('date') &&
          orderActivity[0].containsKey('orders')) {
        print('DEBUG: Data has expected format with date and orders');
        // Data is already in the correct format, but we need to map the day abbreviations
        processedActivity = orderActivity.map((activity) {
          final date = activity['date'] as String? ?? '';
          final orders = activity['orders'] as int? ?? 0;

          // Map backend day abbreviations to frontend format
          String mappedDate;
          switch (date.toLowerCase()) {
            case 'sat':
              mappedDate = 'Sat';
              break;
            case 'sun':
              mappedDate = 'Sun';
              break;
            case 'mon':
              mappedDate = 'Mon';
              break;
            case 'tue':
              mappedDate = 'Tue';
              break;
            case 'wed':
              mappedDate = 'Wed';
              break;
            case 'thu':
              mappedDate = 'Thu';
              break;
            case 'fri':
              mappedDate = 'Fri';
              break;
            default:
              mappedDate = date;
          }

          return {
            'date': mappedDate,
            'orders': orders,
          };
        }).toList();
      } else {
        // Data might be in a different format, try to process it
        print(
            'DEBUG: Processing order activity data in different format: $orderActivity');

        // Try to extract date and orders from different possible field names
        processedActivity = orderActivity.map((activity) {
          String date = '';
          int orders = 0;

          // Try different possible field names for date
          if (activity.containsKey('date')) {
            date = activity['date'] as String? ?? '';
          } else if (activity.containsKey('day')) {
            date = activity['day'] as String? ?? '';
          } else if (activity.containsKey('day_name')) {
            date = activity['day_name'] as String? ?? '';
          }

          // Try different possible field names for orders
          if (activity.containsKey('orders')) {
            orders = activity['orders'] as int? ?? 0;
          } else if (activity.containsKey('count')) {
            orders = activity['count'] as int? ?? 0;
          } else if (activity.containsKey('order_count')) {
            orders = activity['order_count'] as int? ?? 0;
          }

          // Map backend day abbreviations to frontend format
          String mappedDate;
          switch (date.toLowerCase()) {
            case 'sat':
              mappedDate = 'Sat';
              break;
            case 'sun':
              mappedDate = 'Sun';
              break;
            case 'mon':
              mappedDate = 'Mon';
              break;
            case 'tue':
              mappedDate = 'Tue';
              break;
            case 'wed':
              mappedDate = 'Wed';
              break;
            case 'thu':
              mappedDate = 'Thu';
              break;
            case 'fri':
              mappedDate = 'Fri';
              break;
            default:
              mappedDate = date;
          }

          return {
            'date': mappedDate,
            'orders': orders,
          };
        }).toList();
      }
    } else {
      // No data available, create default data
      print('DEBUG: No order activity data available, creating default data');
      processedActivity = daysOfWeek
          .map((day) => {
                'date': day,
                'orders': 0,
              })
          .toList();
    }

    // Always show all days, fill missing with 0 (like React version)
    final List<Map<String, dynamic>> chartData = daysOfWeek.map((day) {
      Map<String, dynamic> found;
      try {
        found = processedActivity.firstWhere(
          (data) => data['date'] == day,
        );
      } catch (e) {
        found = {'date': day, 'orders': 0};
      }
      return {
        'date': found['date'] as String,
        'orders': found['orders'] ?? 0,
      };
    }).toList();

    print('DEBUG: Final chart data: $chartData');

    final maxOrders = chartData.isNotEmpty
        ? chartData
            .map((e) => e['orders'] as int)
            .reduce((a, b) => a > b ? a : b)
        : 1;

    return Column(
      children: [
        // Chart bars
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: chartData.map((data) {
              // Ensure heightFactor is always between 0.0 and 1.0
              final orders = data['orders'] as int;
              final heightFactor =
                  maxOrders > 0 ? (orders / maxOrders).clamp(0.0, 1.0) : 0.0;

              return Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    children: [
                      Expanded(
                        child: Container(
                          width: 20,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: orders > 0
                              ? FractionallySizedBox(
                                  alignment: Alignment.bottomCenter,
                                  heightFactor: heightFactor,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          AppColors.primary,
                                          AppColors.dark,
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                )
                              : null, // Empty bar for days with no orders
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        data['date'] as String,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        '${data['orders']}',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

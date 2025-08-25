import 'package:flutter/material.dart';
import 'super_users.dart';
import 'super_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../admin/services/admin_service.dart';
import '../../colors.dart';

class SuperDashboard extends StatefulWidget {
  final VoidCallback? onLoginStateChanged;

  const SuperDashboard({
    super.key,
    this.onLoginStateChanged,
  });

  @override
  State<SuperDashboard> createState() => _SuperDashboardState();
}

class _SuperDashboardState extends State<SuperDashboard> {
  String? superAdminToken;
  Map<String, dynamic> orderStats = {};
  List<Map<String, dynamic>> usersList = [];
  List<Map<String, dynamic>> orderActivity = [];
  bool isLoading = true;

  // Custom colors for Super Admin
  static const Color softIvory = Color(0xFFECE5D8);
  static const Color darkCocoa = Color(0xFF321B15);

  @override
  void initState() {
    super.initState();
    _loadSuperAdminData();
  }

  Future<void> _loadSuperAdminData() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('super_admin_token');

    if (token != null && token.isNotEmpty) {
      setState(() {
        superAdminToken = token;
      });

      // Load real data from API
      await _loadRealData();
    } else {
      // Show login required
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showLoginRequiredDialog();
      });
    }
  }

  Future<void> _loadRealData() async {
    try {
      // Load order statistics
      final statsResponse =
          await AdminService.getOrderSummary(superAdminToken!);
      setState(() {
        orderStats = statsResponse;
      });

      // Load users list (mock data for now)
      setState(() {
        usersList = [
          {
            'id': 1,
            'name': 'Mohamed Ali',
            'email': 'mohamed@example.com',
            'status': 'active',
            'join_date': '2024-01-15',
            'orders_count': 5,
          },
          {
            'id': 2,
            'name': 'Sacid Osman',
            'email': 'sacid@example.com',
            'status': 'active',
            'join_date': '2024-01-10',
            'orders_count': 3,
          },
          {
            'id': 3,
            'name': 'Deq Ahmed',
            'email': 'deq@example.com',
            'status': 'inactive',
            'join_date': '2024-01-05',
            'orders_count': 1,
          },
        ];
      });

      // Load order activity
      final activityResponse =
          await AdminService.getOrderActivity(superAdminToken!);
      setState(() {
        orderActivity = activityResponse;
      });

      setState(() {
        isLoading = false;
      });
    } catch (e) {
      print('Error loading super admin data: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  void _showLoginRequiredDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.security, color: darkCocoa),
              const SizedBox(width: 8),
              Text('Super Admin Login Required',
                  style: TextStyle(color: darkCocoa)),
            ],
          ),
          content: Text(
            'You need to login as super admin to access the super admin dashboard.',
            style: TextStyle(fontSize: 16, color: darkCocoa),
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
                backgroundColor: darkCocoa,
                foregroundColor: softIvory,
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
    return Scaffold(
      backgroundColor: softIvory,
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [darkCocoa, darkCocoa.withOpacity(0.8)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        foregroundColor: softIvory,
        elevation: 0,
        title: Row(
          children: [
            Icon(Icons.security, color: softIvory),
            const SizedBox(width: 8),
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: 'Super ',
                    style: TextStyle(
                      color: softIvory,
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                      fontFamily: 'Segoe',
                    ),
                  ),
                  TextSpan(
                    text: 'Admin',
                    style: TextStyle(
                      color: softIvory,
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
        actions: [
          IconButton(
            icon: Icon(Icons.notifications, color: softIvory),
            onPressed: () {
              // TODO: Show system notifications
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('System notifications coming soon!'),
                  backgroundColor: darkCocoa,
                ),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.logout, color: softIvory),
            onPressed: () {
              _showLogoutDialog();
            },
          ),
        ],
      ),
      body: superAdminToken == null
          ? _buildLoginRequired()
          : isLoading
              ? Center(child: CircularProgressIndicator(color: darkCocoa))
              : _buildDashboardContent(),
    );
  }

  Widget _buildLoginRequired() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.security,
            size: 80,
            color: darkCocoa.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'Super Admin Access Required',
            style: TextStyle(
              fontSize: 20,
              color: darkCocoa,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Super admin login required to access system management',
            style: TextStyle(
              fontSize: 16,
              color: darkCocoa.withOpacity(0.7),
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
              backgroundColor: darkCocoa,
              foregroundColor: softIvory,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: const Text('Super Admin Login'),
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardContent() {
    return SingleChildScrollView(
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
                colors: [darkCocoa, darkCocoa.withOpacity(0.8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Super Admin Dashboard',
                  style: TextStyle(
                    color: softIvory,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Monitor and manage the entire system infrastructure.',
                  style: TextStyle(
                    color: softIvory.withOpacity(0.9),
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Order Statistics - 5 cards as shown in the image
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
                '${orderStats['total_orders'] ?? 12}',
                Icons.shopping_cart,
                Colors.green,
              ),
              _buildStatCard(
                'Pending Orders',
                '${orderStats['pending_orders'] ?? 1}',
                Icons.pending,
                Colors.orange,
              ),
              _buildStatCard(
                'Rejected Orders',
                '${orderStats['rejected_orders'] ?? 5}',
                Icons.cancel,
                Colors.red,
              ),
              _buildStatCard(
                'Approved Orders',
                '${orderStats['approved_orders'] ?? 3}',
                Icons.check_circle,
                Colors.blue,
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Canceled Orders Card (separate as shown in image)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: darkCocoa.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.block, color: Colors.grey, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Canceled Orders',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                      Text(
                        '${orderStats['canceled_orders'] ?? 3}',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: darkCocoa,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Users List Section (instead of Recent Orders)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: darkCocoa.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Users List',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: darkCocoa,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SuperUsers(),
                          ),
                        );
                      },
                      child: Text(
                        'View All',
                        style: TextStyle(
                          color: Colors.orange,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (usersList.isEmpty)
                  Center(
                    child: Text(
                      'No users found',
                      style: TextStyle(
                        color: darkCocoa.withOpacity(0.5),
                        fontSize: 16,
                      ),
                    ),
                  )
                else
                  ...usersList.map((user) => _buildUserItem(user)),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Order Activity Chart
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: darkCocoa.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Order Activity',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: darkCocoa,
                  ),
                ),
                const SizedBox(height: 16),
                _buildOrderActivityChart(),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Quick Actions
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: darkCocoa.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Quick Actions',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: darkCocoa,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildQuickActionButton(
                        'Manage Users',
                        Icons.people,
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const SuperUsers(),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildQuickActionButton(
                        'System Settings',
                        Icons.settings,
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => SuperSettings(
                                onLoginStateChanged: widget.onLoginStateChanged,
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
        ],
      ),
    );
  }

  String _getFullImageUrl(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) return '';

    // If it's already a full URL (starts with http), return as is
    if (imagePath.startsWith('http://') || imagePath.startsWith('https://')) {
      return imagePath;
    }

    // If it's a relative path, add the base URL
    if (imagePath.startsWith('/')) {
      return 'http://10.0.2.2:8000$imagePath';
    }

    return imagePath;
  }

  Widget _buildUserItem(Map<String, dynamic> user) {
    final status = user['status'] ?? 'active';
    Color statusColor;
    IconData statusIcon;

    switch (status.toLowerCase()) {
      case 'active':
        statusColor = Colors.green;
        statusIcon = Icons.check_circle;
        break;
      case 'inactive':
        statusColor = Colors.grey;
        statusIcon = Icons.cancel;
        break;
      default:
        statusColor = Colors.orange;
        statusIcon = Icons.pending;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: softIvory,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: darkCocoa.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          // Profile Image
          CircleAvatar(
            radius: 20,
            backgroundColor: Colors.grey[300],
            backgroundImage: user['profile_image'] != null &&
                    user['profile_image'].toString().isNotEmpty &&
                    user['profile_image'].toString() != 'null'
                ? NetworkImage(_getFullImageUrl(user['profile_image']))
                : null,
            child: user['profile_image'] == null ||
                    user['profile_image'].toString().isEmpty ||
                    user['profile_image'].toString() == 'null'
                ? Icon(
                    Icons.person,
                    size: 20,
                    color: Colors.grey[600],
                  )
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user['full_name'] ?? user['name'] ?? 'Unknown User',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: darkCocoa,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user['email'] ?? 'No email',
                  style: TextStyle(
                    color: darkCocoa.withOpacity(0.7),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                // Show order counter only for users, not admins
                if (user['role'] == 'User' || user['role'] == 'user') ...[
                  Text(
                    'Orders: ${user['orders_count'] ?? 0}',
                    style: TextStyle(
                      color: Colors.orange,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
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
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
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
        'DEBUG: Building super dashboard order activity chart with ${orderActivity.length} items');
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

    return SizedBox(
      height: 200,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: chartData.map((data) {
          final orders = data['orders'] as int;
          final height = orders > 0
              ? orders * 10.0 + 20.0
              : 20.0; // Scale factor with minimum height
          return Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(
                width: 30,
                height: height,
                decoration: BoxDecoration(
                  gradient: orders > 0
                      ? LinearGradient(
                          colors: [AppColors.primary, AppColors.dark],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        )
                      : null,
                  color: orders == 0
                      ? Colors.transparent
                      : null, // Transparent for empty bars
                  borderRadius: BorderRadius.circular(4),
                  border: orders == 0
                      ? Border.all(
                          color: Colors.grey.withOpacity(0.3), width: 1)
                      : null, // Border for empty bars
                ),
              ),
              const SizedBox(height: 8),
              Text(
                data['date'],
                style: TextStyle(
                  fontSize: 10,
                  color: darkCocoa.withOpacity(0.7),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${data['orders']}',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: darkCocoa,
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildStatCard(
      String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: darkCocoa.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 3),
            spreadRadius: 1,
          ),
        ],
      ),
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
              color: darkCocoa,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              color: darkCocoa.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionButton(
      String title, IconData icon, VoidCallback onTap) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: darkCocoa.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 3),
            spreadRadius: 1,
          ),
        ],
      ),
      child: ElevatedButton.icon(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: darkCocoa,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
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

  void _showLogoutDialog() {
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
                _performLogout();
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

  void _performLogout() async {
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

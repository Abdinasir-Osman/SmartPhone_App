import 'package:flutter/material.dart';
import 'package:flutter_zoom_drawer/flutter_zoom_drawer.dart';
import '../../colors.dart';
import '../../models/admin.dart';
import '../../admin/services/admin_service.dart';
import '../widgets/super_sidebar.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'super_users.dart';

class SuperAdminDashboard extends StatefulWidget {
  final VoidCallback? onLoginStateChanged;

  const SuperAdminDashboard({
    super.key,
    this.onLoginStateChanged,
  });

  @override
  State<SuperAdminDashboard> createState() => _SuperAdminDashboardState();
}

class _SuperAdminDashboardState extends State<SuperAdminDashboard> {
  final ZoomDrawerController _drawerController = ZoomDrawerController();
  Admin? currentSuperAdmin;
  String? superAdminToken;
  Map<String, dynamic> orderStats = {};
  List<Map<String, dynamic>> usersList = [];
  List<Map<String, dynamic>> orderActivity = [];
  bool isLoading = true;

  // Custom colors for Super Admin
  static const Color softIvory = Color(0xFFECE5D8);
  static const Color darkCocoa = Color(0xFF321B15);
  static const Color coffeeColor = Color(0xFF4A2F25); // Added coffeeColor

  @override
  void initState() {
    super.initState();
    _loadSuperAdminData();
  }

  Future<void> _loadSuperAdminData() async {
    print('DEBUG: Starting to load super admin data');
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('superadmin_token');
    print('DEBUG: Token found: ${token != null && token.isNotEmpty}');

    if (token != null && token.isNotEmpty) {
      setState(() {
        superAdminToken = token;
      });

      try {
        print('DEBUG: Loading super admin profile...');
        // Load super admin profile (using admin service for now)
        final admin = await AdminService.getAdminProfile(token);
        print('DEBUG: Admin profile loaded: ${admin.email}');
        if (mounted) {
          setState(() {
            currentSuperAdmin = admin;
          });
        }

        print('DEBUG: Loading order statistics...');
        // Load order statistics
        final statsResponse = await AdminService.getOrderSummary(token);
        print('DEBUG: Order stats response: $statsResponse');
        if (mounted) {
          setState(() {
            // Map the backend field names to the expected frontend field names
            orderStats = {
              'total_orders': statsResponse['total'] ?? 0,
              'pending_orders': statsResponse['pending'] ?? 0,
              'approved_orders': statsResponse['approved'] ?? 0,
              'rejected_orders': statsResponse['rejected'] ?? 0,
              'canceled_orders': statsResponse['cancelled'] ?? 0,
            };
          });
        }
        print('DEBUG: Order stats mapped: $orderStats');

        print('DEBUG: Loading users list...');
        // Load users list from real API
        final usersResponse = await AdminService.getAllUsers(token);
        print('DEBUG: Users response: $usersResponse');
        setState(() {
          usersList = usersResponse.take(3).toList(); // Show first 3 users
        });
        print('DEBUG: Users list loaded: ${usersList.length} users');

        print('DEBUG: Loading order activity...');
        // Load order activity
        final activityResponse = await AdminService.getOrderActivity(token);
        print('DEBUG: Order activity response: $activityResponse');
        print('DEBUG: Order activity type: ${activityResponse.runtimeType}');
        print('DEBUG: Order activity length: ${activityResponse.length}');
        if (activityResponse.isNotEmpty) {
          print('DEBUG: First activity item: ${activityResponse[0]}');
        }
        if (mounted) {
          setState(() {
            orderActivity = activityResponse;
            isLoading = false;
          });
        }
        print('DEBUG: Data loading completed successfully');
      } catch (e) {
        print('DEBUG: Error loading super admin data: $e');
        if (mounted) {
          setState(() {
            isLoading = false;
          });
        }
        // Use mock data for development but let order activity be empty
        _loadMockData();
      }
    } else {
      print('DEBUG: No token found, showing login required');
      // If no token, show login required immediately
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showLoginRequiredDialog();
      });
    }
  }

  void _loadMockData() {
    setState(() {
      currentSuperAdmin = Admin(
        id: '1',
        name: 'Super Admin',
        email: 'superadmin@sacidapp.com',
        role: 'superadmin',
        createdAt: DateTime.now(),
        permissions: ['all_permissions'],
      );

      orderStats = {
        'total_orders': 12,
        'pending_orders': 1,
        'approved_orders': 3,
        'rejected_orders': 5,
        'canceled_orders': 3,
      };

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

      // Remove mock order activity - let it use real backend data
      // orderActivity will be empty if backend fails, which is fine

      isLoading = false;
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
    return ZoomDrawer(
      controller: _drawerController,
      menuScreen: SuperSidebar(
        currentPage: 'super_dashboard',
        onPageChanged: widget.onLoginStateChanged,
      ),
      mainScreen: _buildMainScreen(),
      borderRadius: 24.0,
      showShadow: true,
      angle: 0.0,
      slideWidth: MediaQuery.of(context).size.width * 0.85,
      menuBackgroundColor: darkCocoa, // Coffee color background
    );
  }

  Widget _buildMainScreen() {
    return Scaffold(
      backgroundColor: softIvory,
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.primary,
                Color(0xFF4A2C20)
              ], // Orange to Dark Brown
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.menu, color: Colors.white),
          onPressed: () {
            _drawerController.toggle?.call();
          },
        ),
        title: RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: 'Super ',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                  fontFamily: 'Segoe',
                ),
              ),
              TextSpan(
                text: 'Admin',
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
    print('DEBUG: Building dashboard content');
    print('DEBUG: orderStats: $orderStats');
    print('DEBUG: usersList length: ${usersList.length}');
    print('DEBUG: orderActivity length: ${orderActivity.length}');
    print('DEBUG: currentSuperAdmin: ${currentSuperAdmin?.email}');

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
                    'Welcome,',
                    style: TextStyle(
                      color: softIvory,
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    currentSuperAdmin?.email ?? 'superadmin@sacidapp.com',
                    style: TextStyle(
                      color: softIvory,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'You have full system access and control.',
                    style: TextStyle(
                      color: softIvory.withOpacity(0.9),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 24),

            // Order Statistics Cards
            GridView.count(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.2,
              children: [
                _buildStatCard(
                  'Total Orders',
                  '${orderStats['total_orders'] ?? 0}',
                  Icons.shopping_cart,
                  Colors.green,
                ),
                _buildStatCard(
                  'Pending Orders',
                  '${orderStats['pending_orders'] ?? 0}',
                  Icons.hourglass_empty,
                  Colors.orange,
                ),
                _buildStatCard(
                  'Rejected Orders',
                  '${orderStats['rejected_orders'] ?? 0}',
                  Icons.cancel,
                  Colors.red,
                ),
                _buildStatCard(
                  'Approved Orders',
                  '${orderStats['approved_orders'] ?? 0}',
                  Icons.check_circle,
                  Colors.blue,
                ),
              ],
            ),

            // Canceled Orders Card (separate row)
            SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: darkCocoa.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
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
                    child: Icon(
                      Icons.block,
                      color: Colors.grey,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Canceled Orders',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: darkCocoa,
                          ),
                        ),
                        Text(
                          '${orderStats['canceled_orders'] ?? 0}',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 24),

            // Users List Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: darkCocoa.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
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
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const SuperUsers(),
                            ),
                          );
                        },
                        child: Text(
                          'View All',
                          style: TextStyle(color: Colors.orange),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ...usersList.map((user) => _buildUserItem(user)),
                ],
              ),
            ),

            SizedBox(height: 24),

            // Order Activity Chart
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: darkCocoa.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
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
                        'Order Activity',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: darkCocoa,
                        ),
                      ),
                      Text(
                        'Last 7 Days',
                        style: TextStyle(
                          fontSize: 14,
                          color: darkCocoa.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 200, // Fixed height for chart
                    child: _buildOrderActivityChart(),
                  ),
                ],
              ),
            ),
          ],
        ),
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
        'DEBUG: Building super admin order activity chart with ${orderActivity.length} items');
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

    // Find the day with maximum orders (like web version)
    final maxIndex = chartData.indexWhere((d) => d['orders'] == maxOrders);

    return Column(
      children: [
        // Chart bars
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: chartData.asMap().entries.map((entry) {
              final index = entry.key;
              final data = entry.value;

              // Ensure heightFactor is always between 0.0 and 1.0
              final orders = data['orders'] as int;
              final heightFactor =
                  maxOrders > 0 ? (orders / maxOrders).clamp(0.0, 1.0) : 0.0;

              // Use web colors: primary (#FB8C00) for max orders, other colors for rest
              Color barColor;
              if (index == maxIndex && orders > 0) {
                barColor = Color(0xFFFB8C00); // Primary color for max orders
              } else {
                // Other colors for different days
                final otherColors = [
                  Color(0xFF2ECC40), // Green
                  Color(0xFFF44336), // Red
                  Color(0xFF3F51B5), // Blue
                  Color(0xFF00B8D9), // Cyan
                  Color(0xFF9C27B0), // Purple
                  Color(0xFFFFC107), // Yellow
                ];
                barColor = otherColors[index % otherColors.length];
              }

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

  Future<void> _refreshDashboard() async {
    setState(() {
      isLoading = true;
    });
    await _loadSuperAdminData();
  }
}

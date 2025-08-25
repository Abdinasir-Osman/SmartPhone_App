import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../colors.dart';
import '../services/api_service.dart';

class NotificationDropdown extends StatefulWidget {
  final String userId;
  final VoidCallback? onNotificationClick;
  final String userRole;

  const NotificationDropdown({
    super.key,
    required this.userId,
    this.onNotificationClick,
    required this.userRole,
  });

  @override
  State<NotificationDropdown> createState() => _NotificationDropdownState();
}

class _NotificationDropdownState extends State<NotificationDropdown> {
  List<Map<String, dynamic>> notifications = [];
  bool isOpen = false;
  bool isLoading = false;
  int unreadCount = 0;

  @override
  void initState() {
    super.initState();
    _fetchNotifications();
  }

  Future<void> _fetchNotifications() async {
    if (widget.userId.isEmpty) return;

    setState(() {
      isLoading = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');

      final response = await http.get(
        Uri.parse('${ApiService.baseUrl}/notifications/all/${widget.userId}'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        List<Map<String, dynamic>> notifs = [];

        if (data is List) {
          notifs = List<Map<String, dynamic>>.from(data);
        } else if (data['notifications'] is List) {
          notifs = List<Map<String, dynamic>>.from(data['notifications']);
        }

        setState(() {
          notifications = notifs;
          unreadCount = notifs.where((n) => n['is_read'] == false).length;
        });
      }
    } catch (e) {
      print('Error fetching notifications: $e');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _markAllRead() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');

      await http.put(
        Uri.parse(
            '${ApiService.baseUrl}/notifications/all/${widget.userId}/read'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      setState(() {
        notifications =
            notifications.map((n) => {...n, 'is_read': true}).toList();
        unreadCount = 0;
      });
    } catch (e) {
      print('Error marking all read: $e');
    }
  }

  Future<void> _markOneRead(String notifId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');

      await http.put(
        Uri.parse('${ApiService.baseUrl}/notifications/$notifId/read'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      setState(() {
        notifications = notifications
            .map((n) => n['id'] == notifId ? {...n, 'is_read': true} : n)
            .toList();
        unreadCount = notifications.where((n) => n['is_read'] == false).length;
      });
    } catch (e) {
      print('Error marking one read: $e');
    }
  }

  String _formatTimeAgo(String dateString) {
    final date = DateTime.parse(dateString);
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

  Widget _renderNotificationContent(Map<String, dynamic> notification) {
    final type = notification['type'] ?? '';
    final extraData = notification['extra_data'] ?? {};
    final order = notification['order'] ?? {};
    final sender = notification['sender'] ?? {};

    // Helper functions
    String getPhone() =>
        sender['phone'] ?? extraData['user']?['phone'] ?? 'N/A';
    String getAddress() =>
        sender['address'] ?? extraData['user']?['address'] ?? 'N/A';

    // USER notifications
    if (widget.userRole == 'user') {
      if (type == 'approve') {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.green, size: 16),
                const SizedBox(width: 4),
                const Text(
                  'Order Approved',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Order: ${order['model_name'] ?? 'N/A'} (x${order['quantity'] ?? 1})',
              style: const TextStyle(fontSize: 12),
            ),
            const Text(
              'Status: Approved',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
          ],
        );
      }

      if (type == 'reject') {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.cancel, color: Colors.red, size: 16),
                const SizedBox(width: 4),
                const Text(
                  'Order Rejected',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Reason: ${extraData['reason'] ?? 'N/A'}',
              style: const TextStyle(fontSize: 12),
            ),
            if (extraData['refund'] == true)
              const Text(
                'Refund processed',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
          ],
        );
      }

      if (type == 'update') {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.edit, color: AppColors.primary, size: 16),
                const SizedBox(width: 4),
                const Text(
                  'Profile updated',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              extraData['update_type'] ?? 'Profile information',
              style: const TextStyle(fontSize: 12),
            ),
          ],
        );
      }
    }

    // ADMIN & SUPERADMIN notifications
    if (widget.userRole == 'admin' || widget.userRole == 'superadmin') {
      if (type == 'order') {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.add_circle,
                    color: AppColors.primary, size: 16),
                const SizedBox(width: 4),
                const Text(
                  'New Order',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'User: ${sender['full_name'] ?? extraData['user']?['full_name'] ?? 'N/A'} (${sender['email'] ?? extraData['user']?['email'] ?? 'N/A'})',
              style: const TextStyle(fontSize: 12),
            ),
            Text(
              'Phone: $getPhone() | Address: $getAddress()',
              style: const TextStyle(fontSize: 12),
            ),
            Text(
              'Order: ${order['model_name'] ?? extraData['order']?['model_name'] ?? 'N/A'} (x${order['quantity'] ?? extraData['order']?['quantity'] ?? 1}) [${order['order_type'] ?? extraData['order']?['order_type'] ?? 'N/A'}]',
              style: const TextStyle(fontSize: 12),
            ),
            Row(
              children: [
                const Text('Paid: ', style: TextStyle(fontSize: 12)),
                Text(
                  (order['paid'] ?? extraData['order']?['paid'] ?? false)
                      ? 'Yes'
                      : 'No',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color:
                        (order['paid'] ?? extraData['order']?['paid'] ?? false)
                            ? Colors.green
                            : Colors.red,
                  ),
                ),
              ],
            ),
          ],
        );
      }

      if (type == 'order_cancelled') {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.cancel, color: Colors.red, size: 16),
                const SizedBox(width: 4),
                const Text(
                  'Order Cancelled',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'User: ${extraData['user'] ?? 'N/A'} (${extraData['user_email'] ?? 'N/A'})',
              style: const TextStyle(fontSize: 12),
            ),
            Text(
              'Order ID: ${extraData['order_id'] ?? 'N/A'} | Model: ${extraData['model'] ?? 'N/A'}',
              style: const TextStyle(fontSize: 12),
            ),
            Text(
              'Reason: ${extraData['reason'] ?? 'N/A'}',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
          ],
        );
      }

      if (type == 'appeal') {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.mail, color: Colors.blue, size: 16),
                SizedBox(width: 4),
                Text(
                  'New Account Appeal',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Message: ${extraData['appeal_message'] ?? notification['message'] ?? 'N/A'}',
              style: const TextStyle(fontSize: 12),
            ),
            if (extraData['contact_email'] != null)
              Text(
                'Email: ${extraData['contact_email']}',
                style: const TextStyle(fontSize: 12),
              ),
            if (extraData['inactive_reason'] != null)
              Text(
                'Inactive Reason: ${extraData['inactive_reason']}',
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.red,
                ),
              ),
          ],
        );
      }
    }

    // Fallback
    return Text(
      notification['message'] ?? 'Notification',
      style: const TextStyle(fontSize: 12),
    );
  }

  void _handleNotificationClick(Map<String, dynamic> notification) {
    if (!notification['is_read']) {
      _markOneRead(notification['id'].toString());
    }

    // Navigate based on role and type
    final type = notification['type'] ?? '';

    if (widget.userRole == 'user') {
      if (type == 'approve' || type == 'reject') {
        Navigator.pushNamed(context, '/user/orders');
      } else if (type == 'update') {
        Navigator.pushNamed(context, '/user/profile');
      } else {
        Navigator.pushNamed(context, '/user/dashboard');
      }
    } else if (widget.userRole == 'admin') {
      if (type == 'order') {
        Navigator.pushNamed(context, '/admin/orders');
      } else if (type == 'update') {
        Navigator.pushNamed(context, '/admin/profile');
      } else {
        Navigator.pushNamed(context, '/admin/dashboard');
      }
    } else if (widget.userRole == 'superadmin') {
      if (type == 'order') {
        Navigator.pushNamed(context, '/super/orders');
      } else if (type == 'update') {
        Navigator.pushNamed(context, '/super/settings');
      } else {
        Navigator.pushNamed(context, '/super/dashboard');
      }
    }

    setState(() {
      isOpen = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      onSelected: (value) {
        if (value == 'refresh') {
          _fetchNotifications();
        }
      },
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: 'refresh',
          child: Row(
            children: [
              Icon(Icons.refresh),
              SizedBox(width: 8),
              Text('Refresh'),
            ],
          ),
        ),
      ],
      child: Stack(
        children: [
          IconButton(
            onPressed: () {
              setState(() {
                isOpen = !isOpen;
              });
              if (isOpen) {
                _fetchNotifications();
              }
            },
            icon: const Icon(
              Icons.notifications,
              color: AppColors.primary,
              size: 28,
            ),
          ),
          if (unreadCount > 0)
            Positioned(
              right: 8,
              top: 8,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(10),
                ),
                constraints: const BoxConstraints(
                  minWidth: 20,
                  minHeight: 20,
                ),
                child: Text(
                  unreadCount.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// Show notification dropdown overlay
void showNotificationDropdown(
  BuildContext context,
  String userId,
  String userRole,
) {
  showDialog(
    context: context,
    barrierDismissible: true,
    builder: (BuildContext context) {
      return NotificationDropdownOverlay(
        userId: userId,
        userRole: userRole,
      );
    },
  );
}

class NotificationDropdownOverlay extends StatefulWidget {
  final String userId;
  final String userRole;

  const NotificationDropdownOverlay({
    super.key,
    required this.userId,
    required this.userRole,
  });

  @override
  State<NotificationDropdownOverlay> createState() =>
      _NotificationDropdownOverlayState();
}

class _NotificationDropdownOverlayState
    extends State<NotificationDropdownOverlay> {
  List<Map<String, dynamic>> notifications = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchNotifications();
  }

  Future<void> _fetchNotifications() async {
    setState(() {
      isLoading = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');

      final response = await http.get(
        Uri.parse('${ApiService.baseUrl}/notifications/all/${widget.userId}'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        List<Map<String, dynamic>> notifs = [];

        if (data is List) {
          notifs = List<Map<String, dynamic>>.from(data);
        } else if (data['notifications'] is List) {
          notifs = List<Map<String, dynamic>>.from(data['notifications']);
        }

        setState(() {
          notifications = notifs;
        });
      }
    } catch (e) {
      print('Error fetching notifications: $e');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _markAllRead() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');

      await http.put(
        Uri.parse(
            '${ApiService.baseUrl}/notifications/all/${widget.userId}/read'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      setState(() {
        notifications =
            notifications.map((n) => {...n, 'is_read': true}).toList();
      });
    } catch (e) {
      print('Error marking all read: $e');
    }
  }

  String _formatTimeAgo(String dateString) {
    final date = DateTime.parse(dateString);
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

  Widget _renderNotificationContent(Map<String, dynamic> notification) {
    final type = notification['type'] ?? '';
    final extraData = notification['extra_data'] ?? {};
    final order = notification['order'] ?? {};
    final sender = notification['sender'] ?? {};

    String getPhone() =>
        sender['phone'] ?? extraData['user']?['phone'] ?? 'N/A';
    String getAddress() =>
        sender['address'] ?? extraData['user']?['address'] ?? 'N/A';

    if (widget.userRole == 'user') {
      if (type == 'approve') {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.green, size: 16),
                const SizedBox(width: 4),
                const Text(
                  'Order Approved',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Order: ${order['model_name'] ?? 'N/A'} (x${order['quantity'] ?? 1})',
              style: const TextStyle(fontSize: 12),
            ),
            const Text(
              'Status: Approved',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
          ],
        );
      }

      if (type == 'reject') {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.cancel, color: Colors.red, size: 16),
                const SizedBox(width: 4),
                const Text(
                  'Order Rejected',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Reason: ${extraData['reason'] ?? 'N/A'}',
              style: const TextStyle(fontSize: 12),
            ),
            if (extraData['refund'] == true)
              const Text(
                'Refund processed',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
          ],
        );
      }
    }

    if (widget.userRole == 'admin' || widget.userRole == 'superadmin') {
      if (type == 'order') {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.add_circle,
                    color: AppColors.primary, size: 16),
                const SizedBox(width: 4),
                const Text(
                  'New Order',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'User: ${sender['full_name'] ?? extraData['user']?['full_name'] ?? 'N/A'} (${sender['email'] ?? extraData['user']?['email'] ?? 'N/A'})',
              style: const TextStyle(fontSize: 12),
            ),
            Text(
              'Phone: $getPhone() | Address: $getAddress()',
              style: const TextStyle(fontSize: 12),
            ),
            Text(
              'Order: ${order['model_name'] ?? extraData['order']?['model_name'] ?? 'N/A'} (x${order['quantity'] ?? extraData['order']?['quantity'] ?? 1})',
              style: const TextStyle(fontSize: 12),
            ),
          ],
        );
      }
    }

    return Text(
      notification['message'] ?? 'Notification',
      style: const TextStyle(fontSize: 12),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Notifications',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Row(
                    children: [
                      TextButton(
                        onPressed: _markAllRead,
                        child: const Text(
                          'Mark all read',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(
                          Icons.close,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Content
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : notifications.isEmpty
                      ? const Center(
                          child: Text(
                            'No notifications',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 16,
                            ),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(8),
                          itemCount: notifications.length,
                          itemBuilder: (context, index) {
                            final notification = notifications[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor:
                                      notification['is_read'] == false
                                          ? AppColors.primary
                                          : Colors.grey,
                                  child: Icon(
                                    Icons.notifications,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                                title: Text(
                                  notification['type']
                                          ?.toString()
                                          .toUpperCase() ??
                                      'NOTIFICATION',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _renderNotificationContent(notification),
                                    const SizedBox(height: 4),
                                    Text(
                                      _formatTimeAgo(
                                          notification['created_at'] ?? ''),
                                      style: const TextStyle(
                                        fontSize: 10,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                                onTap: () {
                                  // Handle navigation based on notification type
                                  Navigator.of(context).pop();
                                  // Add navigation logic here
                                },
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

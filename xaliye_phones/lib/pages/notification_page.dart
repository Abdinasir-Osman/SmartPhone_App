import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../colors.dart';
import '../services/api_service.dart';

class NotificationPage extends StatefulWidget {
  final String userId;
  final String userRole;

  const NotificationPage({
    super.key,
    required this.userId,
    required this.userRole,
  });

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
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

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('All notifications marked as read'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      print('Error marking all read: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to mark notifications as read'),
          backgroundColor: Colors.red,
        ),
      );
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

    return Text(
      notification['message'] ?? 'Notification',
      style: const TextStyle(fontSize: 12),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.light,
      appBar: AppBar(
        title: const Text(
          'Notifications',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: AppColors.dark,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _fetchNotifications,
            icon: const Icon(Icons.refresh),
          ),
          if (notifications.isNotEmpty)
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
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : notifications.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.notifications_none,
                        size: 80,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 16),
                      Text(
                        'No notifications',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'You\'re all caught up!',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _fetchNotifications,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: notifications.length,
                    itemBuilder: (context, index) {
                      final notification = notifications[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        elevation: 2,
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: notification['is_read'] == false
                                ? AppColors.primary
                                : Colors.grey,
                            child: Icon(
                              Icons.notifications,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          title: Text(
                            notification['type']?.toString().toUpperCase() ??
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
                            // Add navigation logic here
                          },
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}

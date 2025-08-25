import 'package:flutter/material.dart';
import '../../colors.dart';
import '../../models/order.dart';
import '../services/admin_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AdminUserOrders extends StatefulWidget {
  const AdminUserOrders({super.key});

  @override
  State<AdminUserOrders> createState() => _AdminUserOrdersState();
}

class _AdminUserOrdersState extends State<AdminUserOrders> {
  List<Order> orders = [];
  bool isLoading = true;
  String selectedFilter = 'all';

  final List<String> statusFilters = [
    'all',
    'pending',
    'approved',
    'rejected',
    'cancelled'
  ];

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('admin_token');

      if (token != null) {
        final orderData = await AdminService.getAllOrders(token);
        setState(() {
          orders = orderData.map((data) => Order.fromJson(data)).toList();
          isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading orders: $e');
      setState(() {
        isLoading = false;
      });
      // Show mock data for development
      _loadMockData();
    }
  }

  void _loadMockData() {
    setState(() {
      orders = [
        Order(
          id: '1',
          userId: 1,
          fullName: 'Ahmed Hassan',
          email: 'ahmed@example.com',
          phoneNo: '+252614301289',
          address: 'Mogadishu, Somalia',
          phoneBrand: 'Apple',
          phoneModel: 'iPhone 14 Pro',
          quantity: 1,
          price: 1200.0,
          status: OrderStatus.pending,
          orderDate: DateTime.now().subtract(const Duration(days: 1)),
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
          orderItems: [],
        ),
        Order(
          id: '2',
          userId: 2,
          fullName: 'Fatima Ali',
          email: 'fatima@example.com',
          phoneNo: '+252614301290',
          address: 'Hargeisa, Somalia',
          phoneBrand: 'Samsung',
          phoneModel: 'Galaxy S23',
          quantity: 2,
          price: 1600.0,
          status: OrderStatus.processing,
          orderDate: DateTime.now().subtract(const Duration(days: 2)),
          createdAt: DateTime.now().subtract(const Duration(days: 2)),
          orderItems: [],
        ),
        Order(
          id: '3',
          userId: 3,
          fullName: 'Omar Mohamed',
          email: 'omar@example.com',
          phoneNo: '+252614301291',
          address: 'Bosaso, Somalia',
          phoneBrand: 'Xiaomi',
          phoneModel: 'Mi 13',
          quantity: 1,
          price: 600.0,
          status: OrderStatus.rejected,
          orderDate: DateTime.now().subtract(const Duration(days: 3)),
          createdAt: DateTime.now().subtract(const Duration(days: 3)),
          orderItems: [],
        ),
      ];
      isLoading = false;
    });
  }

  List<Order> get filteredOrders {
    if (selectedFilter == 'all') return orders;
    return orders.where((order) {
      if (selectedFilter == 'approved') {
        return order.status == OrderStatus.processing;
      }
      return order.status.toString().split('.').last == selectedFilter;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.light,
      appBar: AppBar(
        backgroundColor: AppColors.dark,
        foregroundColor: Colors.white,
        title: const Text('Order Management'),
        elevation: 0,
      ),
      body: Column(
        children: [
          // Filter chips
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: statusFilters.map((filter) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(filter.toUpperCase()),
                      selected: selectedFilter == filter,
                      onSelected: (selected) {
                        setState(() {
                          selectedFilter = filter;
                        });
                      },
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(
                        color: selectedFilter == filter
                            ? Colors.white
                            : AppColors.dark,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          // Orders list
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredOrders.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: filteredOrders.length,
                        itemBuilder: (context, index) {
                          return _buildOrderCard(filteredOrders[index]);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_bag_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No orders found',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'No orders match the selected filter',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(Order order) {
    Color statusColor = _getStatusColor(order.status);
    IconData statusIcon = _getStatusIcon(order.status);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Order #${order.id}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusIcon, size: 16, color: statusColor),
                      const SizedBox(width: 4),
                      Text(
                        order.status.toString().split('.').last.toUpperCase(),
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Customer info
            Row(
              children: [
                Icon(Icons.person, size: 18, color: Colors.grey[600]),
                const SizedBox(width: 8),
                Text(
                  order.fullName,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Product info
            Row(
              children: [
                Icon(Icons.phone_android, size: 18, color: Colors.grey[600]),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${order.phoneModel} x${order.quantity}',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                ),
                Text(
                  '\$${order.price.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Order date
            Row(
              children: [
                Icon(Icons.calendar_today, size: 18, color: Colors.grey[600]),
                const SizedBox(width: 8),
                Text(
                  '${order.orderDate.day}/${order.orderDate.month}/${order.orderDate.year}',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Action buttons
            Row(
              children: [
                // Approve button
                Expanded(
                  child: Tooltip(
                    message: order.status == OrderStatus.pending
                        ? 'Approve this order'
                        : 'Order is already ${order.status.toString().split('.').last}',
                    child: ElevatedButton.icon(
                      onPressed: order.status == OrderStatus.pending
                          ? () => _showApproveDialog(order)
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: order.status == OrderStatus.pending
                            ? Colors.green
                            : Colors.grey,
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.check, size: 18),
                      label: const Text('Approve'),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Reject button
                Expanded(
                  child: Tooltip(
                    message: order.status == OrderStatus.pending
                        ? 'Reject this order'
                        : 'Order is already ${order.status.toString().split('.').last}',
                    child: ElevatedButton.icon(
                      onPressed: order.status == OrderStatus.pending
                          ? () => _showRejectDialog(order)
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: order.status == OrderStatus.pending
                            ? Colors.red
                            : Colors.grey,
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.close, size: 18),
                      label: const Text('Reject'),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // View Details button for all orders
            Center(
              child: TextButton(
                onPressed: () => _showOrderDetails(order),
                child: const Text('View Details'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return Colors.orange;
      case OrderStatus.processing:
        return Colors.green;
      case OrderStatus.rejected:
        return Colors.red;
      case OrderStatus.cancelled:
        return Colors.grey;
      default:
        return Colors.blue;
    }
  }

  IconData _getStatusIcon(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return Icons.hourglass_empty;
      case OrderStatus.processing:
        return Icons.check_circle;
      case OrderStatus.rejected:
        return Icons.cancel;
      case OrderStatus.cancelled:
        return Icons.block;
      default:
        return Icons.info;
    }
  }

  Future<void> _updateOrderStatus(String orderId, String newStatus,
      [String? reason]) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('admin_token');

      if (token != null) {
        final success = await AdminService.updateOrderStatus(
            token, orderId, newStatus, reason);
        if (success) {
          setState(() {
            final orderIndex =
                orders.indexWhere((order) => order.id == orderId);
            if (orderIndex != -1) {
              OrderStatus newOrderStatus = OrderStatus.pending;
              switch (newStatus.toLowerCase()) {
                case 'approved':
                case 'processing':
                  newOrderStatus = OrderStatus.processing;
                  break;
                case 'rejected':
                  newOrderStatus = OrderStatus.rejected;
                  break;
                case 'cancelled':
                  newOrderStatus = OrderStatus.cancelled;
                  break;
                default:
                  newOrderStatus = OrderStatus.pending;
              }
              orders[orderIndex] =
                  orders[orderIndex].copyWith(status: newOrderStatus);
            }
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  'Order ${newStatus == 'approved' ? 'approved' : 'rejected'} successfully${newStatus == 'rejected' && reason != null && reason.isNotEmpty ? ' with reason: $reason' : ''}'),
              backgroundColor:
                  newStatus == 'approved' ? Colors.green : Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to update order status'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showApproveDialog(Order order) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 24),
            SizedBox(width: 8),
            Text('Approve Order'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Are you sure you want to approve Order #${order.id}?',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            Text(
              'Customer: ${order.fullName}',
              style: TextStyle(fontSize: 14),
            ),
            Text(
              'Product: ${order.phoneModel}',
              style: TextStyle(fontSize: 14),
            ),
            Text(
              'Total: \$${order.price.toStringAsFixed(2)}',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _updateOrderStatus(order.id, 'approved');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: Text('Approve Order'),
          ),
        ],
      ),
    );
  }

  void _showRejectDialog(Order order) {
    String selectedReason = '';
    String customReason = '';
    bool showCustomField = false;

    final List<String> rejectionReasons = [
      'Out of stock',
      'Invalid information',
      'Payment issue',
      'Order not allowed',
      'Other'
    ];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Row(
            children: [
              Icon(Icons.cancel, color: Colors.red, size: 24),
              SizedBox(width: 8),
              Text('Reject Order'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Are you sure you want to reject Order #${order.id}?',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 16),
              Text(
                'Customer: ${order.fullName}',
                style: TextStyle(fontSize: 14),
              ),
              Text(
                'Product: ${order.phoneModel}',
                style: TextStyle(fontSize: 14),
              ),
              Text(
                'Total: \$${order.price.toStringAsFixed(2)}',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 16),
              Text(
                'Please select a reason for rejecting this order:',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 12),
              // Radio buttons for rejection reasons
              ...rejectionReasons
                  .map((reason) => RadioListTile<String>(
                        title: Text(reason),
                        value: reason,
                        groupValue: selectedReason,
                        onChanged: (value) {
                          setState(() {
                            selectedReason = value!;
                            showCustomField = value == 'Other';
                            if (!showCustomField) {
                              customReason = '';
                            }
                          });
                        },
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                      ))
                  ,
              // Custom reason field (only shown when "Other" is selected)
              if (showCustomField) ...[
                SizedBox(height: 12),
                TextField(
                  decoration: InputDecoration(
                    labelText: 'Enter your reason',
                    hintText: 'Enter your custom reason...',
                    border: OutlineInputBorder(),
                    errorText: showCustomField && customReason.isEmpty
                        ? 'Custom reason is required'
                        : null,
                  ),
                  maxLines: 3,
                  onChanged: (value) => customReason = value,
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: (selectedReason.isEmpty ||
                      (showCustomField && customReason.isEmpty))
                  ? null
                  : () {
                      Navigator.of(context).pop();
                      final finalReason =
                          showCustomField ? customReason : selectedReason;
                      _updateOrderStatus(order.id, 'rejected', finalReason);
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: Text('Reject Order'),
            ),
          ],
        ),
      ),
    );
  }

  void _showOrderDetails(Order order) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Order #${order.id}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Customer: ${order.fullName}'),
            Text('Product: ${order.phoneModel}'),
            Text('Quantity: ${order.quantity}'),
            Text('Price: \$${order.price.toStringAsFixed(2)}'),
            Text('Total: \$${order.price.toStringAsFixed(2)}'),
            Text('Status: ${order.status}'),
            Text(
                'Date: ${order.orderDate.day}/${order.orderDate.month}/${order.orderDate.year}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

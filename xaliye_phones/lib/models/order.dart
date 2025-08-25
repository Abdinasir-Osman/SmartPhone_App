import 'phone.dart';

enum OrderStatus {
  pending,
  processing,
  shipped,
  delivered,
  cancelled,
  rejected,
}

class OrderItem {
  final int phoneId;
  final String modelName;
  final int quantity;
  final double price;
  final Phone? phone;

  OrderItem({
    required this.phoneId,
    required this.modelName,
    required this.quantity,
    required this.price,
    this.phone,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      phoneId: json['phone_id'] ?? 0,
      modelName: json['model_name'] ?? '',
      quantity: json['quantity'] ?? 1,
      price: (json['price'] ?? 0.0).toDouble(),
      phone: json['phone'] != null ? Phone.fromJson(json['phone']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'phone_id': phoneId,
      'model_name': modelName,
      'quantity': quantity,
      'price': price,
    };
  }
}

class Order {
  final String id;
  final String phoneBrand;
  final String phoneModel;
  final double price;
  final OrderStatus status;
  final DateTime orderDate;
  final int? userId;
  final String? modelName;
  final int? quantity;
  final String fullName;
  final String email;
  final String phoneNo;
  final String address;
  final String? reason;
  final String? adminName;
  final DateTime createdAt;
  final List<OrderItem> orderItems;

  Order({
    required this.id,
    required this.phoneBrand,
    required this.phoneModel,
    required this.price,
    required this.status,
    required this.orderDate,
    this.userId,
    this.modelName,
    this.quantity,
    required this.fullName,
    required this.email,
    required this.phoneNo,
    required this.address,
    this.reason,
    this.adminName,
    required this.createdAt,
    required this.orderItems,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    final items = (json['order_items'] as List?)
            ?.map((e) => OrderItem.fromJson(e))
            .toList() ??
        [];

    return Order(
      id: json['id']?.toString() ?? '',
      phoneBrand: json['phone_brand'] ?? '',
      phoneModel: json['phone_model'] ?? json['model_name'] ?? '',
      price: (json['total_price'] ?? json['price'] ?? 0.0).toDouble(),
      status: _parseStatus(json['status'] ?? 'pending'),
      orderDate: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      userId: json['user_id'],
      modelName: json['model_name'],
      quantity: json['quantity'],
      fullName: json['full_name'] ?? '',
      email: json['email'] ?? '',
      phoneNo: json['phone_No'] ?? '',
      address: json['address'] ?? '',
      reason: json['reason'],
      adminName: json['admin_name'],
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      orderItems: items,
    );
  }

  static OrderStatus _parseStatus(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return OrderStatus.pending;
      case 'processing':
      case 'approved':
        return OrderStatus.processing;
      case 'shipped':
        return OrderStatus.shipped;
      case 'delivered':
        return OrderStatus.delivered;
      case 'cancelled':
      case 'canceled':
        return OrderStatus.cancelled;
      case 'rejected':
        return OrderStatus.rejected;
      default:
        return OrderStatus.pending;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'phone_brand': phoneBrand,
      'phone_model': phoneModel,
      'price': price,
      'status': status.toString().split('.').last,
      'order_date': orderDate.toIso8601String(),
      'user_id': userId,
      'model_name': modelName,
      'quantity': quantity,
      'full_name': fullName,
      'email': email,
      'phone_No': phoneNo,
      'address': address,
      'reason': reason,
      'admin_name': adminName,
      'created_at': createdAt.toIso8601String(),
      'order_items': orderItems.map((item) => item.toJson()).toList(),
    };
  }

  Order copyWith({
    String? id,
    String? phoneBrand,
    String? phoneModel,
    double? price,
    OrderStatus? status,
    DateTime? orderDate,
    int? userId,
    String? modelName,
    int? quantity,
    String? fullName,
    String? email,
    String? phoneNo,
    String? address,
    String? reason,
    String? adminName,
    DateTime? createdAt,
    List<OrderItem>? orderItems,
  }) {
    return Order(
      id: id ?? this.id,
      phoneBrand: phoneBrand ?? this.phoneBrand,
      phoneModel: phoneModel ?? this.phoneModel,
      price: price ?? this.price,
      status: status ?? this.status,
      orderDate: orderDate ?? this.orderDate,
      userId: userId ?? this.userId,
      modelName: modelName ?? this.modelName,
      quantity: quantity ?? this.quantity,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phoneNo: phoneNo ?? this.phoneNo,
      address: address ?? this.address,
      reason: reason ?? this.reason,
      adminName: adminName ?? this.adminName,
      createdAt: createdAt ?? this.createdAt,
      orderItems: orderItems ?? this.orderItems,
    );
  }
}

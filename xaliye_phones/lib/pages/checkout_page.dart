import 'package:flutter/material.dart';
import '../models/order.dart';

class CheckoutPage extends StatelessWidget {
  final Order order;

  const CheckoutPage({super.key, required this.order});

  double _calculateTotal() {
    return order.orderItems.fold(
        0.0,
        (sum, item) =>
            sum + (item.quantity * (item.phone?.price ?? item.price)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Order Confirmation')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Thank you for your order!',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
            const SizedBox(height: 16),
            Text('Order ID: ${order.id}'),
            Text('Total Items: ${order.orderItems.length}'),
            Text('Total: \$${_calculateTotal().toStringAsFixed(2)}'),
            Text('Address: ${order.address}'),
            Text('Phone Number: ${order.phoneNo}'),
            Text('Status: ${order.status}'),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () =>
                  Navigator.of(context).popUntil((route) => route.isFirst),
              child: const Text('Back to Home'),
            ),
          ],
        ),
      ),
    );
  }
}

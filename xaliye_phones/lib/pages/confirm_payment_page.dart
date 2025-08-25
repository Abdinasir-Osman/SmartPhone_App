import 'package:flutter/material.dart';
import '../models/phone.dart';
import '../colors.dart';
import '../services/ApiServicePayment.dart';
import '../widgets/loading_widget.dart';

class ConfirmPaymentPage extends StatefulWidget {
  final Phone? phone; // Null for bulk orders
  final int quantity;
  final String fullName;
  final String email;
  final String phoneNumber;
  final String address;
  final String? summaryModelName; // For bulk order summary
  final List<Map<String, dynamic>>? orderItems; // For bulk orders
  final VoidCallback? onSuccess;

  const ConfirmPaymentPage({
    super.key,
    this.phone,
    required this.quantity,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.address,
    this.summaryModelName,
    this.orderItems,
    this.onSuccess,
  });

  @override
  State<ConfirmPaymentPage> createState() => _ConfirmPaymentPageState();
}

class _ConfirmPaymentPageState extends State<ConfirmPaymentPage> {
  bool _isProcessing = false;
  String? _error;
  String? _success;

  Future<void> _processPayment() async {
    if (_isProcessing) return;

    setState(() {
      _isProcessing = true;
      _error = null;
      _success = null;
    });

    // Show loading dialog
    showAppLoadingDialog(context);

    // Calculate amount (single phone or sum of orderItems)
    double amount;
    if (widget.phone != null) {
      amount = (widget.phone?.price ?? 0.0) * widget.quantity;
    } else {
      // For bulk orders, calculate total from orderItems
      amount = 0.0;
      if (widget.orderItems != null) {
        for (var item in widget.orderItems!) {
          double itemPrice = (item['price'] ?? 50.0).toDouble();
          int quantity = item['quantity'] ?? 1;
          amount += itemPrice * quantity;
        }
      }
    }

    print('DEBUG: Processing payment for amount: $amount');

    // Use a unique ID (phone or bulk) as orderId
    final orderId =
        widget.phone?.id ?? DateTime.now().millisecondsSinceEpoch.toString();

    try {
      final paymentResult = await ApiServicePayment.processPayment(
        orderId: orderId,
        paymentMethod: 'mobile_money',
        amount: amount,
        phoneNumber: widget.phoneNumber,
      );

      print('DEBUG: Payment result: $paymentResult');

      Navigator.of(context).pop(); // Close loading dialog

      if (mounted) {
        setState(() {
          _isProcessing = false;
          if (paymentResult['success'] == true) {
            _success = "Payment successful! Your order has been placed.";
            widget.onSuccess?.call();
          } else {
            _error =
                paymentResult['message'] ?? "Payment failed. Please try again.";
          }
        });
      }
    } catch (e) {
      Navigator.of(context).pop(); // Close loading dialog
      if (mounted) {
        setState(() {
          _isProcessing = false;
          _error = "Payment failed. Please try again.";
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isBulk = widget.phone == null;
    final totalPrice = isBulk
        ? (() {
            double total = 0.0;
            if (widget.orderItems != null) {
              for (var item in widget.orderItems!) {
                double itemPrice = (item['price'] ?? 50.0).toDouble();
                int quantity = item['quantity'] ?? 1;
                total += itemPrice * quantity;
              }
            }
            return total;
          })()
        : (widget.phone?.price ?? 0.0) * widget.quantity;

    print('DEBUG: ConfirmPaymentPage - totalPrice: $totalPrice');
    print('DEBUG: ConfirmPaymentPage - isBulk: $isBulk');
    print(
        'DEBUG: ConfirmPaymentPage - phone: ${widget.phone?.brand} ${widget.phone?.model}');
    print('DEBUG: ConfirmPaymentPage - quantity: ${widget.quantity}');

    return Scaffold(
      backgroundColor: AppColors.light,
      appBar: AppBar(
        title: RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: 'Confirm ',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextSpan(
                text: 'Payment',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        backgroundColor: AppColors.dark,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Show model name and amount at the top
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      isBulk
                          ? (widget.summaryModelName ?? "Cart Order")
                          : '${widget.phone?.brand ?? ''} ${widget.phone?.model ?? ''}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.primary),
                      ),
                      child: Text(
                        'Total Amount: \$${totalPrice.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Customer Details Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Customer Details',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildDetailRow('Name', widget.fullName),
                    _buildDetailRow('Email', widget.email),
                    _buildDetailRow('Phone', widget.phoneNumber),
                    _buildDetailRow('Address', widget.address),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Pay Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isProcessing ? null : _processPayment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.dark,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Pay Now →',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),

            // Error/Success Messages
            if (_error != null)
              Container(
                margin: const EdgeInsets.only(top: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _error!,
                  style: const TextStyle(color: Colors.red),
                ),
              ),

            if (_success != null)
              Container(
                margin: const EdgeInsets.only(top: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _success!,
                  style: const TextStyle(color: Colors.green),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}

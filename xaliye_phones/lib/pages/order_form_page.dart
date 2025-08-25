import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/ApiServiceOrder.dart';
import '../models/phone.dart';
import '../context/cart_context.dart';
import '../colors.dart';
import 'confirm_payment_page.dart';

class OrderFormPage extends StatefulWidget {
  final Phone? phone; // Can be null for cart checkout
  final VoidCallback? onLoginStateChanged;
  final bool isCartCheckout;

  const OrderFormPage({
    super.key,
    this.phone,
    this.onLoginStateChanged,
    this.isCartCheckout = false,
  });

  @override
  State<OrderFormPage> createState() => _OrderFormPageState();
}

class _OrderFormPageState extends State<OrderFormPage> {
  final _formKey = GlobalKey<FormState>();
  int _quantity = 1;
  String _fullName = '';
  String _email = '';
  String _phoneNumber = '';
  String _address = '';

  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');
    if (token == null || token.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showLoginRequiredDialog();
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
              Icon(Icons.lock, color: AppColors.primary),
              const SizedBox(width: 8),
              const Text('Login Required'),
            ],
          ),
          content: const Text(
            'You need to login to place an order. Please login first.',
            style: TextStyle(fontSize: 16),
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.pushReplacementNamed(context, '/login');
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

  Future<void> _submit() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;
    form.save();

    // Token check REMOVED from here

    if (widget.isCartCheckout) {
      final cart = context.read<CartContext>();

      // Format items: include phone_id, model_name, price, and quantity
      final items = cart.items.map((item) {
        final parsedId = int.tryParse(item.phone.id);
        final map = {
          'phone_id': parsedId ?? 0,
          'model_name': item.phone.model,
          'price': item.phone.price,
          'quantity': item.quantity,
        };
        return map;
      }).toList();

      print('DEBUG: Sending Bulk Order Payload: {'
          'full_name: $_fullName, email: $_email, phone: $_phoneNumber, '
          'address: $_address, items: $items}');

      final response = await ApiServiceOrder.placeBulkOrder(
        fullName: _fullName,
        email: _email,
        phoneNo: _phoneNumber,
        address: _address,
        items: items,
      );

      print('DEBUG: Order form received response: $response');

      if (response == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to place cart order - Network error'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      if (response['error'] != null) {
        // Handle token error
        if (response['error'].toString().contains('token') ||
            response['error'].toString().contains('login')) {
          Navigator.pushReplacementNamed(context, '/login');
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response['error']),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      if (response['id'] != null) {
        final orderItems = (response['order_items'] ?? []) as List;
        final summary = response['model_name'] ?? "${orderItems.length} Phones";

        cart.clearCart();

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => ConfirmPaymentPage(
              phone: null,
              quantity: orderItems.fold<int>(
                  0, (sum, i) => sum + (i['quantity'] ?? 0) as int),
              fullName: _fullName,
              email: _email,
              phoneNumber: _phoneNumber,
              address: _address,
              summaryModelName: summary,
              orderItems: orderItems.cast<Map<String, dynamic>>(),
              onSuccess: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Cart order placed successfully!'),
                    backgroundColor: Colors.green,
                  ),
                );
              },
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to place cart order - Invalid response'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } else {
      // Single order
      final phoneId = int.tryParse(widget.phone?.id ?? '');
      final success = await ApiServiceOrder.placeOrder(
        phoneId: phoneId, // can be null
        modelName: widget.phone?.model ?? '',
        quantity: _quantity,
        fullName: _fullName,
        email: _email,
        phoneNo: _phoneNumber,
        address: _address,
      );

      if (success) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => ConfirmPaymentPage(
              phone: widget.phone,
              quantity: _quantity,
              fullName: _fullName,
              email: _email,
              phoneNumber: _phoneNumber,
              address: _address,
              onSuccess: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Order placed successfully!'),
                    backgroundColor: Colors.green,
                  ),
                );
              },
            ),
          ),
        );
      } else {
        // Check if it's a token error
        Navigator.pushReplacementNamed(context, '/login');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: widget.isCartCheckout ? 'Cart ' : 'Order ',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
              ),
              TextSpan(
                text: widget.isCartCheckout ? 'Checkout' : 'Details',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
              ),
            ],
          ),
        ),
        backgroundColor: AppColors.dark,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              if (widget.isCartCheckout)
                Consumer<CartContext>(
                  builder: (context, cart, child) => Card(
                    color: AppColors.primary,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Cart Summary',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                  color: Colors.white)),
                          const SizedBox(height: 8),
                          Text('${cart.totalUniqueItems} items',
                              style: const TextStyle(color: Colors.white)),
                          const SizedBox(height: 8),
                          Text('Total: \$${cart.total.toStringAsFixed(2)}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white)),
                        ],
                      ),
                    ),
                  ),
                )
              else
                Card(
                  color: AppColors.primary,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            '${widget.phone?.brand ?? ''} ${widget.phone?.model ?? ''}',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                color: Colors.white)),
                        const SizedBox(height: 8),
                        Text(
                          '\$${widget.phone?.price.toStringAsFixed(2) ?? '0.00'}',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 24),
              _buildField('Full Name', (v) => _fullName = v ?? '',
                  icon: Icons.person),
              const SizedBox(height: 16),
              _buildField('Email', (v) => _email = v ?? '',
                  validator: (v) => v == null || !v.contains('@')
                      ? 'Enter valid email'
                      : null,
                  icon: Icons.email),
              const SizedBox(height: 16),
              _buildField('Phone Number', (v) => _phoneNumber = v ?? '',
                  validator: (v) {
                if (v == null || v.isEmpty) return 'Phone number is required';
                if (!v.startsWith('252')) {
                  return 'Phone number must start with 252';
                }
                if (v.length < 12) {
                  return 'Phone number must be at least 12 digits';
                }
                return null;
              }, icon: Icons.phone),
              const SizedBox(height: 16),
              _buildField('Address', (v) => _address = v ?? '',
                  maxLines: 3, icon: Icons.location_on),
              const SizedBox(height: 16),
              if (!widget.isCartCheckout)
                Row(
                  children: [
                    const Text('Quantity:'),
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline),
                      onPressed: _quantity > 1
                          ? () => setState(() => _quantity--)
                          : null,
                    ),
                    Text('$_quantity'),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline),
                      onPressed: () => setState(() => _quantity++),
                    ),
                  ],
                ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () async {
                  final prefs = await SharedPreferences.getInstance();
                  final token = prefs.getString('access_token');
                  if (token == null || token.isEmpty) {
                    _showLoginRequiredDialog();
                    return;
                  }
                  await _submit();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.dark,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text('Proceed to Payment'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(String label, Function(String?) onSaved,
      {String? Function(String?)? validator,
      int maxLines = 1,
      IconData? icon}) {
    return TextFormField(
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        prefixIcon: icon != null ? Icon(icon) : null,
      ),
      validator: validator ?? (v) => v == null || v.isEmpty ? 'Required' : null,
      onSaved: onSaved,
      maxLines: maxLines,
    );
  }
}

import 'package:flutter/foundation.dart';
import '../models/phone.dart';

class CartItem {
  final Phone phone;
  int quantity;

  CartItem({required this.phone, this.quantity = 1});

  double get totalPrice => phone.price * quantity;
}

class CartContext extends ChangeNotifier {
  final List<CartItem> _items = [];
  double _discountPercentage = 0.0;

  List<CartItem> get items => List.unmodifiable(_items);
  double get discountPercentage => _discountPercentage;

  int get totalItems => _items.fold(0, (sum, item) => sum + item.quantity);
  int get totalUniqueItems => _items.length;

  double get subtotal => _items.fold(0.0, (sum, item) => sum + item.totalPrice);
  double get discountAmount => subtotal * (_discountPercentage / 100);
  double get total => subtotal - discountAmount;

  void addToCart(Phone phone) {
    final existingIndex =
        _items.indexWhere((item) => item.phone.id == phone.id);
    if (existingIndex >= 0) {
      _items[existingIndex].quantity++;
    } else {
      _items.add(CartItem(phone: phone));
    }
    notifyListeners();
  }

  void removeFromCart(String phoneId) {
    _items.removeWhere((item) => item.phone.id == phoneId);
    notifyListeners();
  }

  void updateQuantity(String phoneId, int quantity) {
    final index = _items.indexWhere((item) => item.phone.id == phoneId);
    if (index >= 0) {
      if (quantity <= 0) {
        _items.removeAt(index);
      } else {
        _items[index].quantity = quantity;
      }
      notifyListeners();
    }
  }

  void clearCart() {
    _items.clear();
    _discountPercentage = 0.0;
    notifyListeners();
  }
}

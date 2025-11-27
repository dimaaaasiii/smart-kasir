import 'package:flutter/material.dart';
import '../models/cart_item.dart';
import '../models/product.dart';

class CartProvider with ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);
  int get itemCount => _items.length;
  double get totalAmount =>
      _items.fold(0, (sum, item) => sum + item.totalPrice);

  void addItem(Product product, {int quantity = 1}) {
    final existingIndex = _items.indexWhere(
      (item) => item.product.id == product.id,
    );

    if (existingIndex >= 0) {
      // Product already in cart, increase quantity
      final existingItem = _items[existingIndex];
      final newQuantity = existingItem.quantity + quantity;

      // Check stock limit
      if (newQuantity <= product.stock) {
        _items[existingIndex] = existingItem.copyWith(quantity: newQuantity);
      }
    } else {
      // Add new item to cart
      if (quantity <= product.stock) {
        _items.add(CartItem(product: product, quantity: quantity));
      }
    }

    notifyListeners();
  }

  void removeItem(int productId) {
    _items.removeWhere((item) => item.product.id == productId);
    notifyListeners();
  }

  void updateQuantity(int productId, int quantity) {
    final index = _items.indexWhere((item) => item.product.id == productId);

    if (index >= 0) {
      if (quantity <= 0) {
        _items.removeAt(index);
      } else {
        final item = _items[index];
        // Check stock limit
        if (quantity <= item.product.stock) {
          _items[index] = item.copyWith(quantity: quantity);
        }
      }
    }

    notifyListeners();
  }

  void increaseQuantity(int productId) {
    final index = _items.indexWhere((item) => item.product.id == productId);

    if (index >= 0) {
      final item = _items[index];
      final newQuantity = item.quantity + 1;

      if (newQuantity <= item.product.stock) {
        _items[index] = item.copyWith(quantity: newQuantity);
        notifyListeners();
      }
    }
  }

  void decreaseQuantity(int productId) {
    final index = _items.indexWhere((item) => item.product.id == productId);

    if (index >= 0) {
      final item = _items[index];
      final newQuantity = item.quantity - 1;

      if (newQuantity <= 0) {
        _items.removeAt(index);
      } else {
        _items[index] = item.copyWith(quantity: newQuantity);
      }

      notifyListeners();
    }
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }

  bool isInCart(int productId) {
    return _items.any((item) => item.product.id == productId);
  }

  CartItem? getCartItem(int productId) {
    try {
      return _items.firstWhere((item) => item.product.id == productId);
    } catch (e) {
      return null;
    }
  }

  int getQuantity(int productId) {
    final item = getCartItem(productId);
    return item?.quantity ?? 0;
  }
}

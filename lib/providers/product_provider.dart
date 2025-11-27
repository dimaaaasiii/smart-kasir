import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';
import '../constants/api_constants.dart';
import 'auth_provider.dart';

class ProductProvider with ChangeNotifier {
  final List<Product> _products = [];
  bool _isLoading = false;
  String? _error;

  List<Product> get products => List.unmodifiable(_products);
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<Product> get inStockProducts =>
      _products.where((product) => product.isInStock).toList();

  Future<void> fetchProducts(AuthProvider authProvider) async {
    if (!authProvider.isAuthenticated) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse(ApiConstants.products),
        headers: {
          'Accept': ApiConstants.accept,
          'Authorization': 'Bearer ${authProvider.token}',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body)['data'] ?? [];
        _products.clear();
        _products.addAll(data.map((json) => Product.fromJson(json)).toList());
        _error = null;
      } else {
        _error = 'Failed to load products';
      }
    } catch (e) {
      _error = 'Network error: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addProduct(AuthProvider authProvider, Product product) async {
    if (!authProvider.isAuthenticated) return false;

    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse(ApiConstants.products),
        headers: {
          'Content-Type': ApiConstants.contentType,
          'Accept': ApiConstants.accept,
          'Authorization': 'Bearer ${authProvider.token}',
        },
        body: json.encode(product.toJson()),
      );

      if (response.statusCode == 201) {
        final newProduct = Product.fromJson(json.decode(response.body)['data']);
        _products.add(newProduct);
        notifyListeners();
        _isLoading = false;
        return true;
      } else {
        _error = 'Failed to add product';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Network error: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProduct(AuthProvider authProvider, Product product) async {
    if (!authProvider.isAuthenticated || product.id == null) return false;

    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.put(
        Uri.parse('${ApiConstants.productDetail}${product.id}'),
        headers: {
          'Content-Type': ApiConstants.contentType,
          'Accept': ApiConstants.accept,
          'Authorization': 'Bearer ${authProvider.token}',
        },
        body: json.encode(product.toJson()),
      );

      if (response.statusCode == 200) {
        final index = _products.indexWhere((p) => p.id == product.id);
        if (index >= 0) {
          _products[index] = Product.fromJson(
            json.decode(response.body)['data'],
          );
        }
        notifyListeners();
        _isLoading = false;
        return true;
      } else {
        _error = 'Failed to update product';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Network error: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteProduct(AuthProvider authProvider, int productId) async {
    if (!authProvider.isAuthenticated) return false;

    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.delete(
        Uri.parse('${ApiConstants.productDetail}$productId'),
        headers: {
          'Accept': ApiConstants.accept,
          'Authorization': 'Bearer ${authProvider.token}',
        },
      );

      if (response.statusCode == 200) {
        _products.removeWhere((product) => product.id == productId);
        notifyListeners();
        _isLoading = false;
        return true;
      } else {
        _error = 'Failed to delete product';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Network error: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Product? findById(int id) {
    try {
      return _products.firstWhere((product) => product.id == id);
    } catch (e) {
      return null;
    }
  }

  Product? findByBarcode(String barcode) {
    try {
      return _products.firstWhere((product) => product.barcode == barcode);
    } catch (e) {
      return null;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}

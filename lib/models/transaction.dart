import 'cart_item.dart';
import 'product.dart';

enum TransactionStatus { pending, completed, cancelled }

class Transaction {
  final int? id;
  final List<CartItem> items;
  final double totalAmount;
  final TransactionStatus status;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? receiptNumber;

  Transaction({
    this.id,
    required this.items,
    required this.totalAmount,
    this.status = TransactionStatus.pending,
    this.createdAt,
    this.updatedAt,
    this.receiptNumber,
  });

  factory Transaction.fromJson(
    Map<String, dynamic> json,
    List<Product> products,
  ) {
    // Create a map of products by ID for quick lookup
    final productMap = {for (var product in products) product.id: product};

    final items = (json['items'] as List<dynamic>? ?? []).map((itemJson) {
      final productId = itemJson['product_id'];
      final product = productMap[productId];
      if (product == null) {
        throw Exception('Product with ID $productId not found');
      }
      return CartItem.fromJson(itemJson, product);
    }).toList();

    return Transaction(
      id: json['id'],
      items: items,
      totalAmount: double.parse(json['total_amount'].toString()),
      status: _parseStatus(json['status']),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
      receiptNumber: json['receipt_number'],
    );
  }

  static TransactionStatus _parseStatus(String? status) {
    switch (status?.toLowerCase()) {
      case 'completed':
        return TransactionStatus.completed;
      case 'cancelled':
        return TransactionStatus.cancelled;
      default:
        return TransactionStatus.pending;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'items': items.map((item) => item.toJson()).toList(),
      'total_amount': totalAmount,
      'status': status.name,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'receipt_number': receiptNumber,
    };
  }

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  Transaction copyWith({
    int? id,
    List<CartItem>? items,
    double? totalAmount,
    TransactionStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? receiptNumber,
  }) {
    return Transaction(
      id: id ?? this.id,
      items: items ?? this.items,
      totalAmount: totalAmount ?? this.totalAmount,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      receiptNumber: receiptNumber ?? this.receiptNumber,
    );
  }
}

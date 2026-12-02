import 'package:cloud_firestore/cloud_firestore.dart';

class CartItem {
  String? id;
  String productId;
  String productName;
  double productPrice;
  List<String> productImages;
  String productCategory;
  int quantity;
  DateTime? addedAt;

  CartItem({
    this.id,
    required this.productId,
    required this.productName,
    required this.productPrice,
    required this.productImages,
    required this.productCategory,
    required this.quantity,
    this.addedAt,
  });

  double get totalPrice => productPrice * quantity;

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'productName': productName,
      'productPrice': productPrice,
      'productImages': productImages,
      'productCategory': productCategory,
      'quantity': quantity,
      'addedAt': addedAt ?? DateTime.now(),
    };
  }

  factory CartItem.fromMap(Map<String, dynamic> map, String itemId) {
    return CartItem(
      id: itemId,
      productId: map['productId'] ?? '',
      productName: map['productName'] ?? '',
      productPrice: (map['productPrice'] ?? 0).toDouble(),
      productImages: List<String>.from(map['productImages'] ?? []),
      productCategory: map['productCategory'] ?? '',
      quantity: map['quantity'] ?? 1,
      addedAt: (map['addedAt'] as Timestamp?)?.toDate(),
    );
  }
}

class Cart {
  List<CartItem> items;
  double get totalAmount {
    return items.fold(0, (total, item) => total + item.totalPrice);
  }
  int get totalItems {
    return items.fold(0, (total, item) => total + item.quantity);
  }

  Cart({required this.items});
}
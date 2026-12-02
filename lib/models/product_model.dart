import 'package:cloud_firestore/cloud_firestore.dart';

class ProductModel {
  String? productId;
  String productName;
  String productDescription;
  double productPrice;
  List<String> productImages;
  String productCategory;
  DateTime? createdAt;
  DateTime? updatedAt;

  ProductModel({
    this.productId,
    required this.productName,
    required this.productDescription,
    required this.productPrice,
    required this.productImages,
    required this.productCategory,
    this.createdAt,
    this.updatedAt,
  });

  // Convertir vers Map pour Firestore
  Map<String, dynamic> toMap() {
    return {
      'productName': productName,
      'productDescription': productDescription,
      'productPrice': productPrice,
      'productImages': productImages,
      'productCategory': productCategory,
      'createdAt': createdAt ?? DateTime.now(),
      'updatedAt': DateTime.now(),
    };
  }

  // Créer depuis Firestore
  factory ProductModel.fromMap(Map<String, dynamic> map, String productId) {
    return ProductModel(
      productId: productId,
      productName: map['productName'] ?? '',
      productDescription: map['productDescription'] ?? '',
      productPrice: (map['productPrice'] ?? 0).toDouble(),
      productImages: List<String>.from(map['productImages'] ?? []),
      productCategory: map['productCategory'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
    );
  }
}
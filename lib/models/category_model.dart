import 'package:cloud_firestore/cloud_firestore.dart';

class CategoryModel {
  String? id;
  String name;
  String description;
  String? imageUrl;
  DateTime? createdAt;
  DateTime? updatedAt;
  bool isActive;
  int productCount;

  CategoryModel({
    this.id,
    required this.name,
    required this.description,
    this.imageUrl,
    this.createdAt,
    this.updatedAt,
    this.isActive = true,
    this.productCount = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'imageUrl': imageUrl ?? '',
      'createdAt': createdAt ?? DateTime.now(),
      'updatedAt': DateTime.now(),
      'isActive': isActive,
      'productCount': productCount,
    };
  }

  factory CategoryModel.fromMap(Map<String, dynamic> map, String categoryId) {
    return CategoryModel(
      id: categoryId,
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      imageUrl: map['imageUrl'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
      isActive: map['isActive'] ?? true,
      productCount: map['productCount'] ?? 0,
    );
  }
}
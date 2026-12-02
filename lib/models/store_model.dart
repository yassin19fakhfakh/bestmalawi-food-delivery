import 'package:cloud_firestore/cloud_firestore.dart';

class StoreModel {
  String? storeId;
  String storeName;
  String storeAddress;
  String storePhone;
  String storeEmail;
  List<String> storeImages;
  String storeDescription;
  DateTime? createdAt;
  DateTime? updatedAt;

  StoreModel({
    this.storeId,
    required this.storeName,
    required this.storeAddress,
    required this.storePhone,
    required this.storeEmail,
    required this.storeImages,
    required this.storeDescription,
    this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'storeName': storeName,
      'storeAddress': storeAddress,
      'storePhone': storePhone,
      'storeEmail': storeEmail,
      'storeImages': storeImages,
      'storeDescription': storeDescription,
      'createdAt': createdAt ?? DateTime.now(),
      'updatedAt': DateTime.now(),
    };
  }

  factory StoreModel.fromMap(Map<String, dynamic> map, String storeId) {
    return StoreModel(
      storeId: storeId,
      storeName: map['storeName'] ?? '',
      storeAddress: map['storeAddress'] ?? '',
      storePhone: map['storePhone'] ?? '',
      storeEmail: map['storeEmail'] ?? '',
      storeImages: List<String>.from(map['storeImages'] ?? []),
      storeDescription: map['storeDescription'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
    );
  }
}
import 'package:cloud_firestore/cloud_firestore.dart';

enum CollaboratorRole {
  livreur,
  coordinateur
}

class CollaboratorModel {
  String? id;
  String nom;
  String prenom;
  int age;
  String email;
  String magasinId;
  CollaboratorRole role;
  DateTime? createdAt;
  DateTime? updatedAt;
  bool isActive;
  bool isAvailable;
  String? currentMagasinId;

  CollaboratorModel({
    this.id,
    required this.nom,
    required this.prenom,
    required this.age,
    required this.email,
    required this.magasinId,
    required this.role,
    this.createdAt,
    this.updatedAt,
    this.isActive = true,
    this.isAvailable = true,
    this.currentMagasinId,
  });

  Map<String, dynamic> toMap() {
    return {
      'nom': nom,
      'prenom': prenom,
      'age': age,
      'email': email,
      'magasinId': magasinId,
      'role': role.toString().split('.').last,
      'createdAt': createdAt ?? DateTime.now(),
      'updatedAt': DateTime.now(),
      'isActive': isActive,
      'isAvailable': isAvailable,
      'currentMagasinId': currentMagasinId ?? magasinId,
    };
  }

  factory CollaboratorModel.fromMap(Map<String, dynamic> map, String collaboratorId) {
    return CollaboratorModel(
      id: collaboratorId,
      nom: map['nom'] ?? '',
      prenom: map['prenom'] ?? '',
      age: map['age'] ?? 0,
      email: map['email'] ?? '',
      magasinId: map['magasinId'] ?? '',
      role: map['role'] == 'coordinateur'
          ? CollaboratorRole.coordinateur
          : CollaboratorRole.livreur,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
      isActive: map['isActive'] ?? true,
      isAvailable: map['isAvailable'] ?? true,
      currentMagasinId: map['currentMagasinId'] ?? map['magasinId'],
    );
  }

  String get roleText {
    return role == CollaboratorRole.coordinateur ? 'Coordinateur' : 'Livreur';
  }

  // ✅ AJOUTEZ CETTE MÉTHODE copyWith
  CollaboratorModel copyWith({
    String? id,
    String? nom,
    String? prenom,
    int? age,
    String? email,
    String? magasinId,
    CollaboratorRole? role,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
    bool? isAvailable,
    String? currentMagasinId,
  }) {
    return CollaboratorModel(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      prenom: prenom ?? this.prenom,
      age: age ?? this.age,
      email: email ?? this.email,
      magasinId: magasinId ?? this.magasinId,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
      isAvailable: isAvailable ?? this.isAvailable,
      currentMagasinId: currentMagasinId ?? this.currentMagasinId,
    );
  }
}
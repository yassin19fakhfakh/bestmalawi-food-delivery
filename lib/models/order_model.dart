import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

// DÉPLACER OrderItem AVANT OrderModel
class OrderItem {
  String productId;
  String productName;
  double productPrice;
  List<String> productImages;
  String productCategory;
  int quantity;

  OrderItem({
    required this.productId,
    required this.productName,
    required this.productPrice,
    required this.productImages,
    required this.productCategory,
    required this.quantity,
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
    };
  }

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      productId: map['productId'] ?? '',
      productName: map['productName'] ?? '',
      productPrice: (map['productPrice'] ?? 0).toDouble(),
      productImages: List<String>.from(map['productImages'] ?? []),
      productCategory: map['productCategory'] ?? '',
      quantity: map['quantity'] ?? 1,
    );
  }
}

class OrderModel {
  String? orderId;
  String userId;
  String userEmail;
  String nom;
  String prenom;
  String telephone;
  String adresse;
  List<OrderItem> items;
  double totalAmount;
  String status;
  DateTime? createdAt;
  DateTime? updatedAt;
  String? notes;

  // NOUVEAUX CHAMPS POUR LA GESTION AVANCÉE
  String? assignedStoreId;
  String? assignedCoordinatorId;
  String? assignedDeliveryId;
  String? currentHandlerId;
  String? currentHandlerRole;

  OrderModel({
    this.orderId,
    required this.userId,
    required this.userEmail,
    required this.nom,
    required this.prenom,
    required this.telephone,
    required this.adresse,
    required this.items,
    required this.totalAmount,
    this.status = 'pending',
    this.createdAt,
    this.updatedAt,
    this.notes,
    this.assignedStoreId,
    this.assignedCoordinatorId,
    this.assignedDeliveryId,
    this.currentHandlerId,
    this.currentHandlerRole = 'admin',
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'userEmail': userEmail,
      'nom': nom,
      'prenom': prenom,
      'telephone': telephone,
      'adresse': adresse,
      'items': items.map((item) => item.toMap()).toList(),
      'totalAmount': totalAmount,
      'status': status,
      'createdAt': createdAt ?? DateTime.now(),
      'updatedAt': DateTime.now(),
      'notes': notes ?? '',
      'assignedStoreId': assignedStoreId ?? '',
      'assignedCoordinatorId': assignedCoordinatorId ?? '',
      'assignedDeliveryId': assignedDeliveryId ?? '',
      'currentHandlerId': currentHandlerId ?? '',
      'currentHandlerRole': currentHandlerRole ?? 'admin',
    };
  }

  factory OrderModel.fromMap(Map<String, dynamic> map, String orderId) {
    return OrderModel(
      orderId: orderId,
      userId: map['userId'] ?? '',
      userEmail: map['userEmail'] ?? '',
      nom: map['nom'] ?? '',
      prenom: map['prenom'] ?? '',
      telephone: map['telephone'] ?? '',
      adresse: map['adresse'] ?? '',
      items: List<OrderItem>.from(
        (map['items'] ?? []).map((item) => OrderItem.fromMap(item)),
      ),
      totalAmount: (map['totalAmount'] ?? 0).toDouble(),
      status: map['status'] ?? 'pending',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
      notes: map['notes'],
      assignedStoreId: map['assignedStoreId'],
      assignedCoordinatorId: map['assignedCoordinatorId'],
      assignedDeliveryId: map['assignedDeliveryId'],
      currentHandlerId: map['currentHandlerId'],
      currentHandlerRole: map['currentHandlerRole'] ?? 'admin',
    );
  }

  // Méthode utilitaire pour obtenir la couleur du statut
  Color get statusColor {
    switch (status) {
      case 'pending': return Colors.blue;
      case 'confirmed': return Colors.green;
      case 'preparing': return Colors.orange;
      case 'waiting_courier': return Colors.blue;
      case 'courier_assigned': return Colors.blue;
      case 'pickup_in_progress': return Colors.purple;
      case 'picked_up': return Colors.purple;
      case 'on_the_way': return Colors.deepPurple;
      case 'delivered': return Colors.green;
      case 'cancelled': return Colors.red;
      default: return Colors.grey;
    }
  }

  // Méthode utilitaire pour obtenir le texte du statut
  String get statusText {
    switch (status) {
      case 'pending': return 'Commande créée';
      case 'confirmed': return 'Commande confirmée';
      case 'preparing': return 'En préparation';
      case 'waiting_courier': return 'En attente de livreur';
      case 'courier_assigned': return 'Livreur assigné';
      case 'pickup_in_progress': return 'Récupération en cours';
      case 'picked_up': return 'Commande récupérée';
      case 'on_the_way': return 'En livraison';
      case 'delivered': return 'Livrée';
      case 'cancelled': return 'Annulée';
      default: return status;
    }
  }

  // Méthode pour savoir qui peut modifier la commande
  bool canBeModifiedBy(String role) {
    switch (role) {
      case 'admin':
        return status == 'pending';
      case 'coordinateur':
        return ['confirmed', 'preparing', 'waiting_courier', 'courier_assigned', 'pickup_in_progress', 'picked_up'].contains(status);
      case 'livreur':
        return ['on_the_way', 'delivered', 'cancelled'].contains(status);
      default:
        return false;
    }
  }

  // Méthode pour obtenir les prochains statuts possibles
  List<String> getNextPossibleStatuses(String role) {
    switch (role) {
      case 'admin':
        return ['confirmed', 'cancelled'];
      case 'coordinateur':
        switch (status) {
          case 'confirmed': return ['preparing', 'cancelled'];
          case 'preparing': return ['waiting_courier', 'cancelled'];
          case 'waiting_courier': return ['courier_assigned', 'cancelled'];
          case 'courier_assigned': return ['pickup_in_progress', 'cancelled'];
          case 'pickup_in_progress': return ['picked_up', 'cancelled'];
          case 'picked_up': return ['on_the_way']; // Passer au livreur
          default: return [];
        }
      case 'livreur':
        switch (status) {
          case 'courier_assigned': return ['pickup_in_progress', 'cancelled'];
          case 'pickup_in_progress': return ['picked_up', 'cancelled'];
          case 'picked_up': return ['on_the_way', 'cancelled'];
          case 'on_the_way': return ['delivered', 'cancelled'];
          default: return [];
        }
      default:
        return [];
    }
  }

  // Méthode pour vérifier si le statut est final
  bool get isFinalStatus {
    return ['delivered', 'cancelled'].contains(status);
  }

  // Méthode pour obtenir l'icône du statut
  IconData get statusIcon {
    switch (status) {
      case 'pending': return Icons.pending;
      case 'confirmed': return Icons.check_circle;
      case 'preparing': return Icons.restaurant;
      case 'waiting_courier': return Icons.person_search;
      case 'courier_assigned': return Icons.delivery_dining;
      case 'pickup_in_progress': return Icons.directions_bike;
      case 'picked_up': return Icons.takeout_dining;
      case 'on_the_way': return Icons.local_shipping;
      case 'delivered': return Icons.done_all;
      case 'cancelled': return Icons.cancel;
      default: return Icons.help;
    }
  }

  // Méthode pour obtenir la description du flux
  String get statusDescription {
    switch (status) {
      case 'pending':
        return 'Le client vient de passer la commande, en attente de confirmation par l\'admin.';
      case 'confirmed':
        return 'L\'admin a confirmé la commande et l\'a assignée à un magasin.';
      case 'preparing':
        return '🟠 Le restaurant commence à préparer les plats.';
      case 'waiting_courier':
        return '🔵 En attente de livreur / Assignation du driver.';
      case 'courier_assigned':
        return '🔵 Livreur assigné.';
      case 'pickup_in_progress':
        return '🟣 Récupération en cours.';
      case 'picked_up':
        return '🟣 Commande récupérée.';
      case 'on_the_way':
        return '🚚 En livraison / Out for delivery.';
      case 'delivered':
        return '🟢 Livrée avec succès.';
      case 'cancelled':
        return '🔴 Commande annulée.';
      default:
        return 'Statut inconnu.';
    }
  }

  // Méthode pour valider une transition de statut
  bool canTransitionTo(String newStatus, String userRole) {
    if (isFinalStatus) return false;
    return getNextPossibleStatuses(userRole).contains(newStatus);
  }

  // Méthode statique pour obtenir tous les statuts possibles
  static List<Map<String, dynamic>> getAllStatuses() {
    return [
      {'value': 'pending', 'label': 'Commande créée', 'color': Colors.blue, 'icon': Icons.pending},
      {'value': 'confirmed', 'label': 'Commande confirmée', 'color': Colors.green, 'icon': Icons.check_circle},
      {'value': 'preparing', 'label': 'En préparation', 'color': Colors.orange, 'icon': Icons.restaurant},
      {'value': 'waiting_courier', 'label': 'En attente de livreur', 'color': Colors.blue, 'icon': Icons.person_search},
      {'value': 'courier_assigned', 'label': 'Livreur assigné', 'color': Colors.blue, 'icon': Icons.delivery_dining},
      {'value': 'pickup_in_progress', 'label': 'Récupération en cours', 'color': Colors.purple, 'icon': Icons.directions_bike},
      {'value': 'picked_up', 'label': 'Commande récupérée', 'color': Colors.purple, 'icon': Icons.takeout_dining},
      {'value': 'on_the_way', 'label': 'En livraison', 'color': Colors.deepPurple, 'icon': Icons.local_shipping},
      {'value': 'delivered', 'label': 'Livrée', 'color': Colors.green, 'icon': Icons.done_all},
      {'value': 'cancelled', 'label': 'Annulée', 'color': Colors.red, 'icon': Icons.cancel},
    ];
  }
}
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/order_model.dart';
import 'cart_service.dart';

class OrderService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Créer une nouvelle commande
  Future<String> createOrder(OrderModel order) async {
    try {
      print(' Création commande en cours...');
      print('Client: ${order.nom} ${order.prenom}');
      print('Total: ${order.totalAmount} €');
      print('Articles: ${order.items.length}');
      
      final docRef = await _firestore.collection('orders').add(order.toMap());
      print('✅ Commande créée avec ID: ${docRef.id}');
      
      // Ajouter un premier statut dans l'historique
      await _firestore.collection('orders').doc(docRef.id).collection('history').add({
        'status': 'pending',
        'handlerId': order.userId,
        'handlerRole': 'client',
        'timestamp': FieldValue.serverTimestamp(),
        'message': 'Commande créée par le client',
      });
      print('✅ Historique initialisé');

      // Vider le panier après commande
      final cartService = CartService();
      await cartService.clearCart();
      print('✅ Panier vidé');

      return docRef.id;
    } catch (e) {
      print('❌ Erreur création commande: $e');
      throw 'Erreur lors de la création de la commande: $e';
    }
  }

  // Récupérer les commandes d'un utilisateur
  Stream<List<OrderModel>> getUserOrders() {
    final userId = _auth.currentUser?.uid;
    if (userId == null) throw 'Utilisateur non connecté';

    return _firestore
        .collection('orders')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return OrderModel.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  // Récupérer toutes les commandes (pour admin)
  Stream<List<OrderModel>> getAllOrders() {
    return _firestore
        .collection('orders')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return OrderModel.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  // Récupérer les commandes par statut
  Stream<List<OrderModel>> getOrdersByStatus(String status) {
    return _firestore
        .collection('orders')
        .where('status', isEqualTo: status)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return OrderModel.fromMap(doc.data(), doc.id);
      }).toList()
      // Trier côté client au lieu d'utiliser orderBy
      ..sort((a, b) => b.createdAt!.compareTo(a.createdAt!));
    });
  }

  // Récupérer les commandes par coordinateur (magasin)
  Stream<List<OrderModel>> getOrdersByCoordinator(String storeId) {
    return _firestore
        .collection('orders')
        .where('assignedStoreId', isEqualTo: storeId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return OrderModel.fromMap(doc.data(), doc.id);
      }).where((order) {
        // Filtrer côté client pour éviter l'index composite
        return ['confirmed', 'preparing', 'waiting_courier', 'courier_assigned']
            .contains(order.status);
      }).toList()
      // Trier côté client au lieu d'utiliser orderBy
      ..sort((a, b) => b.createdAt!.compareTo(a.createdAt!));
    });
  }

  // Récupérer les commandes par livreur
  Stream<List<OrderModel>> getOrdersByDelivery(String deliveryId) {
    return _firestore
        .collection('orders')
        .where('assignedDeliveryId', isEqualTo: deliveryId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return OrderModel.fromMap(doc.data(), doc.id);
      }).where((order) {
        // Filtrer côté client pour éviter l'index composite
        return ['courier_assigned', 'pickup_in_progress', 'picked_up', 'on_the_way']
            .contains(order.status);
      }).toList();
    });
  }

  // NOUVEAU: Récupérer les commandes pour livreur SANS filtre assignedDeliveryId restrictif
  // Cette méthode récupère toutes les commandes avec les statuts appropriés et filtre côté client
  Stream<List<OrderModel>> getOrdersByDeliveryWithoutFilter(String deliveryId) {
    return _firestore
        .collection('orders')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return OrderModel.fromMap(doc.data(), doc.id);
      }).where((order) {
        // Filtrer côté client pour les statuts de livreur valides
        final validStatus = ['courier_assigned', 'pickup_in_progress', 'picked_up', 'on_the_way']
            .contains(order.status);
        
        // Filtre flexible: soit assignedDeliveryId correspond, soit currentHandlerId correspond
        final assignedToDelivery = order.assignedDeliveryId == deliveryId || 
                                 order.currentHandlerId == deliveryId;
        
        return validStatus && assignedToDelivery;
      }).toList();
    });
  }

  // Assigner une commande à un magasin
  Future<void> assignOrderToStore(String orderId, String storeId, String? coordinatorId) async {
    try {
      await _firestore.collection('orders').doc(orderId).update({
        'assignedStoreId': storeId,
        'assignedCoordinatorId': coordinatorId,
        'status': 'confirmed',
        'currentHandlerId': coordinatorId,
        'currentHandlerRole': 'coordinateur',
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw 'Erreur assignation magasin: $e';
    }
  }

  // Assigner une commande à un livreur
  Future<void> assignOrderToDelivery(String orderId, String deliveryId, String? coordinatorId) async {
    try {
      await _firestore.collection('orders').doc(orderId).update({
        'assignedDeliveryId': deliveryId,
        'status': 'courier_assigned',
        'currentHandlerId': deliveryId,
        'currentHandlerRole': 'livreur',
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw 'Erreur assignation livreur: $e';
    }
  }

  // Assigner une commande à un magasin ET un livreur spécifique (par admin)
  Future<void> assignOrderToStoreAndDeliveryAdmin(String orderId, String storeId, String? coordinatorId, String deliveryId) async {
    try {
      await _firestore.collection('orders').doc(orderId).update({
        'assignedStoreId': storeId,
        'assignedCoordinatorId': coordinatorId,
        'assignedDeliveryId': deliveryId,
        'status': 'confirmed', // Commence par confirmed pour que coordinateur puisse gérer
        'currentHandlerId': coordinatorId,
        'currentHandlerRole': 'coordinateur',
        'updatedAt': FieldValue.serverTimestamp(),
      });
      
      // Ajouter à l'historique
      await _firestore.collection('orders').doc(orderId).collection('history').add({
        'status': 'confirmed',
        'handlerId': coordinatorId ?? '',
        'handlerRole': 'admin',
        'timestamp': FieldValue.serverTimestamp(),
        'message': '🔵 Admin: Commande assignée au magasin $storeId et au livreur ${deliveryId}',
      });
      
      // Notifier l'assignation au livreur
      await _firestore.collection('orders').doc(orderId).collection('history').add({
        'status': 'courier_assigned',
        'handlerId': deliveryId,
        'handlerRole': 'admin',
        'timestamp': FieldValue.serverTimestamp(),
        'message': '🔵 Admin: Livreur pré-assigné - en attente de confirmation par coordinateur',
      });
    } catch (e) {
      throw 'Erreur assignation magasin et livreur: $e';
    }
  }

  // Mettre à jour le statut avec historique et validation
  Future<void> updateOrderStatus(String orderId, String newStatus, String? handlerId, String handlerRole) async {
    try {
      // Récupérer la commande actuelle pour validation
      final orderDoc = await _firestore.collection('orders').doc(orderId).get();
      if (!orderDoc.exists) {
        throw 'Commande non trouvée';
      }
      
      final orderData = orderDoc.data()!;
      final currentStatus = orderData['status'] as String? ?? 'pending';
      
      // Créer un OrderModel temporaire pour validation
      final tempOrder = OrderModel.fromMap(orderData, orderId);
      
      // Valider la transition de statut
      if (!tempOrder.canTransitionTo(newStatus, handlerRole)) {
        throw 'Transition de statut non autorisée: $currentStatus -> $newStatus par $handlerRole';
      }
      
      // Préparer les données de mise à jour
      final updateData = {
        'status': newStatus,
        'currentHandlerId': handlerId ?? '',
        'currentHandlerRole': handlerRole,
        'updatedAt': FieldValue.serverTimestamp(),
      };
      
      // Mettre à jour les champs spécifiques selon le statut
      if (newStatus == 'courier_assigned' && handlerRole == 'coordinateur') {
        // Conserver l'assignation du coordinateur
        if (handlerId != null) {
          updateData['assignedCoordinatorId'] = handlerId;
        }
      } else if (newStatus == 'courier_assigned' && handlerRole == 'livreur') {
        // Assigner le livreur spécifique
        if (handlerId != null) {
          updateData['assignedDeliveryId'] = handlerId;
        }
      }
      
      await _firestore.collection('orders').doc(orderId).update(updateData);

      // Ajouter à l'historique avec message descriptif
      final historyMessage = _getHistoryMessage(newStatus, handlerRole);
      await _firestore.collection('orders').doc(orderId).collection('history').add({
        'status': newStatus,
        'handlerId': handlerId ?? '',
        'handlerRole': handlerRole,
        'timestamp': FieldValue.serverTimestamp(),
        'message': historyMessage,
        'previousStatus': currentStatus,
      });
      
      print('✅ Statut mis à jour: $orderId -> $newStatus par $handlerRole');
    } catch (e) {
      print('❌ Erreur mise à jour statut: $e');
      throw 'Erreur mise à jour statut: $e';
    }
  }
  
  // Obtenir un message descriptif pour l'historique
  String _getHistoryMessage(String status, String handlerRole) {
    switch (status) {
      case 'confirmed':
        return handlerRole == 'admin' ? 'Commande confirmée et assignée par l\'admin' : 'Commande confirmée';
      case 'preparing':
        return '🟠 Le restaurant commence à préparer les plats';
      case 'waiting_courier':
        return '🔵 En attente de livreur / Assignation du driver';
      case 'courier_assigned':
        return handlerRole == 'coordinateur' ? '🔵 Livreur assigné par le coordinateur' : '🔵 Livreur assigné';
      case 'pickup_in_progress':
        return '🟣 Récupération en cours';
      case 'picked_up':
        return '🟣 Commande récupérée par le livreur';
      case 'on_the_way':
        return '🚚 En livraison / Out for delivery';
      case 'delivered':
        return '🟢 Commande livrée avec succès';
      case 'cancelled':
        return '🔴 Commande annulée par $handlerRole';
      default:
        return 'Statut mis à jour: $status';
    }
  }
  
  // Valider une transition de statut
  Future<bool> canUpdateOrderStatus(String orderId, String newStatus, String handlerRole) async {
    try {
      final order = await getOrderById(orderId);
      return order.canTransitionTo(newStatus, handlerRole);
    } catch (e) {
      print('❌ Erreur validation transition: $e');
      return false;
    }
  }
  
  // Récupérer l'historique d'une commande
  Future<List<Map<String, dynamic>>> getOrderHistory(String orderId) async {
    try {
      final snapshot = await _firestore
          .collection('orders')
          .doc(orderId)
          .collection('history')
          .orderBy('timestamp', descending: true)
          .get();
      
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      print('❌ Erreur récupération historique: $e');
      return [];
    }
  }

  // Récupérer une commande par ID
  Future<OrderModel> getOrderById(String orderId) async {
    try {
      final doc = await _firestore.collection('orders').doc(orderId).get();
      if (doc.exists) {
        return OrderModel.fromMap(doc.data()!, doc.id);
      }
      throw 'Commande non trouvée';
    } catch (e) {
      throw 'Erreur lors de la récupération de la commande: $e';
    }
  }
}
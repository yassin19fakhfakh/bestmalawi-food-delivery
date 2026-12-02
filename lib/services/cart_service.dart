import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/cart_model.dart';

class CartService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Référence à la collection panier de l'utilisateur
  CollectionReference get _cartCollection {
    final userId = _auth.currentUser?.uid;
    if (userId == null) throw 'Utilisateur non connecté';
    return _firestore.collection('users').doc(userId).collection('cart');
  }

  // Ajouter un produit au panier
  Future<void> addToCart(CartItem cartItem) async {
    try {
      // Vérifier si le produit est déjà dans le panier
      final query = await _cartCollection
          .where('productId', isEqualTo: cartItem.productId)
          .get();

      if (query.docs.isNotEmpty) {
        // Mettre à jour la quantité
        final existingDoc = query.docs.first;
        final existingQuantity = existingDoc.get('quantity') ?? 0;
        await existingDoc.reference.update({
          'quantity': existingQuantity + cartItem.quantity,
          'addedAt': FieldValue.serverTimestamp(),
        });
      } else {
        // Ajouter un nouvel élément
        await _cartCollection.add(cartItem.toMap());
      }
    } catch (e) {
      throw 'Erreur lors de l\'ajout au panier: $e';
    }
  }

  // Récupérer le panier de l'utilisateur
  Stream<List<CartItem>> getCartItems() {
    final userId = _auth.currentUser?.uid;
    if (userId == null) throw 'Utilisateur non connecté';

    return _firestore
        .collection('users')
        .doc(userId)
        .collection('cart')
        .orderBy('addedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return CartItem.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  // Mettre à jour la quantité d'un produit
  Future<void> updateQuantity(String itemId, int newQuantity) async {
    try {
      if (newQuantity <= 0) {
        await removeFromCart(itemId);
      } else {
        await _cartCollection.doc(itemId).update({
          'quantity': newQuantity,
          'addedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      throw 'Erreur lors de la mise à jour de la quantité: $e';
    }
  }

  // Supprimer un produit du panier
  Future<void> removeFromCart(String itemId) async {
    try {
      await _cartCollection.doc(itemId).delete();
    } catch (e) {
      throw 'Erreur lors de la suppression du panier: $e';
    }
  }

  // Vider tout le panier
  Future<void> clearCart() async {
    try {
      final snapshot = await _cartCollection.get();
      final batch = _firestore.batch();

      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();
    } catch (e) {
      throw 'Erreur lors du vidage du panier: $e';
    }
  }

  // Récupérer le nombre total d'articles dans le panier
  Stream<int> getCartItemCount() {
    return getCartItems().map((items) {
      return items.fold(0, (total, item) => total + item.quantity);
    });
  }
}
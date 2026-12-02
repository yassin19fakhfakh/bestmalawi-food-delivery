import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/store_model.dart';

class StoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Ajouter un magasin
  Future<void> addStore(StoreModel store) async {
    try {
      await _firestore.collection('stores').add(store.toMap());
    } catch (e) {
      throw 'Erreur lors de l\'ajout du magasin: $e';
    }
  }

  // Modifier un magasin
  Future<void> updateStore(String storeId, StoreModel store) async {
    try {
      await _firestore.collection('stores').doc(storeId).update(store.toMap());
    } catch (e) {
      throw 'Erreur lors de la modification du magasin: $e';
    }
  }

  // Supprimer un magasin
  Future<void> deleteStore(String storeId) async {
    try {
      await _firestore.collection('stores').doc(storeId).delete();
    } catch (e) {
      throw 'Erreur lors de la suppression du magasin: $e';
    }
  }

  // Récupérer tous les magasins
  Stream<List<StoreModel>> getStores() {
    return _firestore
        .collection('stores')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return StoreModel.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  // Récupérer un magasin par ID
  Future<StoreModel> getStoreById(String storeId) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('stores').doc(storeId).get();
      if (doc.exists) {
        return StoreModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
      throw 'Magasin non trouvé';
    } catch (e) {
      throw 'Erreur lors de la récupération du magasin: $e';
    }
  }
}
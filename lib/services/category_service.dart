import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/category_model.dart';
import 'product_service.dart';

class CategoryService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final ProductService _productService = ProductService();

  CollectionReference get _categoriesCollection => _firestore.collection('categories');
  CollectionReference get _productsCollection => _firestore.collection('products');

  // Ajouter une catégorie
  Future<void> addCategory(CategoryModel category) async {
    try {
      await _categoriesCollection.add(category.toMap());
    } catch (e) {
      throw 'Erreur lors de l\'ajout de la catégorie: $e';
    }
  }

  // Modifier une catégorie
  Future<void> updateCategory(String categoryId, CategoryModel category) async {
    try {
      await _categoriesCollection.doc(categoryId).update(category.toMap());
    } catch (e) {
      throw 'Erreur lors de la modification de la catégorie: $e';
    }
  }

  // Supprimer une catégorie ET tous ses produits
  Future<void> deleteCategory(String categoryId, String categoryName) async {
    try {
      // 1. Supprimer tous les produits de cette catégorie
      final productsSnapshot = await _productsCollection
          .where('productCategory', isEqualTo: categoryName)
          .get();

      final batch = _firestore.batch();

      for (final doc in productsSnapshot.docs) {
        batch.delete(doc.reference);
      }

      // 2. Supprimer la catégorie
      batch.delete(_categoriesCollection.doc(categoryId));

      // 3. Exécuter le batch
      await batch.commit();

      print('✅ Catégorie et ${productsSnapshot.docs.length} produit(s) supprimés');

    } catch (e) {
      throw 'Erreur lors de la suppression de la catégorie: $e';
    }
  }

  // Récupérer toutes les catégories
  Stream<List<CategoryModel>> getCategories() {
    return _categoriesCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return CategoryModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }

  // Récupérer une catégorie par ID
  Future<CategoryModel?> getCategoryById(String categoryId) async {
    try {
      final doc = await _categoriesCollection.doc(categoryId).get();
      if (doc.exists) {
        return CategoryModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    } catch (e) {
      throw 'Erreur lors de la récupération de la catégorie: $e';
    }
  }

  // Mettre à jour le compteur de produits
  Future<void> updateProductCount(String categoryName) async {
    try {
      final productsSnapshot = await _productsCollection
          .where('productCategory', isEqualTo: categoryName)
          .get();

      final categoryQuery = await _categoriesCollection
          .where('name', isEqualTo: categoryName)
          .get();

      if (categoryQuery.docs.isNotEmpty) {
        final categoryDoc = categoryQuery.docs.first;
        await categoryDoc.reference.update({
          'productCount': productsSnapshot.docs.length,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      print('Erreur mise à jour compteur: $e');
    }
  }

  // Vérifier si une catégorie existe déjà
  Future<bool> categoryExists(String categoryName) async {
    try {
      final query = await _categoriesCollection
          .where('name', isEqualTo: categoryName)
          .limit(1)
          .get();

      return query.docs.isNotEmpty;
    } catch (e) {
      return false;
    }
  }
}
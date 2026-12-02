import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';
import 'category_service.dart';

class ProductService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Ajouter un produit
  Future<void> addProduct(ProductModel product) async {
    try {
      await _firestore.collection('products').add(product.toMap());

      // ✅ Mettre à jour le compteur de la catégorie
      await updateCategoryProductCount(product.productCategory);

    } catch (e) {
      throw 'Erreur lors de l\'ajout du produit: $e';
    }
  }

  // Modifier un produit
  Future<void> updateProduct(String productId, ProductModel product) async {
    try {
      // Récupérer l'ancien produit pour connaître l'ancienne catégorie
      final oldProductDoc = await _firestore.collection('products').doc(productId).get();
      final oldProduct = ProductModel.fromMap(oldProductDoc.data() as Map<String, dynamic>, productId);
      final oldCategory = oldProduct.productCategory;
      final newCategory = product.productCategory;

      // Mettre à jour le produit
      await _firestore.collection('products').doc(productId).update(product.toMap());

      // ✅ Mettre à jour les compteurs des catégories (ancienne et nouvelle)
      if (oldCategory != newCategory) {
        await updateCategoryProductCount(oldCategory);
        await updateCategoryProductCount(newCategory);
      } else {
        await updateCategoryProductCount(newCategory);
      }

    } catch (e) {
      throw 'Erreur lors de la modification du produit: $e';
    }
  }

  // Supprimer un produit
  Future<void> deleteProduct(String productId) async {
    try {
      // Récupérer le produit avant suppression pour connaître sa catégorie
      final productDoc = await _firestore.collection('products').doc(productId).get();
      final product = ProductModel.fromMap(productDoc.data() as Map<String, dynamic>, productId);
      final categoryName = product.productCategory;

      // Supprimer le produit
      await _firestore.collection('products').doc(productId).delete();

      // ✅ Mettre à jour le compteur de la catégorie
      await updateCategoryProductCount(categoryName);

    } catch (e) {
      throw 'Erreur lors de la suppression du produit: $e';
    }
  }

  // Récupérer tous les produits
  Stream<List<ProductModel>> getProducts() {
    return _firestore
        .collection('products')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return ProductModel.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  // Récupérer un produit par ID
  Future<ProductModel> getProductById(String productId) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('products').doc(productId).get();
      if (doc.exists) {
        return ProductModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
      throw 'Produit non trouvé';
    } catch (e) {
      throw 'Erreur lors de la récupération du produit: $e';
    }
  }

  // Mettre à jour le compteur de produits d'une catégorie
  Future<void> updateCategoryProductCount(String categoryName) async {
    try {
      final CategoryService categoryService = CategoryService();
      await categoryService.updateProductCount(categoryName);
    } catch (e) {
      print('Erreur mise à jour compteur catégorie: $e');
    }
  }
}
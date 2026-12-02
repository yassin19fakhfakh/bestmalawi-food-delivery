import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:convert';
import '../../../models/product_model.dart';
import '../../../services/product_service.dart';
import '../../../utils/app.constant.dart';
import 'add_edit_product_screen.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({Key? key}) : super(key: key);

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final ProductService _productService = ProductService();
  final TextEditingController _searchController = TextEditingController();

  // Variables pour le filtre par catégorie
  String _selectedCategory = 'Toutes';
  List<String> _categories = ['Toutes'];

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  // Charger les catégories depuis les produits
  void _loadCategories() {
    _productService.getProducts().listen((products) {
      Set<String> uniqueCategories = {'Toutes'};

      for (var product in products) {
        if (product.productCategory.isNotEmpty) {
          uniqueCategories.add(product.productCategory);
        }
      }

      if (mounted) {
        setState(() {
          _categories = uniqueCategories.toList()
            ..sort();
        });
      }
    });
  }

  Widget _buildProductImage(String imageData) {
    if (imageData.startsWith('data:image')) {
      try {
        return Image.memory(
          base64Decode(imageData
              .split(',')
              .last),
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: Colors.grey[200],
              child: Icon(Icons.broken_image, color: Colors.grey),
            );
          },
        );
      } catch (e) {
        return Container(
          color: Colors.grey[200],
          child: Icon(Icons.error, color: Colors.red),
        );
      }
    } else {
      return Image.network(
        imageData,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: Colors.grey[200],
            child: Icon(Icons.broken_image, color: Colors.grey),
          );
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppConstant.appMainColor,
        title: Text(
          'Gestion des Produits',
          style: TextStyle(
            color: AppConstant.appTextColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.add, color: AppConstant.appTextColor),
            onPressed: () {
              Get.to(() => AddEditProductScreen())?.then((_) {
                // Recharger les catégories après ajout d'un produit
                _loadCategories();
              });
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Barre de recherche
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Rechercher un produit...',
                prefixIcon: Icon(Icons.search, color: AppConstant.appMainColor),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: AppConstant.appMainColor),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onChanged: (value) {
                setState(() {});
              },
            ),
            SizedBox(height: 12),

            // Filtre par catégorie
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.category, color: AppConstant.appMainColor,
                            size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Filtrer par catégorie:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppConstant.appMainColor,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Container(
                      height: 40,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _categories.length,
                        itemBuilder: (context, index) {
                          String category = _categories[index];
                          bool isSelected = _selectedCategory == category;

                          return Container(
                            margin: EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(
                                category,
                                style: TextStyle(
                                  color: isSelected ? Colors.white : AppConstant
                                      .appMainColor,
                                  fontSize: 12,
                                ),
                              ),
                              selected: isSelected,
                              onSelected: (selected) {
                                setState(() {
                                  _selectedCategory =
                                  selected ? category : 'Toutes';
                                });
                              },
                              backgroundColor: Colors.white,
                              selectedColor: AppConstant.appMainColor,
                              side: BorderSide(color: AppConstant.appMainColor),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 8),

            // Indicateur de filtre actif
            if (_selectedCategory != 'Toutes')
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppConstant.appMainColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.filter_alt, size: 16,
                        color: AppConstant.appMainColor),
                    SizedBox(width: 4),
                    Text(
                      'Filtre: $_selectedCategory',
                      style: TextStyle(
                        color: AppConstant.appMainColor,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(width: 8),
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedCategory = 'Toutes';
                        });
                      },
                      child: Icon(Icons.close, size: 16,
                          color: AppConstant.appMainColor),
                    ),
                  ],
                ),
              ),
            SizedBox(height: 8),

            // Liste des produits
            Expanded(
              child: StreamBuilder<List<ProductModel>>(
                stream: _productService.getProducts(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator(
                        color: AppConstant.appMainColor));
                  }

                  if (snapshot.hasError) {
                    return Center(child: Text('Erreur: ${snapshot.error}'));
                  }

                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.inventory_2, size: 80, color: Colors.grey),
                          SizedBox(height: 16),
                          Text(
                            'Aucun produit trouvé',
                            style: TextStyle(fontSize: 18, color: Colors.grey),
                          ),
                          SizedBox(height: 8),
                          Text(
                            _selectedCategory != 'Toutes'
                                ? 'Aucun produit dans la catégorie "$_selectedCategory"'
                                : 'Ajoutez votre premier produit',
                            style: TextStyle(color: Colors.grey),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: 20),
                          ElevatedButton(
                            onPressed: () {
                              Get.to(() => AddEditProductScreen())?.then((_) {
                                _loadCategories();
                              });
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppConstant.appMainColor,
                            ),
                            child: Text('Ajouter un produit'),
                          ),
                        ],
                      ),
                    );
                  }

                  List<ProductModel> products = snapshot.data!;

                  // Appliquer les filtres
                  String searchText = _searchController.text.toLowerCase();

                  if (searchText.isNotEmpty) {
                    products = products.where((product) {
                      return product.productName.toLowerCase().contains(
                          searchText) ||
                          product.productCategory.toLowerCase().contains(
                              searchText);
                    }).toList();
                  }

                  // Filtre par catégorie
                  if (_selectedCategory != 'Toutes') {
                    products = products.where((product) {
                      return product.productCategory == _selectedCategory;
                    }).toList();
                  }

                  // Compteur de résultats
                  int totalResults = products.length;

                  return Column(
                    children: [
                      // Compteur de résultats
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          '$totalResults produit(s) trouvé(s)',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                      ),

                      // Liste des produits
                      Expanded(
                        child: ListView.builder(
                          itemCount: products.length,
                          itemBuilder: (context, index) {
                            ProductModel product = products[index];
                            return _buildProductCard(product);
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(ProductModel product) {
    return Card(
      elevation: 3,
      margin: EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: Colors.grey[200],
          ),
          child: product.productImages.isNotEmpty
              ? ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: _buildProductImage(product.productImages.first),
          )
              : Icon(Icons.shopping_bag, color: AppConstant.appMainColor),
        ),
        title: Text(
          product.productName,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppConstant.appMainColor,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.category, size: 12, color: Colors.grey),
                SizedBox(width: 4),
                Text(
                  product.productCategory,
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
              ],
            ),
            SizedBox(height: 2),
            Text(
              '${product.productPrice.toStringAsFixed(2)} €',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(Icons.edit, color: Colors.blue, size: 20),
              onPressed: () {
                Get.to(() => AddEditProductScreen(product: product))?.then((_) {
                  _loadCategories();
                });
              },
            ),
            IconButton(
              icon: Icon(Icons.delete, color: Colors.red, size: 20),
              onPressed: () {
                _showDeleteDialog(product);
              },
            ),
          ],
        ),
        onTap: () {
          _showProductDetails(product);
        },
      ),
    );
  }

  void _showDeleteDialog(ProductModel product) {
    Get.dialog(
      AlertDialog(
        title: Text('Supprimer le produit'),
        content: Text(
            'Êtes-vous sûr de vouloir supprimer "${product.productName}" ?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Annuler', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () async {
              try {
                await _productService.deleteProduct(product.productId!);
                Get.back();
                Get.snackbar(
                  'Succès',
                  'Produit supprimé avec succès',
                  backgroundColor: Colors.green,
                  colorText: Colors.white,
                );
                // Recharger les catégories après suppression
                _loadCategories();
              } catch (e) {
                Get.back();
                Get.snackbar(
                  'Erreur',
                  'Erreur lors de la suppression: $e',
                  backgroundColor: Colors.red,
                  colorText: Colors.white,
                );
              }
            },
            child: Text('Supprimer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showProductDetails(ProductModel product) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header avec catégorie
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppConstant.appMainColor,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.shopping_bag, color: Colors.white),
                    SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.productName,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            product.productCategory,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Images avec indicateur
              if (product.productImages.isNotEmpty)
                Container(
                  height: 200,
                  child: Stack(
                    children: [
                      PageView.builder(
                        itemCount: product.productImages.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: EdgeInsets.all(8),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: _buildProductImage(
                                  product.productImages[index]),
                            ),
                          );
                        },
                      ),
                      if (product.productImages.length > 1)
                        Positioned(
                          bottom: 10,
                          left: 0,
                          right: 0,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              product.productImages.length,
                                  (index) =>
                                  Container(
                                    width: 8,
                                    height: 8,
                                    margin: EdgeInsets.symmetric(horizontal: 4),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white.withOpacity(0.7),
                                    ),
                                  ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

              // Détails du produit
              Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Prix en évidence
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                          vertical: 12, horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                            color: Colors.green.withOpacity(0.3)),
                      ),
                      child: Center(
                        child: Text(
                          '${product.productPrice.toStringAsFixed(2)} €',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                            fontSize: 20,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 16),

                    // Description
                    Text(
                      'Description:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppConstant.appMainColor,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      product.productDescription,
                      style: TextStyle(
                        color: Colors.grey[700],
                        fontSize: 14,
                      ),
                    ),
                    SizedBox(height: 16),

                    // Informations détaillées
                    Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        children: [
                          _buildDetailRow(
                            icon: Icons.category,
                            label: 'Catégorie',
                            value: product.productCategory,
                          ),
                          SizedBox(height: 8),
                          _buildDetailRow(
                            icon: Icons.photo_library,
                            label: 'Nombre d\'images',
                            value: '${product.productImages.length}',
                          ),
                          if (product.createdAt != null) ...[
                            SizedBox(height: 8),
                            _buildDetailRow(
                              icon: Icons.calendar_today,
                              label: 'Créé le',
                              value: '${_formatDate(product.createdAt!)}',
                            ),
                          ],
                          if (product.updatedAt != null) ...[
                            SizedBox(height: 8),
                            _buildDetailRow(
                              icon: Icons.update,
                              label: 'Modifié le',
                              value: '${_formatDate(product.updatedAt!)}',
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Boutons d'action
              Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  children: [
                    // Bouton Modifier
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: Icon(Icons.edit, size: 18),
                        label: Text('Modifier'),
                        onPressed: () {
                          Get.back();
                          Get
                              .to(() => AddEditProductScreen(product: product))
                              ?.then((_) {
                            _loadCategories();
                          });
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppConstant.appMainColor,
                          side: BorderSide(color: AppConstant.appMainColor),
                          padding: EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    SizedBox(width: 12),

                    // Bouton Supprimer
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: Icon(Icons.delete, size: 18),
                        label: Text('Supprimer'),
                        onPressed: () {
                          Get.back();
                          _showDeleteDialog(product);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Bouton Fermer
              Padding(
                padding: EdgeInsets.only(left: 16, right: 16, bottom: 16),
                child: SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => Get.back(),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.grey,
                      padding: EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text('Fermer'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

// Helper function pour les lignes de détails
  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppConstant.appMainColor),
        SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.grey[600],
            fontSize: 12,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              color: valueColor ?? AppConstant.appMainColor,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

// Helper function pour formater la date
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} à ${date.hour}:${date.minute
        .toString().padLeft(2, '0')}';
  }
}
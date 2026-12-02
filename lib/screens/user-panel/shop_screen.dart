import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:convert';
import '../../../models/product_model.dart';
import '../../../models/cart_model.dart';
import '../../../services/product_service.dart';
import '../../../services/cart_service.dart';
import '../../../utils/app.constant.dart';
import '../user-panel/cart_screen.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({Key? key}) : super(key: key);

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  final ProductService _productService = ProductService();
  final CartService _cartService = CartService();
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

  // Méthode pour ajouter au panier
  void _addToCart(ProductModel product) async {
    try {
      final cartItem = CartItem(
        productId: product.productId!,
        productName: product.productName,
        productPrice: product.productPrice,
        productImages: product.productImages,
        productCategory: product.productCategory,
        quantity: 1,
      );

      await _cartService.addToCart(cartItem);

      Get.snackbar(
        'Succès',
        '${product.productName} ajouté au panier',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: Duration(seconds: 2),
      );
    } catch (e) {
      Get.snackbar(
        'Erreur',
        'Impossible d\'ajouter au panier: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Méthode pour ajouter au panier depuis les détails
  void _addToCartFromDetails(ProductModel product) async {
    try {
      final cartItem = CartItem(
        productId: product.productId!,
        productName: product.productName,
        productPrice: product.productPrice,
        productImages: product.productImages,
        productCategory: product.productCategory,
        quantity: 1,
      );

      await _cartService.addToCart(cartItem);

      Get.back(); // Fermer le dialogue de détails
      Get.snackbar(
        'Succès',
        '${product.productName} ajouté au panier',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: Duration(seconds: 2),
      );
    } catch (e) {
      Get.snackbar(
        'Erreur',
        'Impossible d\'ajouter au panier: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Widget _buildProductImage(String imageData) {
    if (imageData.startsWith('data:image')) {
      try {
        return Image.memory(
          base64Decode(imageData.split(',').last),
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
          'Boutique BestMlawi',
          style: TextStyle(
            color: AppConstant.appTextColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        actions: [
          // Badge panier
          StreamBuilder<int>(
            stream: _cartService.getCartItemCount(),
            builder: (context, snapshot) {
              final itemCount = snapshot.data ?? 0;
              return Stack(
                children: [
                  IconButton(
                    icon: Icon(Icons.shopping_cart, color: AppConstant.appTextColor),
                    onPressed: () {
                      Get.to(() => CartScreen());
                    },
                  ),
                  if (itemCount > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        constraints: BoxConstraints(
                          minWidth: 14,
                          minHeight: 14,
                        ),
                        child: Text(
                          itemCount > 99 ? '99+' : '$itemCount',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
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
                        Icon(Icons.category, color: AppConstant.appMainColor, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Catégories:',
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
                                  color: isSelected ? Colors.white : AppConstant.appMainColor,
                                  fontSize: 12,
                                ),
                              ),
                              selected: isSelected,
                              onSelected: (selected) {
                                setState(() {
                                  _selectedCategory = selected ? category : 'Toutes';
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
                    Icon(Icons.filter_alt, size: 16, color: AppConstant.appMainColor),
                    SizedBox(width: 4),
                    Text(
                      'Catégorie: $_selectedCategory',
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
                      child: Icon(Icons.close, size: 16, color: AppConstant.appMainColor),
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
                    return Center(child: CircularProgressIndicator(color: AppConstant.appMainColor));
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
                            'Aucun produit disponible',
                            style: TextStyle(fontSize: 18, color: Colors.grey),
                          ),
                          SizedBox(height: 8),
                          Text(
                            _selectedCategory != 'Toutes'
                                ? 'Aucun produit dans la catégorie "$_selectedCategory"'
                                : 'Revenez plus tard pour découvrir nos produits',
                            style: TextStyle(color: Colors.grey),
                            textAlign: TextAlign.center,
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
                      return product.productName.toLowerCase().contains(searchText) ||
                          product.productCategory.toLowerCase().contains(searchText);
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

                      // Liste des produits en grille
                      Expanded(
                        child: GridView.builder(
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 0.75,
                          ),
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
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () {
          _showProductDetails(product);
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 200, // Encore plus compact
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image du produit
              Container(
                height: 110,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                  color: Colors.grey[200],
                ),
                child: product.productImages.isNotEmpty
                    ? ClipRRect(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                  child: _buildProductImage(product.productImages.first),
                )
                    : Center(
                  child: Icon(Icons.shopping_bag,
                      color: AppConstant.appMainColor, size: 25),
                ),
              ),

              // Contenu
              Padding(
                padding: const EdgeInsets.all(6.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Nom du produit
                    Text(
                      product.productName,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppConstant.appMainColor,
                        fontSize: 11,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    SizedBox(height: 2),

                    // Catégorie et prix sur la même ligne
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            product.productCategory,
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 9,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          '${product.productPrice.toStringAsFixed(2)} €',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 6),

                    // Bouton "+" très compact
                    Container(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _addToCart(product),
                        icon: Icon(Icons.add, size: 14),
                        label: Text('Panier', style: TextStyle(fontSize: 11)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppConstant.appMainColor,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 2, horizontal: 6),
                          minimumSize: Size(0, 25),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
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
                              child: _buildProductImage(product.productImages[index]),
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
                                  (index) => Container(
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
                      padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.green.withOpacity(0.3)),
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
                  ],
                ),
              ),

              // Boutons d'action
              Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  children: [
                    // Bouton Ajouter au panier
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: Icon(Icons.shopping_cart, size: 20),
                        label: Text('Ajouter au panier'),
                        onPressed: () => _addToCartFromDetails(product),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppConstant.appMainColor,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 12),

                    // Bouton Fermer
                    Container(
                      width: 50,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () => Get.back(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey[300],
                          foregroundColor: Colors.grey[700],
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Icon(Icons.close, size: 20),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
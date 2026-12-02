import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:projet_bestmalawi/models/cart_model.dart';
import 'package:projet_bestmalawi/services/cart_service.dart';
import 'package:projet_bestmalawi/utils/app.constant.dart';
import 'dart:convert';
import 'checkout_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({Key? key}) : super(key: key);

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final CartService _cartService = CartService();
  bool _isLoading = false;
  List<CartItem> _cartItems = [];
  double _totalAmount = 0.0;

  @override
  void initState() {
    super.initState();
    _loadCartItems();
  }

  void _loadCartItems() {
    _cartService.getCartItems().listen((items) {
      if (mounted) {
        setState(() {
          _cartItems = items;
          _totalAmount = _calculateTotalAmount(items);
        });
      }
    });
  }

  double _calculateTotalAmount(List<CartItem> items) {
    return items.fold(0, (total, item) => total + item.totalPrice);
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

  void _updateQuantity(CartItem item, int newQuantity) async {
    setState(() {
      _isLoading = true;
    });

    try {
      await _cartService.updateQuantity(item.id!, newQuantity);
    } catch (e) {
      Get.snackbar(
        'Erreur',
        'Impossible de mettre à jour la quantité: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _removeItem(CartItem item) async {
    setState(() {
      _isLoading = true;
    });

    try {
      await _cartService.removeFromCart(item.id!);
      Get.snackbar(
        'Succès',
        'Produit retiré du panier',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Erreur',
        'Impossible de retirer le produit: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _clearCart() {
    Get.dialog(
      AlertDialog(
        title: Text('Vider le panier'),
        content: Text('Êtes-vous sûr de vouloir vider tout votre panier ?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Annuler', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () async {
              Get.back();
              setState(() {
                _isLoading = true;
              });

              try {
                await _cartService.clearCart();
                Get.snackbar(
                  'Succès',
                  'Panier vidé avec succès',
                  backgroundColor: Colors.green,
                  colorText: Colors.white,
                );
              } catch (e) {
                Get.snackbar(
                  'Erreur',
                  'Impossible de vider le panier: $e',
                  backgroundColor: Colors.red,
                  colorText: Colors.white,
                );
              } finally {
                setState(() {
                  _isLoading = false;
                });
              }
            },
            child: Text('Vider', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _proceedToCheckout() {
    if (_cartItems.isEmpty) return;

    Get.to(() => CheckoutScreen(
      cartItems: _cartItems,
      totalAmount: _totalAmount,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppConstant.appMainColor,
        title: Text(
          'Mon Panier',
          style: TextStyle(
            color: AppConstant.appTextColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        actions: [
          if (_cartItems.isNotEmpty)
            IconButton(
              icon: Icon(Icons.delete_sweep, color: AppConstant.appTextColor),
              onPressed: _clearCart,
            ),
        ],
      ),
      body: _isLoading
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: AppConstant.appMainColor),
            SizedBox(height: 20),
            Text(
              'Chargement...',
              style: TextStyle(
                color: AppConstant.appMainColor,
                fontSize: 16,
              ),
            ),
          ],
        ),
      )
          : StreamBuilder<List<CartItem>>(
        stream: _cartService.getCartItems(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: AppConstant.appMainColor));
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 60, color: Colors.red),
                  SizedBox(height: 16),
                  Text(
                    'Erreur de chargement',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  SizedBox(height: 8),
                  Text(
                    snapshot.error.toString(),
                    style: TextStyle(color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'Votre panier est vide',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Ajoutez des produits pour les voir ici',
                    style: TextStyle(color: Colors.grey),
                  ),
                  SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () => Get.back(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppConstant.appMainColor,
                    ),
                    child: Text('Découvrir les produits'),
                  ),
                ],
              ),
            );
          }

          final cartItems = snapshot.data!;
          final totalAmount = _calculateTotalAmount(cartItems);
          final totalItems = cartItems.fold(0, (total, item) => total + item.quantity);

          return Column(
            children: [
              // Liste des articles
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.all(16),
                  itemCount: cartItems.length,
                  itemBuilder: (context, index) {
                    final item = cartItems[index];
                    return _buildCartItem(item);
                  },
                ),
              ),

              // Résumé et bouton de commande
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  border: Border(top: BorderSide(color: Colors.grey[300]!)),
                ),
                child: Column(
                  children: [
                    // Résumé
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total ($totalItems article${totalItems > 1 ? 's' : ''})',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${totalAmount.toStringAsFixed(2)} €',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppConstant.appMainColor,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),

                    // Bouton commander
                    Container(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _proceedToCheckout,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppConstant.appMainColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          elevation: 2,
                        ),
                        child: Text(
                          'Passer la commande',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCartItem(CartItem item) {
    return Card(
      elevation: 2,
      margin: EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            // Image du produit
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: Colors.grey[200],
              ),
              child: item.productImages.isNotEmpty
                  ? ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: _buildProductImage(item.productImages.first),
              )
                  : Icon(Icons.shopping_bag, color: AppConstant.appMainColor),
            ),
            SizedBox(width: 12),

            // Détails du produit
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.productName,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppConstant.appMainColor,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 4),
                  Text(
                    item.productCategory,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 12,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    '${item.productPrice.toStringAsFixed(2)} €',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                  SizedBox(height: 8),

                  // Contrôle de quantité
                  Row(
                    children: [
                      // Bouton -
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          icon: Icon(Icons.remove, size: 16),
                          onPressed: () => _updateQuantity(item, item.quantity - 1),
                        ),
                      ),
                      SizedBox(width: 8),
                      Text(
                        '${item.quantity}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      SizedBox(width: 8),
                      // Bouton +
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: AppConstant.appMainColor,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          icon: Icon(Icons.add, size: 16, color: Colors.white),
                          onPressed: () => _updateQuantity(item, item.quantity + 1),
                        ),
                      ),
                      Spacer(),
                      // Bouton supprimer
                      IconButton(
                        icon: Icon(Icons.delete, color: Colors.red, size: 20),
                        onPressed: () => _removeItem(item),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
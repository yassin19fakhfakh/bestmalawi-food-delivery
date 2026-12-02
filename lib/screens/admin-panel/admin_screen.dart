import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:projet_bestmalawi/screens/admin-panel/products_screen.dart';
import '../../utils/app.constant.dart';
import '../auth_ui/splash_green.dart';
import 'categories_screen.dart';
import 'collaborateurs_screen.dart';
import 'orders_screen.dart';
import 'stores_screen.dart'; // Ajouter cet import


class AdminScreen extends StatelessWidget {
  const AdminScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstant.appScendorColor,
      appBar: AppBar(
        backgroundColor: AppConstant.appMainColor,
        title: Text(
          'Espace Administrateur',
          style: TextStyle(
            color: AppConstant.appTextColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.logout, color: AppConstant.appTextColor),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              Get.offAll(() => const SplashScreen());
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Carte de bienvenue admin
            Card(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    Icon(Icons.admin_panel_settings,
                        color: AppConstant.appMainColor, size: 40),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Administrateur BestMlawi',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppConstant.appMainColor,
                            ),
                          ),
                          Text(
                            'Panel de gestion de la boutique',
                            style: TextStyle(
                              color: Colors.grey[700],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 20),

            // Grille des fonctionnalités admin
            Expanded(
              child: GridView(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.2,
                ),
                children: [
                  // Dans la grille des fonctionnalités admin, modifiez la carte :
                  // Dans la grille des fonctionnalités admin, remplacez la carte Utilisateurs :
                  _buildAdminCard(
                    icon: Icons.people,
                    title: 'Collaborateurs',
                    onTap: () {
                      Get.to(() => CollaboratorsScreen());
                    },
                  ),
                  // Dans la grille des fonctionnalités admin, modifiez la carte "Produits" :
                  _buildAdminCard(
                    icon: Icons.inventory,
                    title: 'Produits',
                    onTap: () {
                      Get.to(() => ProductsScreen()); // Au lieu du snackbar
                    },
                  ),
                  // Dans la grille des fonctionnalités admin, modifiez la carte "Commandes" :
                  _buildAdminCard(
                    icon: Icons.shopping_cart,
                    title: 'Commandes',
                    onTap: () {
                      Get.to(() => AdminOrdersScreen()); // Au lieu du snackbar
                    },
                  ),
                  // NOUVELLE CARTE POUR LES MAGASINS
                  _buildAdminCard(
                    icon: Icons.store,
                    title: 'Magasins',
                    onTap: () {
                      Get.to(() => StoresScreen());
                    },
                  ),
                  _buildAdminCard(
                    icon: Icons.category,
                    title: 'Catégories',
                    onTap: () {
                      Get.to(() => CategoriesScreen());
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdminCard({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 40, color: AppConstant.appMainColor),
              SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppConstant.appMainColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
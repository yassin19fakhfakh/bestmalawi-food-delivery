import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:convert';
import '../../../models/store_model.dart';
import '../../../services/store_service.dart';
import '../../../utils/app.constant.dart';
import 'add_edit_store_screen.dart';

class StoresScreen extends StatefulWidget {
  const StoresScreen({Key? key}) : super(key: key);

  @override
  State<StoresScreen> createState() => _StoresScreenState();
}

class _StoresScreenState extends State<StoresScreen> {
  final StoreService _storeService = StoreService();
  final TextEditingController _searchController = TextEditingController();

  Widget _buildStoreImage(String imageData) {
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

  void _showDeleteDialog(StoreModel store) {
    Get.dialog(
      AlertDialog(
        title: Text('Supprimer le magasin'),
        content: Text('Êtes-vous sûr de vouloir supprimer "${store.storeName}" ? Cette action est irréversible.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Annuler', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () async {
              try {
                await _storeService.deleteStore(store.storeId!);
                Get.back();
                Get.snackbar(
                  'Succès',
                  'Magasin supprimé avec succès',
                  backgroundColor: Colors.green,
                  colorText: Colors.white,
                );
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppConstant.appMainColor,
        title: Text(
          'Gestion des Magasins',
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
              Get.to(() => AddEditStoreScreen());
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
                hintText: 'Rechercher un magasin...',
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

            // Liste des magasins
            Expanded(
              child: StreamBuilder<List<StoreModel>>(
                stream: _storeService.getStores(),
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
                          Icon(Icons.store, size: 80, color: Colors.grey),
                          SizedBox(height: 16),
                          Text(
                            'Aucun magasin trouvé',
                            style: TextStyle(fontSize: 18, color: Colors.grey),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Ajoutez votre premier magasin',
                            style: TextStyle(color: Colors.grey),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: 20),
                          ElevatedButton(
                            onPressed: () {
                              Get.to(() => AddEditStoreScreen());
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppConstant.appMainColor,
                            ),
                            child: Text('Ajouter un magasin'),
                          ),
                        ],
                      ),
                    );
                  }

                  List<StoreModel> stores = snapshot.data!;

                  // Appliquer les filtres
                  String searchText = _searchController.text.toLowerCase();
                  if (searchText.isNotEmpty) {
                    stores = stores.where((store) {
                      return store.storeName.toLowerCase().contains(searchText) ||
                          store.storeAddress.toLowerCase().contains(searchText) ||
                          store.storeEmail.toLowerCase().contains(searchText);
                    }).toList();
                  }

                  int totalResults = stores.length;

                  return Column(
                    children: [
                      // Compteur de résultats
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          '$totalResults magasin(s) trouvé(s)',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                      ),

                      // Liste des magasins
                      Expanded(
                        child: ListView.builder(
                          itemCount: stores.length,
                          itemBuilder: (context, index) {
                            StoreModel store = stores[index];
                            return _buildStoreCard(store);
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

  Widget _buildStoreCard(StoreModel store) {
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
          child: store.storeImages.isNotEmpty
              ? ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: _buildStoreImage(store.storeImages.first),
          )
              : Icon(Icons.store, color: AppConstant.appMainColor),
        ),
        title: Text(
          store.storeName,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppConstant.appMainColor,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              store.storeAddress,
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: 2),
            Row(
              children: [
                Icon(Icons.phone, size: 12, color: Colors.grey),
                SizedBox(width: 4),
                Text(
                  store.storePhone,
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
              ],
            ),
            SizedBox(height: 2),
            Row(
              children: [
                Icon(Icons.email, size: 12, color: Colors.grey),
                SizedBox(width: 4),
                Text(
                  store.storeEmail,
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(Icons.edit, color: Colors.blue, size: 20),
              onPressed: () {
                Get.to(() => AddEditStoreScreen(store: store));
              },
            ),
            IconButton(
              icon: Icon(Icons.delete, color: Colors.red, size: 20),
              onPressed: () {
                _showDeleteDialog(store);
              },
            ),
          ],
        ),
        onTap: () {
          _showStoreDetails(store);
        },
      ),
    );
  }

  void _showStoreDetails(StoreModel store) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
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
                    Icon(Icons.store, color: Colors.white),
                    SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            store.storeName,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Détails du magasin',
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

              // Images
              if (store.storeImages.isNotEmpty)
                Container(
                  height: 150,
                  child: PageView.builder(
                    itemCount: store.storeImages.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: EdgeInsets.all(8),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: _buildStoreImage(store.storeImages[index]),
                        ),
                      );
                    },
                  ),
                ),

              // Détails
              Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDetailRow(Icons.location_on, 'Adresse', store.storeAddress),
                    _buildDetailRow(Icons.phone, 'Téléphone', store.storePhone),
                    _buildDetailRow(Icons.email, 'Email', store.storeEmail),

                    SizedBox(height: 16),
                    Text(
                      'Description:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppConstant.appMainColor,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(store.storeDescription),

                    // Date de création
                    if (store.createdAt != null) ...[
                      SizedBox(height: 16),
                      _buildDetailRow(
                          Icons.calendar_today,
                          'Date de création',
                          '${_formatDate(store.createdAt!)}'
                      ),
                    ],
                  ],
                ),
              ),

              // Boutons d'action
              Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: Icon(Icons.edit, size: 18),
                        label: Text('Modifier'),
                        onPressed: () {
                          Get.back();
                          Get.to(() => AddEditStoreScreen(store: store));
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppConstant.appMainColor,
                          side: BorderSide(color: AppConstant.appMainColor),
                        ),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: Icon(Icons.delete, size: 18),
                        label: Text('Supprimer'),
                        onPressed: () {
                          Get.back();
                          _showDeleteDialog(store);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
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

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppConstant.appMainColor),
          SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} à ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}
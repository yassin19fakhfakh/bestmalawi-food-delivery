import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/collaborateur_model.dart';
import '../../../models/store_model.dart';
import '../../services/collaborateur_service.dart';
import '../../../services/store_service.dart';
import '../../../utils/app.constant.dart';
import 'add_collaborateur_screen.dart';

class CollaboratorsScreen extends StatefulWidget {
  const CollaboratorsScreen({Key? key}) : super(key: key);

  @override
  State<CollaboratorsScreen> createState() => _CollaboratorsScreenState();
}

class _CollaboratorsScreenState extends State<CollaboratorsScreen> {
  final CollaboratorService _collaboratorService = CollaboratorService();
  final StoreService _storeService = StoreService();
  final TextEditingController _searchController = TextEditingController();

  String _selectedStore = 'Tous';
  List<String> _storeList = ['Tous'];
  Map<String, String> _storeNames = {};

  @override
  void initState() {
    super.initState();
    _loadStores();
  }

  void _loadStores() {
    _storeService.getStores().listen((stores) {
      Set<String> uniqueStores = {'Tous'};
      Map<String, String> storeNames = {};

      for (var store in stores) {
        uniqueStores.add(store.storeId!);
        storeNames[store.storeId!] = store.storeName;
      }

      if (mounted) {
        setState(() {
          _storeList = uniqueStores.toList();
          _storeNames = storeNames;
        });
      }
    });
  }

  String _getStoreName(String storeId) {
    return _storeNames[storeId] ?? 'Magasin inconnu';
  }

  void _showDeleteDialog(CollaboratorModel collaborator) {
    Get.dialog(
      AlertDialog(
        title: Text('Supprimer le collaborateur'),
        content: Text('Êtes-vous sûr de vouloir supprimer "${collaborator.prenom} ${collaborator.nom}" ?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Annuler', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () async {
              try {
                await _collaboratorService.deleteCollaborator(collaborator.id!, collaborator.email);
                Get.back();
                Get.snackbar(
                  'Succès',
                  'Collaborateur supprimé avec succès',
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

  // NOUVELLE MÉTHODE: Afficher les détails du collaborateur
  void _showCollaboratorDetails(CollaboratorModel collaborator) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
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
                    Icon(
                      collaborator.role == CollaboratorRole.coordinateur
                          ? Icons.manage_accounts
                          : Icons.delivery_dining,
                      color: Colors.white,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${collaborator.prenom} ${collaborator.nom}',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            collaborator.roleText,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Détails
              Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDetailRow('Email', collaborator.email),
                    _buildDetailRow('Âge', '${collaborator.age} ans'),
                    _buildDetailRow('Statut', collaborator.isAvailable ? '🟢 Disponible' : '🟠 Indisponible'),
                    SizedBox(height: 8),
                    Divider(),
                    SizedBox(height: 8),
                    _buildDetailRow(
                      'Magasin assigné',
                      _getStoreName(collaborator.magasinId),
                    ),
                    _buildDetailRow(
                      'Magasin actuel',
                      _getStoreName(collaborator.currentMagasinId ?? collaborator.magasinId),
                      isHighlighted: collaborator.currentMagasinId != null &&
                          collaborator.currentMagasinId != collaborator.magasinId,
                    ),
                    if (collaborator.currentMagasinId != null &&
                        collaborator.currentMagasinId != collaborator.magasinId)
                      Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: Text(
                          '⚠️ Le livreur a changé de magasin',
                          style: TextStyle(
                            color: Colors.orange,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // Boutons
              Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Get.back(),
                        child: Text('Fermer'),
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

  Widget _buildDetailRow(String label, String value, {bool isHighlighted = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label: ',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: isHighlighted ? Colors.orange : Colors.black,
                fontWeight: isHighlighted ? FontWeight.bold : FontWeight.normal,
              ),
            ),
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
          'Gestion des Collaborateurs',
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
              Get.to(() => AddCollaboratorScreen());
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
                hintText: 'Rechercher un collaborateur...',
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

            // Filtre par magasin
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.store, color: AppConstant.appMainColor, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Filtrer par magasin:',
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
                        itemCount: _storeList.length,
                        itemBuilder: (context, index) {
                          String store = _storeList[index];
                          bool isSelected = _selectedStore == store;

                          return Container(
                            margin: EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(
                                store == 'Tous' ? 'Tous' : _getStoreName(store),
                                style: TextStyle(
                                  color: isSelected ? Colors.white : AppConstant.appMainColor,
                                  fontSize: 12,
                                ),
                              ),
                              selected: isSelected,
                              onSelected: (selected) {
                                setState(() {
                                  _selectedStore = selected ? store : 'Tous';
                                });
                              },
                              backgroundColor: Colors.white,
                              selectedColor: AppConstant.appMainColor,
                              side: BorderSide(color: AppConstant.appMainColor),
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

            // Liste des collaborateurs
            Expanded(
              child: StreamBuilder<List<CollaboratorModel>>(
                stream: _collaboratorService.getCollaborators(),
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
                          Icon(Icons.people_outline, size: 80, color: Colors.grey),
                          SizedBox(height: 16),
                          Text(
                            'Aucun collaborateur',
                            style: TextStyle(fontSize: 18, color: Colors.grey),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Ajoutez votre premier collaborateur',
                            style: TextStyle(color: Colors.grey),
                          ),
                          SizedBox(height: 20),
                          ElevatedButton(
                            onPressed: () {
                              Get.to(() => AddCollaboratorScreen());
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppConstant.appMainColor,
                            ),
                            child: Text('Ajouter un collaborateur'),
                          ),
                        ],
                      ),
                    );
                  }

                  List<CollaboratorModel> collaborators = snapshot.data!;

                  // Appliquer les filtres
                  String searchText = _searchController.text.toLowerCase();
                  if (searchText.isNotEmpty) {
                    collaborators = collaborators.where((collab) {
                      return collab.nom.toLowerCase().contains(searchText) ||
                          collab.prenom.toLowerCase().contains(searchText) ||
                          collab.email.toLowerCase().contains(searchText);
                    }).toList();
                  }

                  // Filtre par magasin
                  if (_selectedStore != 'Tous') {
                    collaborators = collaborators.where((collab) {
                      // ✅ CORRECTION: Filtrer par currentMagasinId au lieu de magasinId
                      return (collab.currentMagasinId ?? collab.magasinId) == _selectedStore;
                    }).toList();
                  }

                  return ListView.builder(
                    itemCount: collaborators.length,
                    itemBuilder: (context, index) {
                      CollaboratorModel collaborator = collaborators[index];
                      return _buildCollaboratorCard(collaborator);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCollaboratorCard(CollaboratorModel collaborator) {
    final currentStoreId = collaborator.currentMagasinId ?? collaborator.magasinId;
    final hasChangedStore = collaborator.currentMagasinId != null &&
        collaborator.currentMagasinId != collaborator.magasinId;

    return Card(
      elevation: 3,
      margin: EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: collaborator.role == CollaboratorRole.coordinateur
                ? Colors.blue[100]
                : Colors.green[100],
            shape: BoxShape.circle,
          ),
          child: Stack(
            children: [
              Icon(
                collaborator.role == CollaboratorRole.coordinateur
                    ? Icons.manage_accounts
                    : Icons.delivery_dining,
                color: collaborator.role == CollaboratorRole.coordinateur
                    ? Colors.blue
                    : Colors.green,
              ),
              if (!collaborator.isAvailable)
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.orange,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.do_not_disturb,
                      size: 12,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
        ),
        title: Text(
          '${collaborator.prenom} ${collaborator.nom}',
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
                Text(
                  collaborator.roleText,
                  style: TextStyle(
                    color: collaborator.role == CollaboratorRole.coordinateur
                        ? Colors.blue
                        : Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(width: 8),
                if (!collaborator.isAvailable)
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.orange,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'Indisponible',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
            Text(collaborator.email),
            Row(
              children: [
                Icon(Icons.store, size: 12, color: Colors.grey),
                SizedBox(width: 4),
                Expanded(
                  child: Text(
                    'Magasin: ${_getStoreName(currentStoreId)}',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ),
                if (hasChangedStore)
                  Icon(Icons.swap_horiz, size: 12, color: Colors.orange),
              ],
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(Icons.info, color: Colors.blue, size: 20),
              onPressed: () => _showCollaboratorDetails(collaborator),
            ),
            IconButton(
              icon: Icon(Icons.delete, color: Colors.red, size: 20),
              onPressed: () => _showDeleteDialog(collaborator),
            ),
          ],
        ),
        onTap: () => _showCollaboratorDetails(collaborator),
      ),
    );
  }
}
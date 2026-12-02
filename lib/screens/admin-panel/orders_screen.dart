// admin_orders_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../models/order_model.dart';
import '../../../models/store_model.dart';
import '../../../models/collaborateur_model.dart';
import '../../../services/order_service.dart';
import '../../../services/store_service.dart';
import '../../../services/collaborateur_service.dart';
import '../../../utils/app.constant.dart';

class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({Key? key}) : super(key: key);

  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  final OrderService _orderService = OrderService();
  final StoreService _storeService = StoreService();
  final CollaboratorService _collaboratorService = CollaboratorService();

  List<StoreModel> _stores = [];
  Map<String, List<CollaboratorModel>> _availableCoordinators = {};
  Map<String, List<CollaboratorModel>> _availableDelivery = {};
  String _selectedFilter = 'toutes';

  @override
  void initState() {
    super.initState();
    _loadStores();
  }

  void _loadStores() {
    _storeService.getStores().listen((stores) {
      if (mounted) {
        setState(() {
          _stores = stores;
        });

        // Charger les coordinateurs et livreurs pour chaque magasin
        for (var store in stores) {
          _loadCoordinatorsForStore(store.storeId!);
          _loadDeliveryForStore(store.storeId!);
        }
      }
    });
  }

  void _loadCoordinatorsForStore(String storeId) {
    _collaboratorService.getCoordinatorsByStore(storeId).listen((coordinators) {
      if (mounted) {
        setState(() {
          _availableCoordinators[storeId] = coordinators;
        });
      }
    });
  }

  void _loadDeliveryForStore(String storeId) {
    print('🔄 Chargement des livreurs pour le magasin: $storeId');
    // Utiliser la méthode améliorée qui gère les currentMagasinId null
    _collaboratorService.getAvailableDeliveryByStoreEnhanced(storeId).listen((delivery) {
      print('📦 Livreurs trouvés pour $storeId: ${delivery.length}');
      for (var livreur in delivery) {
        print('  - Livreur: ${livreur.prenom} ${livreur.nom} (magasin: ${livreur.currentMagasinId ?? livreur.magasinId})');
      }
      if (mounted) {
        setState(() {
          _availableDelivery[storeId] = delivery;
        });
      }
    });
  }

  void _assignOrderToStore(OrderModel order, String storeId, [String? deliveryId]) async {
    try {
      // Trouver un coordinateur disponible pour ce magasin
      final coordinators = _availableCoordinators[storeId] ?? [];
      String? coordinatorId = coordinators.isNotEmpty ? coordinators.first.id : null;

      if (deliveryId != null) {
        // Assigner à la fois au magasin et au livreur
        await _orderService.assignOrderToStoreAndDeliveryAdmin(
          order.orderId!,
          storeId,
          coordinatorId,
          deliveryId,
        );
      } else {
        // Assigner uniquement au magasin
        await _orderService.assignOrderToStore(
          order.orderId!,
          storeId,
          coordinatorId,
        );
      }

      Get.snackbar(
        'Succès',
        deliveryId != null ? 'Commande assignée au magasin et au livreur' : 'Commande assignée au magasin',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Erreur',
        'Impossible d\'assigner la commande: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  void _showAssignmentDialog(OrderModel order) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(Get.context!).size.height * 0.8,
          ),
          child: StatefulBuilder(
            builder: (context, setState) {
              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Assigner la commande #${order.orderId!.substring(0, 8)}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppConstant.appMainColor,
                      ),
                    ),
                    SizedBox(height: 16),

                    Text('Choisir un magasin:'),
                    SizedBox(height: 8),

                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (_stores.isEmpty)
                              Text('Aucun magasin disponible', style: TextStyle(color: Colors.grey))
                            else
                              ..._stores.map((store) {
                                final coordinators = _availableCoordinators[store.storeId!] ?? [];
                                final delivery = _availableDelivery[store.storeId!] ?? [];

                                return Card(
                                  margin: EdgeInsets.only(bottom: 8),
                                  child: ListTile(
                                    leading: Icon(Icons.store, color: AppConstant.appMainColor),
                                    title: Text(store.storeName),
                                    subtitle: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('${coordinators.length} coordinateur(s) disponible(s)'),
                                        Text('${delivery.length} livreur(s) disponible(s)'),
                                      ],
                                    ),
                                    trailing: ElevatedButton(
                                      onPressed: delivery.isEmpty ? null : () {
                                        Get.back();
                                        _showDeliverySelectionDialog(order, store);
                                      },
                                      child: Text('Choisir'),
                                    ),
                                  ),
                                );
                              }).toList(),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () => Get.back(),
                        child: Text('Annuler'),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  void _showDeliverySelectionDialog(OrderModel order, StoreModel store) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(Get.context!).size.height * 0.8,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sélectionner un livreur pour la commande #${order.orderId!.substring(0, 8)}',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppConstant.appMainColor,
                  ),
                ),
                SizedBox(height: 16),

                Text('Livreurs disponibles:'),
                SizedBox(height: 8),

                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ..._availableDelivery[store.storeId!]!.map((delivery) {
                          return Card(
                            margin: EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: Icon(Icons.person, color: AppConstant.appMainColor),
                              title: Text('${delivery.prenom} ${delivery.nom}'),
                              trailing: ElevatedButton(
                                onPressed: () {
                                  Get.back();
                                  _assignOrderToStore(order, store.storeId!, delivery.id!);
                                },
                                child: Text('Assigner'),
                              ),
                            ),
                          );
                        }).toList(),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Get.back(),
                    child: Text('Annuler'),
                  ),
                ),
              ],
            ),
          ),
        ),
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
          'Gestion des Commandes - Admin',
          style: TextStyle(
            color: AppConstant.appTextColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Filtres de statut
          Container(
            height: 60,
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('Toutes', 'toutes'),
                  SizedBox(width: 8),
                  _buildFilterChip('En attente', 'pending'),
                  SizedBox(width: 8),
                  _buildFilterChip('Confirmées', 'confirmed'),
                  SizedBox(width: 8),
                  _buildFilterChip('En préparation', 'preparing'),
                  SizedBox(width: 8),
                  _buildFilterChip('Attente livreur', 'waiting_courier'),
                  SizedBox(width: 8),
                  _buildFilterChip('Livreur assigné', 'courier_assigned'),
                  SizedBox(width: 8),
                  _buildFilterChip('En livraison', 'on_the_way'),
                  SizedBox(width: 8),
                  _buildFilterChip('Livrées', 'delivered'),
                  SizedBox(width: 8),
                  _buildFilterChip('Annulées', 'cancelled'),
                ],
              ),
            ),
          ),
          
          // Liste des commandes
          Expanded(
            child: StreamBuilder<List<OrderModel>>(
              stream: _selectedFilter == 'toutes' 
                  ? _orderService.getAllOrders()
                  : _orderService.getOrdersByStatus(_selectedFilter),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator(color: AppConstant.appMainColor));
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          'Aucune commande',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                      ],
                    ),
                  );
                }

                List<OrderModel> orders = snapshot.data!;

                return ListView.builder(
                  padding: EdgeInsets.all(16),
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    final order = orders[index];
                    return _buildOrderCard(order);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(OrderModel order) {
    return Card(
      elevation: 3,
      margin: EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Commande #${order.orderId!.substring(0, 8)}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppConstant.appMainColor,
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: order.statusColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    order.statusText,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
            Text('Client: ${order.nom} ${order.prenom}'),
            Text('Total: ${order.totalAmount.toStringAsFixed(2)} €'),
            Text('Articles: ${order.items.length}'),
            SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _showAssignmentDialog(order),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConstant.appMainColor,
                ),
                child: Text('Assigner à un magasin'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    return ChoiceChip(
      label: Text(label),
      selected: _selectedFilter == value,
      onSelected: (selected) {
        setState(() {
          _selectedFilter = selected ? value : 'toutes';
        });
      },
      selectedColor: AppConstant.appMainColor,
      labelStyle: TextStyle(
        color: _selectedFilter == value ? Colors.white : AppConstant.appMainColor,
      ),
    );
  }
}
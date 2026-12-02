import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../utils/app.constant.dart';
import '../auth_ui/splash_green.dart';
import '../../../models/store_model.dart';
import '../../../models/collaborateur_model.dart';
import '../../../models/order_model.dart';
import '../../../services/store_service.dart';
import '../../../services/collaborateur_service.dart';
import '../../../services/order_service.dart';

class DeliveryScreen extends StatefulWidget {
  const DeliveryScreen({Key? key}) : super(key: key);

  @override
  State<DeliveryScreen> createState() => _DeliveryScreenState();
}

class _DeliveryScreenState extends State<DeliveryScreen> with SingleTickerProviderStateMixin {
  final StoreService _storeService = StoreService();
  final CollaboratorService _collaboratorService = CollaboratorService();
  final OrderService _orderService = OrderService();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  List<StoreModel> _stores = [];
  CollaboratorModel? _currentCollaborator;
  bool _isLoading = true;
  String? _selectedStoreId;

  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  void _loadData() async {
    try {
      // Charger les magasins
      _storeService.getStores().listen((stores) {
        if (mounted) {
          setState(() {
            _stores = stores;
          });
        }
      });

      // Charger les infos du collaborateur
      final user = _auth.currentUser;
      if (user != null) {
        final collaborator = await _collaboratorService.getCollaboratorByUserId(user.uid);
        if (mounted) {
          setState(() {
            _currentCollaborator = collaborator;
            _selectedStoreId = collaborator?.currentMagasinId ?? collaborator?.magasinId;
            _isLoading = false;
          });
        }
      } else {
        setState(() { _isLoading = false; });
      }
    } catch (e) {
      print('Erreur chargement données: $e');
      setState(() { _isLoading = false; });
    }
  }

  void _updateAvailability(bool isAvailable) async {
    try {
      final user = _auth.currentUser;
      if (user != null && _currentCollaborator != null && _currentCollaborator!.id != null) {
        await _collaboratorService.updateAvailability(
            _currentCollaborator!.id!,
            isAvailable
        );

        setState(() {
          _currentCollaborator = _currentCollaborator!.copyWith(
              isAvailable: isAvailable
          );
        });

        Get.snackbar(
          'Succès',
          isAvailable ? 'Vous êtes maintenant disponible' : 'Vous êtes maintenant indisponible',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Erreur',
        'Impossible de mettre à jour la disponibilité: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  void _updateStore(String? newStoreId) async {
    if (newStoreId == null) return;

    try {
      final user = _auth.currentUser;
      if (user != null && _currentCollaborator != null && _currentCollaborator!.id != null) {
        await _collaboratorService.updateCurrentStore(
            _currentCollaborator!.id!,
            newStoreId
        );

        setState(() {
          _selectedStoreId = newStoreId;
          _currentCollaborator = _currentCollaborator!.copyWith(
              currentMagasinId: newStoreId
          );
        });

        final store = _stores.firstWhere(
              (s) => s.storeId == newStoreId,
          orElse: () => StoreModel(
            storeName: 'Magasin inconnu',
            storeAddress: '',
            storePhone: '',
            storeEmail: '',
            storeImages: [],
            storeDescription: '',
          ),
        );

        Get.snackbar(
          'Succès',
          'Magasin changé: ${store.storeName}',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Erreur',
        'Impossible de changer de magasin: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  void _updateOrderStatus(String orderId, String newStatus) async {
    try {
      await _orderService.updateOrderStatus(
          orderId,
          newStatus,
          _currentCollaborator?.id,
          'livreur'
      );

      Get.snackbar(
        'Succès',
        'Statut mis à jour: ${_getStatusText(newStatus)}',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Erreur',
        'Impossible de mettre à jour: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'preparing': return '🟠 3. En préparation (Preparing / In progress)';
      case 'waiting_courier': return '🔵 4. En attente de livreur (Waiting for courier / Assigning driver)';
      case 'courier_assigned': return '🔵 5. Livreur assigné (Courier assigned)';
      case 'pickup_in_progress': return '🟣 6. Récupération en cours (Pickup in progress)';
      case 'picked_up': return '🟣 7. Commande récupérée (Picked up)';
      case 'on_the_way': return '🚚 8. En livraison (On the way / Out for delivery)';
      case 'delivered': return '🟢 9. Livrée (Delivered)';
      case 'cancelled': return '🔴 10. Annulée (Canceled)';
      default: return status;
    }
  }

  List<String> _getAllowedStatuses(String currentStatus) {
    switch (currentStatus) {
      case 'courier_assigned': return ['pickup_in_progress', 'cancelled'];
      case 'pickup_in_progress': return ['picked_up', 'cancelled'];
      case 'picked_up': return ['on_the_way', 'cancelled'];
      case 'on_the_way': return ['delivered', 'cancelled'];
      default: return [];
    }
  }

  Icon _getStatusIcon(String status) {
    switch (status) {
      case 'courier_assigned':
        return Icon(Icons.person, size: 16);
      case 'pickup_in_progress':
        return Icon(Icons.shopping_bag, size: 16);
      case 'picked_up':
        return Icon(Icons.check_circle, size: 16);
      case 'on_the_way':
        return Icon(Icons.delivery_dining, size: 16);
      case 'delivered':
        return Icon(Icons.home, size: 16);
      case 'cancelled':
        return Icon(Icons.cancel, size: 16);
      default:
        return Icon(Icons.help, size: 16);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppConstant.appMainColor,
        title: Text(
          'Espace Livreur',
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
        bottom: _currentCollaborator != null
            ? TabBar(
          controller: _tabController,
          labelColor: AppConstant.appTextColor,
          unselectedLabelColor: Colors.white70,
          indicatorColor: AppConstant.appTextColor,
          tabs: [
            Tab(icon: Icon(Icons.person), text: 'Mon Profil'),
            Tab(icon: Icon(Icons.delivery_dining), text: 'Mes Livraisons'),
          ],
        )
            : null,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: AppConstant.appMainColor))
          : _currentCollaborator == null
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 60, color: Colors.red),
            SizedBox(height: 16),
            Text(
              'Profil non trouvé',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            SizedBox(height: 8),
            Text(
              'Contactez l\'administrateur',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      )
          : TabBarView(
        controller: _tabController,
        children: [
          // ONGLET 1: PROFIL
          _buildProfileTab(),

          // ONGLET 2: LIVRAISONS
          _buildDeliveriesTab(),
        ],
      ),
    );
  }

  Widget _buildProfileTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Carte d'information
          Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(Icons.person, color: AppConstant.appMainColor),
                      SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${_currentCollaborator!.prenom} ${_currentCollaborator!.nom}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                color: AppConstant.appMainColor,
                              ),
                            ),
                            Text(
                              'Livreur',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: _currentCollaborator!.isAvailable
                              ? Colors.green
                              : Colors.orange,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _currentCollaborator!.isAvailable
                              ? 'Disponible'
                              : 'Indisponible',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 20),

          // Section Disponibilité
          Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Statut de disponibilité',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: AppConstant.appMainColor,
                    ),
                  ),
                  SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => _updateAvailability(true),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _currentCollaborator!.isAvailable
                                ? Colors.green
                                : Colors.grey,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: Text('Disponible'),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => _updateAvailability(false),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: !_currentCollaborator!.isAvailable
                                ? Colors.orange
                                : Colors.grey,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: Text('Indisponible'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 20),

          // Section Choix du magasin
          Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Magasin actuel',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: AppConstant.appMainColor,
                    ),
                  ),
                  SizedBox(height: 12),

                  if (_stores.isNotEmpty) ...[
                    DropdownButtonFormField<String>(
                      value: _selectedStoreId,
                      items: _stores.map((store) {
                        return DropdownMenuItem(
                          value: store.storeId,
                          child: Text(store.storeName),
                        );
                      }).toList(),
                      onChanged: _updateStore,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: 'Choisir un magasin',
                      ),
                    ),

                    SizedBox(height: 8),
                    Text(
                      'Vous pouvez changer de magasin à tout moment',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                  ] else ...[
                    Text(
                      'Aucun magasin disponible',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ],
              ),
            ),
          ),
          SizedBox(height: 20),

          // Section Informations
          Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Informations',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: AppConstant.appMainColor,
                    ),
                  ),
                  SizedBox(height: 12),
                  _buildInfoRow('Magasin assigné', _getAssignedStoreName()),
                  _buildInfoRow('Magasin actuel', _getCurrentStoreName()),
                  _buildInfoRow('Email', _currentCollaborator!.email),
                  _buildInfoRow('Âge', '${_currentCollaborator!.age} ans'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeliveriesTab() {
    return StreamBuilder<List<OrderModel>>(
      stream: _orderService.getOrdersByDeliveryWithoutFilter(_currentCollaborator!.id!),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator(color: AppConstant.appMainColor));
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.delivery_dining, size: 80, color: Colors.grey),
                SizedBox(height: 16),
                Text(
                  'Aucune livraison assignée',
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
                SizedBox(height: 8),
                Text(
                  'Les commandes vous seront assignées par le coordinateur',
                  style: TextStyle(color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 20),
                if (!_currentCollaborator!.isAvailable)
                  ElevatedButton(
                    onPressed: () => _updateAvailability(true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppConstant.appMainColor,
                    ),
                    child: Text('Se mettre disponible'),
                  ),
              ],
            ),
          );
        }

        final orders = snapshot.data!;

        return ListView.builder(
          padding: EdgeInsets.all(16),
          itemCount: orders.length,
          itemBuilder: (context, index) {
            final order = orders[index];
            return _buildOrderCard(order);
          },
        );
      },
    );
  }

  Widget _buildOrderCard(OrderModel order) {
    final allowedStatuses = _getAllowedStatuses(order.status);

    return Card(
      elevation: 3,
      margin: EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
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
                    color: order.statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: order.statusColor.withOpacity(0.3)),
                  ),
                  child: Text(
                    order.statusText,
                    style: TextStyle(
                      color: order.statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),

            // Infos client et livraison
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '👤 Client: ${order.nom} ${order.prenom}',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                SizedBox(height: 4),
                Text(
                  '📞 ${order.telephone}',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
                Text(
                  '📍 ${order.adresse}',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
                SizedBox(height: 4),
                Text(
                  '💰 Total: ${order.totalAmount.toStringAsFixed(2)} €',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                Text(
                  '📦 Articles: ${order.items.length}',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),

            SizedBox(height: 12),

            // Description du statut actuel
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: order.statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: order.statusColor.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Statut actuel:',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey[600]),
                  ),
                  SizedBox(height: 4),
                  Text(
                    order.statusDescription,
                    style: TextStyle(fontSize: 12, color: order.statusColor),
                  ),
                ],
              ),
            ),

            SizedBox(height: 12),

            // Articles
            Text('Articles:', style: TextStyle(fontWeight: FontWeight.bold)),
            ...order.items.map((item) => Padding(
              padding: EdgeInsets.only(left: 8, top: 2),
              child: Text('• ${item.productName} x${item.quantity}'),
            )),

            SizedBox(height: 12),

            // Actions disponibles selon le statut
            if (allowedStatuses.isNotEmpty) ...[
              Text(
                'Actions disponibles:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: allowedStatuses.map((status) {
                  Color buttonColor = AppConstant.appMainColor;
                  if (status == 'cancelled') buttonColor = Colors.red;
                  if (status == 'delivered') buttonColor = Colors.green;
                  if (status == 'on_the_way') buttonColor = Colors.deepPurple;

                  return ElevatedButton.icon(
                    onPressed: () => _updateOrderStatus(order.orderId!, status),
                    icon: _getStatusIcon(status),
                    label: Text(
                      _getStatusText(status),
                      style: TextStyle(fontSize: 12),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: buttonColor,
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                  );
                }).toList(),
              ),
            ],

            // Instructions spécifiques selon le statut
            if (order.status == 'courier_assigned') ...[
              SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '📋 Instructions:',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.blue),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '• Rendez-vous au magasin pour récupérer cette commande\n• Vérifiez tous les articles avant de partir\n• Confirmez la récupération une fois terminé',
                      style: TextStyle(fontSize: 11, color: Colors.blue[800]),
                    ),
                  ],
                ),
              ),
            ],

            if (order.status == 'picked_up') ...[
              SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.deepPurple.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.deepPurple.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '🚗 Instructions:',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.deepPurple),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '• Vous avez récupéré la commande\n• Mettez-vous en route vers le client\n• Appelez le client si nécessaire\n• Confirmez "En livraison" une fois en route',
                      style: TextStyle(fontSize: 11, color: Colors.deepPurple[800]),
                    ),
                  ],
                ),
              ),
            ],

            if (order.status == 'on_the_way') ...[
              SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '🎯 Instructions:',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.green),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '• Vous êtes en route de livraison\n• Contactez le client à l\'arrivée\n• Confirmez la livraison une fois remise\n• Demandez une signature ou confirmation si nécessaire',
                      style: TextStyle(fontSize: 11, color: Colors.green[800]),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  String _getAssignedStoreName() {
    final store = _stores.firstWhere(
          (s) => s.storeId == _currentCollaborator!.magasinId,
      orElse: () => StoreModel(
        storeName: 'Magasin inconnu',
        storeAddress: '',
        storePhone: '',
        storeEmail: '',
        storeImages: [],
        storeDescription: '',
      ),
    );
    return store.storeName;
  }

  String _getCurrentStoreName() {
    final storeId = _currentCollaborator!.currentMagasinId ?? _currentCollaborator!.magasinId;
    final store = _stores.firstWhere(
          (s) => s.storeId == storeId,
      orElse: () => StoreModel(
        storeName: 'Magasin inconnu',
        storeAddress: '',
        storePhone: '',
        storeEmail: '',
        storeImages: [],
        storeDescription: '',
      ),
    );
    return store.storeName;
  }
}
// coordinator_orders_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../models/order_model.dart';
import '../../../models/collaborateur_model.dart';
import '../../../services/order_service.dart';
import '../../../services/collaborateur_service.dart';
import '../../../utils/app.constant.dart';

class CoordinatorOrdersScreen extends StatefulWidget {
  const CoordinatorOrdersScreen({Key? key}) : super(key: key);

  @override
  State<CoordinatorOrdersScreen> createState() => _CoordinatorOrdersScreenState();
}

class _CoordinatorOrdersScreenState extends State<CoordinatorOrdersScreen> {
  final OrderService _orderService = OrderService();
  final CollaboratorService _collaboratorService = CollaboratorService();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollaboratorModel? _currentCoordinator;
  List<CollaboratorModel> _availableDelivery = [];

  @override
  void initState() {
    super.initState();
    _loadCoordinatorData();
  }

  void _loadCoordinatorData() async {
    final user = _auth.currentUser;
    if (user != null) {
      final coordinator = await _collaboratorService.getCollaboratorByUserId(user.uid);
      if (mounted) {
        setState(() {
          _currentCoordinator = coordinator;
        });

        if (coordinator != null) {
          _loadAvailableDelivery(coordinator.magasinId);
        }
      }
    }
  }

  void _loadAvailableDelivery(String storeId) {
    _collaboratorService.getAvailableDeliveryByStore(storeId).listen((delivery) {
      if (mounted) {
        setState(() {
          _availableDelivery = delivery;
        });
      }
    });
  }

  void _updateOrderStatus(String orderId, String newStatus) async {
    try {
      await _orderService.updateOrderStatus(
          orderId,
          newStatus,
          _currentCoordinator?.id,
          'coordinateur'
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

  void _assignToDelivery(String orderId, String deliveryId) async {
    try {
      await _orderService.assignOrderToDelivery(
        orderId,
        deliveryId,
        _currentCoordinator?.id,
      );

      Get.snackbar(
        'Succès',
        'Livreur assigné à la commande',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Erreur',
        'Impossible d\'assigner le livreur: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'confirmed': return '🟢 Commande confirmée';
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
      case 'confirmed': return ['preparing', 'cancelled'];
      case 'preparing': return ['waiting_courier', 'cancelled'];
      case 'waiting_courier': return ['courier_assigned', 'cancelled'];
      case 'courier_assigned': return ['pickup_in_progress', 'cancelled'];
      case 'pickup_in_progress': return ['picked_up', 'cancelled'];
      case 'picked_up': return ['on_the_way']; // Passer au livreur
      default: return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_currentCoordinator == null) {
      return Center(child: CircularProgressIndicator(color: AppConstant.appMainColor));
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppConstant.appMainColor,
        title: Text(
          'Commandes - Coordinateur',
          style: TextStyle(
            color: AppConstant.appTextColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: StreamBuilder<List<OrderModel>>(
        stream: _orderService.getOrdersByCoordinator(_currentCoordinator!.magasinId),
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
                    'Aucune commande assignée',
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

            // Infos client
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Client: ${order.nom} ${order.prenom}', style: TextStyle(fontWeight: FontWeight.w500)),
                SizedBox(height: 4),
                Text('📞 ${order.telephone}', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                Text('📍 ${order.adresse}', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                SizedBox(height: 4),
                Text('💰 Total: ${order.totalAmount.toStringAsFixed(2)} €', style: TextStyle(fontWeight: FontWeight.w500)),
                Text('📦 Articles: ${order.items.length}', style: TextStyle(color: Colors.grey[600])),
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

            // Assignation livreur
            if (order.status == 'waiting_courier') ...[
              Text('Assigner un livreur:', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),

              if (_availableDelivery.isEmpty)
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '⚠️ Aucun livreur disponible',
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Livreurs disponibles (${_availableDelivery.length}):',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                    SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _availableDelivery.map((delivery) {
                        return Card(
                          child: InkWell(
                            onTap: () => _assignToDelivery(order.orderId!, delivery.id!),
                            borderRadius: BorderRadius.circular(8),
                            child: Padding(
                              padding: EdgeInsets.all(8),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  CircleAvatar(
                                    radius: 16,
                                    backgroundColor: AppConstant.appMainColor,
                                    child: Text(
                                      '${delivery.prenom[0]}${delivery.nom[0]}',
                                      style: TextStyle(color: Colors.white, fontSize: 12),
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${delivery.prenom} ${delivery.nom}',
                                        style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12),
                                      ),
                                      Text(
                                        delivery.isAvailable == true ? '✅ Disponible' : '❌ Indisponible',
                                        style: TextStyle(fontSize: 10, color: delivery.isAvailable == true ? Colors.green : Colors.red),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              SizedBox(height: 12),
            ],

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
                  Color buttonColor = status == 'cancelled' ? Colors.red : AppConstant.appMainColor;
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
          ],
        ),
      ),
    );
  }

  Widget _getStatusIcon(String status) {
    switch (status) {
      case 'confirmed': return Icon(Icons.check_circle, color: Colors.white);
      case 'preparing': return Icon(Icons.timer, color: Colors.white);
      case 'waiting_courier': return Icon(Icons.access_time, color: Colors.white);
      case 'courier_assigned': return Icon(Icons.person_pin, color: Colors.white);
      case 'pickup_in_progress': return Icon(Icons.directions_run, color: Colors.white);
      case 'picked_up': return Icon(Icons.check_circle, color: Colors.white);
      case 'on_the_way': return Icon(Icons.directions_car, color: Colors.white);
      case 'cancelled': return Icon(Icons.cancel, color: Colors.white);
      default: return Icon(Icons.question_mark, color: Colors.white);
    }
  }
}
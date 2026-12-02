// coordinator_delivery_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../models/collaborateur_model.dart';
import '../../../services/collaborateur_service.dart';
import '../../../utils/app.constant.dart';

class CoordinatorDeliveryScreen extends StatefulWidget {
  const CoordinatorDeliveryScreen({Key? key}) : super(key: key);

  @override
  State<CoordinatorDeliveryScreen> createState() => _CoordinatorDeliveryScreenState();
}

class _CoordinatorDeliveryScreenState extends State<CoordinatorDeliveryScreen> {
  final CollaboratorService _collaboratorService = CollaboratorService();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollaboratorModel? _currentCoordinator;
  List<CollaboratorModel> _allDelivery = [];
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
          _loadDeliveryData(coordinator.magasinId);
        }
      }
    }
  }

  void _loadDeliveryData(String storeId) {
    // Tous les livreurs du magasin
    _collaboratorService.getCollaboratorsByStore(storeId).listen((delivery) {
      if (mounted) {
        setState(() {
          _allDelivery = delivery.where((d) => d.role.toString().contains('livreur')).toList();
        });
      }
    });

    // Livreurs disponibles
    _collaboratorService.getAvailableDeliveryByStore(storeId).listen((delivery) {
      if (mounted) {
        setState(() {
          _availableDelivery = delivery;
        });
      }
    });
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
          'Gestion des Livreurs',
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
          // Statistiques
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                _buildStatCard('Total', _allDelivery.length.toString(), Colors.blue),
                SizedBox(width: 12),
                _buildStatCard('Disponibles', _availableDelivery.length.toString(), Colors.green),
                SizedBox(width: 12),
                _buildStatCard('Indisponibles', (_allDelivery.length - _availableDelivery.length).toString(), Colors.orange),
              ],
            ),
          ),

          // Liste des livreurs
          Expanded(
            child: _allDelivery.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.delivery_dining, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'Aucun livreur dans ce magasin',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            )
                : ListView.builder(
              padding: EdgeInsets.all(16),
              itemCount: _allDelivery.length,
              itemBuilder: (context, index) {
                final delivery = _allDelivery[index];
                final isAvailable = _availableDelivery.any((d) => d.id == delivery.id);

                return _buildDeliveryCard(delivery, isAvailable);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Expanded(
      child: Card(
        color: color.withOpacity(0.1),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              SizedBox(height: 4),
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDeliveryCard(CollaboratorModel delivery, bool isAvailable) {
    return Card(
      elevation: 3,
      margin: EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isAvailable ? Colors.green : Colors.orange,
          child: Icon(
            Icons.delivery_dining,
            color: Colors.white,
            size: 20,
          ),
        ),
        title: Text(
          '${delivery.prenom} ${delivery.nom}',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppConstant.appMainColor,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(delivery.email),
            Row(
              children: [
                Icon(Icons.cake, size: 12, color: Colors.grey),
                SizedBox(width: 4),
                Text('${delivery.age} ans', style: TextStyle(fontSize: 12)),
              ],
            ),
          ],
        ),
        trailing: Container(
          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: isAvailable ? Colors.green : Colors.orange,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            isAvailable ? 'Disponible' : 'Indisponible',
            style: TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
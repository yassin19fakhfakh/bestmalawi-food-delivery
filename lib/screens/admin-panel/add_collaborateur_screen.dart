import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/collaborateur_model.dart';
import '../../../models/store_model.dart';
import '../../services/collaborateur_service.dart';
import '../../../services/store_service.dart';
import '../../../utils/app.constant.dart';
import 'collaborateurs_screen.dart';

class AddCollaboratorScreen extends StatefulWidget {
  const AddCollaboratorScreen({Key? key}) : super(key: key);

  @override
  State<AddCollaboratorScreen> createState() => _AddCollaboratorScreenState();
}

class _AddCollaboratorScreenState extends State<AddCollaboratorScreen> {
  final _formKey = GlobalKey<FormState>();
  final CollaboratorService _collaboratorService = CollaboratorService();
  final StoreService _storeService = StoreService();

  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _prenomController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLoading = false;
  List<StoreModel> _stores = [];
  String? _selectedStoreId;
  CollaboratorRole _selectedRole = CollaboratorRole.livreur;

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
          if (stores.isNotEmpty && _selectedStoreId == null) {
            _selectedStoreId = stores.first.storeId;
          }
        });
      }
    });
  }

  Future<void> _addCollaborator() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedStoreId == null) {
        Get.snackbar('Erreur', 'Veuillez sélectionner un magasin');
        return;
      }

      setState(() { _isLoading = true; });

      try {
        // Vérifier si l'email existe déjà dans collaborators
        final existingCollaborator = await _collaboratorService.getCollaboratorByEmail(_emailController.text.trim());
        if (existingCollaborator != null) {
          Get.snackbar('Erreur', 'Un collaborateur avec cet email existe déjà');
          setState(() { _isLoading = false; });
          return;
        }

        // Vérifier coordinateur unique par magasin
        if (_selectedRole == CollaboratorRole.coordinateur) {
          final hasCoordinator = await _collaboratorService.hasCoordinatorForStore(_selectedStoreId!);
          if (hasCoordinator) {
            Get.snackbar('Attention', 'Un coordinateur existe déjà pour ce magasin');
            setState(() { _isLoading = false; });
            return;
          }
        }

        // Créer le modèle collaborateur
        final collaborator = CollaboratorModel(
          nom: _nomController.text.trim(),
          prenom: _prenomController.text.trim(),
          age: int.parse(_ageController.text.trim()),
          email: _emailController.text.trim(),
          magasinId: _selectedStoreId!,
          role: _selectedRole,
        );

        print('🟡 Tentative création collaborateur...');

        // Appeler le service
        await _collaboratorService.addCollaborator(collaborator, _passwordController.text.trim());

        Get.snackbar(
          '✅ Succès',
          'Collaborateur ajouté avec succès!\nEmail: ${collaborator.email}',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: Duration(seconds: 3),
        );

        // ✅ CORRECTION: Redirection vers la gestion des collaborateurs
        // Attendre un peu pour que le snackbar soit visible
        await Future.delayed(Duration(milliseconds: 1500));

        // Rediriger vers l'écran de gestion des collaborateurs
        Get.until((route) => route.isFirst); // Retour à la racine
        Get.to(() => CollaboratorsScreen()); // Puis navigation normale

      } catch (e) {
        print('❌ Erreur dans l\'écran: $e');
        Get.snackbar(
          '❌ Erreur',
          'Erreur lors de l\'ajout: $e',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      } finally {
        setState(() { _isLoading = false; });
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppConstant.appMainColor,
        title: Text(
          'Ajouter un Collaborateur',
          style: TextStyle(
            color: AppConstant.appTextColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: _isLoading
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: AppConstant.appMainColor),
            SizedBox(height: 20),
            Text(
              'Ajout du collaborateur...',
              style: TextStyle(
                color: AppConstant.appMainColor,
                fontSize: 16,
              ),
            ),
          ],
        ),
      )
          : SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Informations personnelles
              Card(
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Informations personnelles',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppConstant.appMainColor,
                        ),
                      ),
                      SizedBox(height: 16),

                      // Nom et Prénom
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _nomController,
                              decoration: InputDecoration(
                                labelText: 'Nom *',
                                border: OutlineInputBorder(),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Veuillez entrer le nom';
                                }
                                return null;
                              },
                            ),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              controller: _prenomController,
                              decoration: InputDecoration(
                                labelText: 'Prénom *',
                                border: OutlineInputBorder(),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Veuillez entrer le prénom';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16),

                      // Âge
                      TextFormField(
                        controller: _ageController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Âge *',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Veuillez entrer l\'âge';
                          }
                          if (int.tryParse(value) == null) {
                            return 'Veuillez entrer un âge valide';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 20),

              // Rôle et Magasin
              Card(
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Affectation',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppConstant.appMainColor,
                        ),
                      ),
                      SizedBox(height: 16),

                      // Rôle
                      Text('Rôle:'),
                      Row(
                        children: [
                          Expanded(
                            child: RadioListTile<CollaboratorRole>(
                              title: Text('Livreur'),
                              value: CollaboratorRole.livreur,
                              groupValue: _selectedRole,
                              onChanged: (value) {
                                setState(() {
                                  _selectedRole = value!;
                                });
                              },
                            ),
                          ),
                          Expanded(
                            child: RadioListTile<CollaboratorRole>(
                              title: Text('Coordinateur'),
                              value: CollaboratorRole.coordinateur,
                              groupValue: _selectedRole,
                              onChanged: (value) {
                                setState(() {
                                  _selectedRole = value!;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16),

                      // Magasin
                      Text('Magasin:'),
                      DropdownButtonFormField<String>(
                        value: _selectedStoreId,
                        items: _stores.map((store) {
                          return DropdownMenuItem(
                            value: store.storeId,
                            child: Text(store.storeName),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedStoreId = value;
                          });
                        },
                        decoration: InputDecoration(
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null) {
                            return 'Veuillez sélectionner un magasin';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 20),

              // Informations de connexion
              Card(
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Informations de connexion',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppConstant.appMainColor,
                        ),
                      ),
                      SizedBox(height: 16),

                      // Email
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          labelText: 'Email *',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Veuillez entrer l\'email';
                          }
                          if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                            return 'Veuillez entrer un email valide';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 16),

                      // Mot de passe
                      TextFormField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: 'Mot de passe *',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Veuillez entrer un mot de passe';
                          }
                          if (value.length < 6) {
                            return 'Le mot de passe doit contenir au moins 6 caractères';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 30),

              // Bouton d'ajout
              Container(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _addCollaborator,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppConstant.appMainColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Ajouter le collaborateur',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
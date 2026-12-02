import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:projet_bestmalawi/screens/admin-panel/stores_screen.dart';
import 'dart:io';
import 'dart:convert';
import '../../../models/store_model.dart';
import '../../../services/store_service.dart';
import '../../../utils/app.constant.dart';

class AddEditStoreScreen extends StatefulWidget {
  final StoreModel? store;

  const AddEditStoreScreen({Key? key, this.store}) : super(key: key);

  @override
  State<AddEditStoreScreen> createState() => _AddEditStoreScreenState();
}

class _AddEditStoreScreenState extends State<AddEditStoreScreen> {
  final _formKey = GlobalKey<FormState>();
  final StoreService _storeService = StoreService();
  final ImagePicker _imagePicker = ImagePicker();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  bool _isLoading = false;
  List<String> _storeImages = [];
  List<File> _selectedImages = [];

  static Future<String> imageToBase64(File imageFile) async {
    try {
      List<int> imageBytes = await imageFile.readAsBytes();
      String base64Image = base64Encode(imageBytes);
      return 'data:image/jpeg;base64,$base64Image';
    } catch (e) {
      throw 'Erreur conversion image: $e';
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.store != null) {
      _nameController.text = widget.store!.storeName;
      _addressController.text = widget.store!.storeAddress;
      _phoneController.text = widget.store!.storePhone;
      _emailController.text = widget.store!.storeEmail;
      _descriptionController.text = widget.store!.storeDescription;
      _storeImages = widget.store!.storeImages;
    }
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 60,
        maxWidth: 800,
      );

      if (image != null) {
        _processSelectedImage(File(image.path));
      }
    } catch (e) {
      Get.snackbar(
        'Erreur',
        'Impossible de sélectionner l\'image: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> _processSelectedImage(File imageFile) async {
    setState(() {
      _isLoading = true;
    });

    try {
      String base64Image = await imageToBase64(imageFile);
      setState(() {
        _selectedImages.add(imageFile);
        _storeImages.add(base64Image);
      });
    } catch (e) {
      Get.snackbar(
        'Erreur',
        'Erreur de conversion: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _removeImage(int index) {
    setState(() {
      _storeImages.removeAt(index);
      if (index < _selectedImages.length) {
        _selectedImages.removeAt(index);
      }
    });
  }

  Future<void> _saveStore() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        StoreModel store = StoreModel(
          storeId: widget.store?.storeId,
          storeName: _nameController.text.trim(),
          storeAddress: _addressController.text.trim(),
          storePhone: _phoneController.text.trim(),
          storeEmail: _emailController.text.trim(),
          storeImages: _storeImages,
          storeDescription: _descriptionController.text.trim(),
        );

        if (widget.store == null) {
          await _storeService.addStore(store);
          Get.snackbar(
            'Succès',
            'Magasin ajouté avec succès',
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );

          // REDIRECTION VERS LA GESTION DES MAGASINS APRÈS AJOUT
          Get.off(() => StoresScreen());

        } else {
          await _storeService.updateStore(widget.store!.storeId!, store);
          Get.snackbar(
            'Succès',
            'Magasin modifié avec succès',
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );

          // REDIRECTION VERS LA GESTION DES MAGASINS APRÈS MODIFICATION
          Get.off(() => StoresScreen());
        }

      } catch (e) {
        Get.snackbar(
          'Erreur',
          'Erreur: $e',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      } finally {
        setState(() {
          _isLoading = false;
        });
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
          widget.store == null ? 'Ajouter un magasin' : 'Modifier le magasin',
          style: TextStyle(
            color: AppConstant.appTextColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppConstant.appTextColor),
          onPressed: () => Get.back(),
        ),
      ),
      body: _isLoading
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: AppConstant.appMainColor),
            SizedBox(height: 20),
            Text(
              widget.store == null ? 'Ajout du magasin...' : 'Modification du magasin...',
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
              // Section Images
              _buildImageSection(),
              SizedBox(height: 20),

              // Informations du magasin
              _buildStoreInfoSection(),
              SizedBox(height: 30),

              // Bouton sauvegarder
              _buildSaveButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageSection() {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.photo_library, color: AppConstant.appMainColor),
                SizedBox(width: 8),
                Text(
                  'Images du magasin',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppConstant.appMainColor,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),

            ElevatedButton.icon(
              icon: Icon(Icons.add_photo_alternate),
              label: Text('Ajouter des images'),
              onPressed: _pickImage,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppConstant.appMainColor,
                foregroundColor: Colors.white,
              ),
            ),
            SizedBox(height: 16),

            if (_storeImages.isNotEmpty) ...[
              Text(
                'Images sélectionnées (${_storeImages.length})',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 12),
              Container(
                height: 100,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _storeImages.length,
                  itemBuilder: (context, index) {
                    return Container(
                      width: 100,
                      margin: EdgeInsets.only(right: 12),
                      child: Stack(
                        children: [
                          Image.memory(
                            base64Decode(_storeImages[index].split(',').last),
                            fit: BoxFit.cover,
                          ),
                          Positioned(
                            top: 4,
                            right: 4,
                            child: GestureDetector(
                              onTap: () => _removeImage(index),
                              child: CircleAvatar(
                                radius: 12,
                                backgroundColor: Colors.red,
                                child: Icon(Icons.close, size: 14, color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStoreInfoSection() {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Informations du magasin',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppConstant.appMainColor,
              ),
            ),
            SizedBox(height: 16),

            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Nom du magasin *',
                border: OutlineInputBorder(),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: AppConstant.appMainColor),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Veuillez entrer le nom du magasin';
                }
                return null;
              },
            ),
            SizedBox(height: 16),

            TextFormField(
              controller: _addressController,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: 'Adresse complète *',
                border: OutlineInputBorder(),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: AppConstant.appMainColor),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Veuillez entrer l\'adresse';
                }
                return null;
              },
            ),
            SizedBox(height: 16),

            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: 'Téléphone *',
                border: OutlineInputBorder(),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: AppConstant.appMainColor),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Veuillez entrer le téléphone';
                }
                // Vérifier que le numéro ne commence pas par un signe négatif
                if (value.startsWith('-')) {
                  return 'Le numéro de téléphone ne peut pas être négatif';
                }
                // Vérifier que le numéro ne contient que des chiffres (avec espaces, +, (), - autorisés)
                if (!RegExp(r'^[0-9\s\+\(\)-]+$').hasMatch(value)) {
                  return 'Veuillez entrer un numéro de téléphone valide';
                }
                return null;
              },
            ),
            SizedBox(height: 16),

            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: 'Email *',
                border: OutlineInputBorder(),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: AppConstant.appMainColor),
                ),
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

            TextFormField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: AppConstant.appMainColor),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    return Container(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _saveStore,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppConstant.appMainColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: _isLoading
            ? CircularProgressIndicator(color: Colors.white)
            : Text(
          widget.store == null ? 'Ajouter le magasin' : 'Modifier le magasin',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}
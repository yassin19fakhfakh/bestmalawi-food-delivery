import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:projet_bestmalawi/screens/admin-panel/products_screen.dart';
import 'dart:io';
import 'dart:convert';
import '../../../models/product_model.dart';
import '../../../services/product_service.dart';
import '../../../utils/app.constant.dart';
import '../../../models/category_model.dart'; // Ajouter cette ligne
import '../../../services/category_service.dart';
import 'categories_screen.dart'; // Ajouter cette ligne

class AddEditProductScreen extends StatefulWidget {
  final ProductModel? product;

  const AddEditProductScreen({Key? key, this.product}) : super(key: key);

  @override
  State<AddEditProductScreen> createState() => _AddEditProductScreenState();
}

class _AddEditProductScreenState extends State<AddEditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final ProductService _productService = ProductService();
  final ImagePicker _imagePicker = ImagePicker();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _categoryController = TextEditingController();

  bool _isLoading = false;
  List<String> _productImages = [];
  List<File> _selectedImages = [];

  // Service d'images Base64 intégré directement
  static Future<String> imageToBase64(File imageFile) async {
    try {
      List<int> imageBytes = await imageFile.readAsBytes();
      String base64Image = base64Encode(imageBytes);
      return 'data:image/jpeg;base64,$base64Image';
    } catch (e) {
      throw 'Erreur conversion image: $e';
    }
  }

  static Widget base64ToImage(String base64String) {
    try {
      return Image.memory(
        base64Decode(base64String.split(',').last),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Icon(Icons.error, color: Colors.red);
        },
      );
    } catch (e) {
      return Icon(Icons.broken_image, color: Colors.red);
    }
  }

  static bool isBase64(String imageString) {
    return imageString.startsWith('data:image');
  }

  @override
  void initState() {
    super.initState();
    if (widget.product != null) {
      _nameController.text = widget.product!.productName;
      _descriptionController.text = widget.product!.productDescription;
      _priceController.text = widget.product!.productPrice.toString();
      _categoryController.text = widget.product!.productCategory;
      _productImages = widget.product!.productImages;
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
        _processSelectedImage(File(image.path), 'Galerie');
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

  Future<void> _takePhoto() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 60,
        maxWidth: 800,
      );

      if (image != null) {
        _processSelectedImage(File(image.path), 'Appareil photo');
      }
    } catch (e) {
      Get.snackbar(
        'Erreur',
        'Impossible de prendre une photo: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> _processSelectedImage(File imageFile, String source) async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Convertir en Base64
      String base64Image = await imageToBase64(imageFile);

      setState(() {
        _selectedImages.add(imageFile);
        _productImages.add(base64Image);
      });

      Get.snackbar(
        'Succès',
        'Image ajoutée depuis $source',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: Duration(seconds: 2),
      );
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

  void _showImageSourceDialog() {
    Get.dialog(
      AlertDialog(
        title: Text(
          'Ajouter une image',
          style: TextStyle(
            color: AppConstant.appMainColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text('Choisissez la source de l\'image'),
        actions: [
          TextButton(
            onPressed: () {
              Get.back();
              _pickImage();
            },
            child: Text(
              'Galerie',
              style: TextStyle(color: AppConstant.appMainColor),
            ),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              _takePhoto();
            },
            child: Text(
              'Appareil photo',
              style: TextStyle(color: AppConstant.appMainColor),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _saveProduct() async {
    if (_formKey.currentState!.validate()) {
      if (_productImages.isEmpty) {
        Get.snackbar(
          'Attention',
          'Veuillez ajouter au moins une image',
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
        return;
      }

      setState(() {
        _isLoading = true;
      });

      try {
        ProductModel product = ProductModel(
          productId: widget.product?.productId,
          productName: _nameController.text.trim(),
          productDescription: _descriptionController.text.trim(),
          productPrice: double.parse(_priceController.text.trim()),
          productImages: _productImages,
          productCategory: _categoryController.text.trim(),
        );

        if (widget.product == null) {
          await _productService.addProduct(product);

          // ✅ CORRECTION: Retour à l'écran précédent (ProductsScreen)
          Get.back();

          // Message de succès après le retour
          Future.delayed(Duration(milliseconds: 300), () {
            Get.snackbar(
              '✅ Produit ajouté',
              '${product.productName} a été ajouté avec succès',
              backgroundColor: Colors.green,
              colorText: Colors.white,
            );
          });

        } else {
          await _productService.updateProduct(widget.product!.productId!, product);

          // ✅ CORRECTION: Retour à l'écran précédent
          Get.back();

          Future.delayed(Duration(milliseconds: 300), () {
            Get.snackbar(
              '✅ Produit modifié',
              '${product.productName} a été modifié avec succès',
              backgroundColor: Colors.green,
              colorText: Colors.white,
            );
          });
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

  Widget _buildImageWidget(String imageData) {
    if (isBase64(imageData)) {
      // Image Base64
      return base64ToImage(imageData);
    } else if (imageData.startsWith('http')) {
      // Image URL (pour compatibilité avec anciens produits)
      return Image.network(
        imageData,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: Colors.grey[200],
            child: Icon(Icons.error, color: Colors.red, size: 30),
          );
        },
      );
    } else {
      // Image fichier local (transition)
      return Image.file(
        File(imageData),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: Colors.grey[200],
            child: Icon(Icons.error, color: Colors.red, size: 30),
          );
        },
      );
    }
  }

  void _removeImage(int index) {
    setState(() {
      _productImages.removeAt(index);
      if (index < _selectedImages.length) {
        _selectedImages.removeAt(index);
      }
    });

    Get.snackbar(
      'Image supprimée',
      'L\'image a été retirée',
      backgroundColor: Colors.blue,
      colorText: Colors.white,
      duration: Duration(seconds: 1),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppConstant.appMainColor,
        title: Text(
          widget.product == null ? 'Ajouter un produit' : 'Modifier le produit',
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
        actions: [
          if (widget.product != null)
            IconButton(
              icon: Icon(Icons.delete, color: Colors.red),
              onPressed: () {
                Get.dialog(
                  AlertDialog(
                    title: Text(
                      'Supprimer le produit',
                      style: TextStyle(color: Colors.red),
                    ),
                    content: Text('Êtes-vous sûr de vouloir supprimer "${_nameController.text}" ? Cette action est irréversible.'),
                    actions: [
                      TextButton(
                        onPressed: () => Get.back(),
                        child: Text(
                          'Annuler',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                      TextButton(
                        onPressed: () async {
                          try {
                            await _productService.deleteProduct(widget.product!.productId!);
                            Get.back();
                            Get.back();
                            Get.snackbar(
                              'Succès',
                              'Produit supprimé avec succès',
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
                        child: Text(
                          'Supprimer',
                          style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                );
              },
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
              widget.product == null ? 'Ajout du produit...' : 'Modification du produit...',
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
              Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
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
                            'Images du produit',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppConstant.appMainColor,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Solution Base64 - Stockage gratuit\nAjoutez au moins une image',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                      SizedBox(height: 16),

                      // Boutons d'ajout d'image
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              icon: Icon(Icons.photo_library, size: 20),
                              label: Text('Galerie'),
                              onPressed: _pickImage,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppConstant.appMainColor,
                                foregroundColor: Colors.white,
                                padding: EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton.icon(
                              icon: Icon(Icons.camera_alt, size: 20),
                              label: Text('Camera'),
                              onPressed: _takePhoto,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppConstant.appScendorColor,
                                foregroundColor: Colors.white,
                                padding: EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16),

                      // Liste des images
                      if (_productImages.isNotEmpty) ...[
                        Divider(),
                        SizedBox(height: 8),
                        Text(
                          'Images sélectionnées (${_productImages.length})',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[700],
                          ),
                        ),
                        SizedBox(height: 12),
                        Container(
                          height: 120,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: _productImages.length,
                            itemBuilder: (context, index) {
                              return Container(
                                width: 100,
                                height: 100,
                                margin: EdgeInsets.only(right: 12),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: AppConstant.appMainColor,
                                    width: 2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black12,
                                      blurRadius: 4,
                                      offset: Offset(2, 2),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Stack(
                                    children: [
                                      _buildImageWidget(_productImages[index]),
                                      Positioned(
                                        top: 4,
                                        right: 4,
                                        child: GestureDetector(
                                          onTap: () => _removeImage(index),
                                          child: Container(
                                            width: 24,
                                            height: 24,
                                            decoration: BoxDecoration(
                                              color: Colors.red,
                                              shape: BoxShape.circle,
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black26,
                                                  blurRadius: 2,
                                                ),
                                              ],
                                            ),
                                            child: Icon(
                                              Icons.close,
                                              size: 14,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ),
                                      Positioned(
                                        bottom: 4,
                                        left: 4,
                                        child: Container(
                                          padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: Colors.black54,
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          child: Text(
                                            '${index + 1}',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ] else ...[
                        SizedBox(height: 20),
                        Container(
                          height: 100,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Colors.grey[300]!,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.photo_camera,
                                size: 40,
                                color: Colors.grey[400],
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Aucune image sélectionnée',
                                style: TextStyle(
                                  color: Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              SizedBox(height: 20),

              // Nom du produit
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Nom du produit *',
                  labelStyle: TextStyle(color: AppConstant.appMainColor),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: AppConstant.appMainColor, width: 2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  prefixIcon: Icon(Icons.shopping_bag, color: AppConstant.appMainColor),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez entrer le nom du produit';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),

              // Description
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Description *',
                  labelStyle: TextStyle(color: AppConstant.appMainColor),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: AppConstant.appMainColor, width: 2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  prefixIcon: Icon(Icons.description, color: AppConstant.appMainColor),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez entrer la description';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),

              // Prix
              TextFormField(
                controller: _priceController,
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Prix en (DT) *',
                  labelStyle: TextStyle(color: AppConstant.appMainColor),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: AppConstant.appMainColor, width: 2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  prefixIcon: Icon(Icons.euro, color: AppConstant.appMainColor),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez entrer le prix';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Veuillez entrer un prix valide';
                  }
                  if (double.parse(value) <= 0) {
                    return 'Le prix doit être supérieur à 0';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),

              // Catégorie
              // Catégorie - Version corrigée
              StreamBuilder<List<CategoryModel>>(
                stream: CategoryService().getCategories(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return TextFormField(
                      controller: _categoryController,
                      decoration: InputDecoration(
                        labelText: 'Catégorie *',
                        labelStyle: TextStyle(color: AppConstant.appMainColor),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: AppConstant.appMainColor, width: 2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        prefixIcon: Icon(Icons.category, color: AppConstant.appMainColor),
                      ),
                      readOnly: true,
                      onTap: () {
                        Get.snackbar(
                          'Information',
                          'Chargement des catégories...',
                          backgroundColor: AppConstant.appMainColor,
                          colorText: Colors.white,
                        );
                      },
                    );
                  }

                  if (snapshot.hasError) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextFormField(
                          controller: _categoryController,
                          decoration: InputDecoration(
                            labelText: 'Catégorie *',
                            labelStyle: TextStyle(color: AppConstant.appMainColor),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: AppConstant.appMainColor, width: 2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            prefixIcon: Icon(Icons.category, color: AppConstant.appMainColor),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Veuillez entrer la catégorie';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Erreur de chargement des catégories',
                          style: TextStyle(color: Colors.red, fontSize: 12),
                        ),
                      ],
                    );
                  }

                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextFormField(
                          controller: _categoryController,
                          decoration: InputDecoration(
                            labelText: 'Catégorie *',
                            labelStyle: TextStyle(color: AppConstant.appMainColor),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: AppConstant.appMainColor, width: 2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            prefixIcon: Icon(Icons.category, color: AppConstant.appMainColor),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Veuillez entrer la catégorie';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 8),
                        GestureDetector(
                          onTap: () {
                            Get.to(() => CategoriesScreen());
                          },
                          child: Text(
                            '📁 Aucune catégorie disponible. Cliquez ici pour en créer une.',
                            style: TextStyle(
                              color: AppConstant.appMainColor,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    );
                  }

                  final categories = snapshot.data!;

                  // Gérer la sélection initiale
                  String? selectedCategory;
                  if (widget.product != null && _categoryController.text.isNotEmpty) {
                    // En mode édition, utiliser la catégorie existante du produit
                    selectedCategory = _categoryController.text;
                  } else if (categories.isNotEmpty) {
                    // En mode ajout, sélectionner la première catégorie par défaut
                    selectedCategory = categories.first.name;
                    // Mettre à jour le controller si vide
                    if (_categoryController.text.isEmpty) {
                      _categoryController.text = selectedCategory;
                    }
                  }

                  return DropdownButtonFormField<String>(
                    value: selectedCategory,
                    items: categories.map((category) {
                      return DropdownMenuItem(
                        value: category.name,
                        child: Text(
                          '${category.name} (${category.productCount} produit(s))',
                          style: TextStyle(
                            color: AppConstant.appMainColor,
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _categoryController.text = value!;
                      });
                    },
                    decoration: InputDecoration(
                      labelText: 'Catégorie *',
                      labelStyle: TextStyle(color: AppConstant.appMainColor),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: AppConstant.appMainColor, width: 2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      prefixIcon: Icon(Icons.category, color: AppConstant.appMainColor),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Veuillez sélectionner une catégorie';
                      }
                      return null;
                    },
                  );
                },
              ),
              SizedBox(height: 30),

              // Bouton sauvegarder
              Container(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveProduct,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppConstant.appMainColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 4,
                    shadowColor: AppConstant.appMainColor.withOpacity(0.3),
                  ),
                  child: _isLoading
                      ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(width: 12),
                      Text(
                        widget.product == null ? 'Ajout en cours...' : 'Modification en cours...',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  )
                      : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(widget.product == null ? Icons.add : Icons.save),
                      SizedBox(width: 8),
                      Text(
                        widget.product == null ? 'Ajouter le produit' : 'Modifier le produit',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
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

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _categoryController.dispose();
    super.dispose();
  }
}
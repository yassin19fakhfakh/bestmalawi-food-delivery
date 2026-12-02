import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../models/category_model.dart';
import '../../../services/category_service.dart';
import '../../../utils/app.constant.dart';

class AddEditCategoryScreen extends StatefulWidget {
  final CategoryModel? category;

  const AddEditCategoryScreen({Key? key, this.category}) : super(key: key);

  @override
  State<AddEditCategoryScreen> createState() => _AddEditCategoryScreenState();
}

class _AddEditCategoryScreenState extends State<AddEditCategoryScreen> {
  final _formKey = GlobalKey<FormState>();
  final CategoryService _categoryService = CategoryService();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.category != null) {
      _nameController.text = widget.category!.name;
      _descriptionController.text = widget.category!.description;
    }
  }

  Future<void> _saveCategory() async {
    if (_formKey.currentState!.validate()) {
      setState(() { _isLoading = true; });

      try {
        // Vérifier si la catégorie existe déjà (en création seulement)
        if (widget.category == null) {
          final exists = await _categoryService.categoryExists(_nameController.text.trim());
          if (exists) {
            Get.snackbar('Erreur', 'Une catégorie avec ce nom existe déjà');
            setState(() { _isLoading = false; });
            return;
          }
        }

        CategoryModel category = CategoryModel(
          id: widget.category?.id,
          name: _nameController.text.trim(),
          description: _descriptionController.text.trim(),
        );

        if (widget.category == null) {
          await _categoryService.addCategory(category);
          Get.back();
          Future.delayed(Duration(milliseconds: 300), () {
            Get.snackbar('✅ Succès', 'Catégorie ajoutée: ${category.name}');
          });
        } else {
          await _categoryService.updateCategory(widget.category!.id!, category);
          Get.back();
          Future.delayed(Duration(milliseconds: 300), () {
            Get.snackbar('✅ Succès', 'Catégorie modifiée: ${category.name}');
          });
        }

      } catch (e) {
        Get.snackbar('❌ Erreur', 'Erreur: $e');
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
          widget.category == null ? 'Ajouter une catégorie' : 'Modifier la catégorie',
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
              widget.category == null ? 'Ajout en cours...' : 'Modification en cours...',
              style: TextStyle(color: AppConstant.appMainColor),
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
              Card(
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Informations de la catégorie',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppConstant.appMainColor,
                        ),
                      ),
                      SizedBox(height: 16),

                      // Nom de la catégorie
                      TextFormField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          labelText: 'Nom de la catégorie *',
                          border: OutlineInputBorder(),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: AppConstant.appMainColor),
                          ),
                          prefixIcon: Icon(Icons.category, color: AppConstant.appMainColor),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Veuillez entrer le nom de la catégorie';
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
                          border: OutlineInputBorder(),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: AppConstant.appMainColor),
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
                    ],
                  ),
                ),
              ),
              SizedBox(height: 30),

              // Bouton sauvegarder
              Container(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveCategory,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppConstant.appMainColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    widget.category == null ? 'Ajouter la catégorie' : 'Modifier la catégorie',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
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
    super.dispose();
  }
}
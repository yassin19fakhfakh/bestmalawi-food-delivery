import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../utils/app.constant.dart';
import '../user-panel/main-screen.dart';
import 'sign_in_screen.dart';
import '../../services/user_service.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _prenomController = TextEditingController();
  final TextEditingController _telephoneController = TextEditingController();
  final TextEditingController _adresseController = TextEditingController();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  bool _isPasswordVisible = false;
  bool _isLoading = false;
  final _formKey = GlobalKey<FormState>();

  Future<void> _signUp() async {
    if (_formKey.currentState!.validate()) {
      String email = _emailController.text.trim();
      String password = _passwordController.text.trim();
      String nom = _nomController.text.trim();
      String prenom = _prenomController.text.trim();
      String telephone = _telephoneController.text.trim();
      String adresse = _adresseController.text.trim();

      setState(() {
        _isLoading = true;
      });

      try {
        UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );

        // Ajouter l'utilisateur dans Firestore avec toutes les informations
        UserService userService = UserService();
        await userService.createUserInFirestore(
          user: userCredential.user!,
          nom: nom,
          prenom: prenom,
          telephone: telephone,
          adresse: adresse,
        );

        // Redirection automatique vers l'espace client
        Get.offAll(() => const MainScreen());

        Get.snackbar(
          'Succès',
          'Compte créé avec succès! Bienvenue dans votre espace client.',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

      } on FirebaseAuthException catch (e) {
        String errorMessage = 'Une erreur est survenue';

        if (e.code == 'weak-password') {
          errorMessage = 'Le mot de passe est trop faible';
        } else if (e.code == 'email-already-in-use') {
          errorMessage = 'Un compte existe déjà avec cet email';
        } else if (e.code == 'invalid-email') {
          errorMessage = 'Email invalide';
        }

        Get.snackbar(
          'Erreur d\'inscription',
          errorMessage,
          backgroundColor: AppConstant.appMainColor,
          colorText: Colors.white,
        );
      } catch (e) {
        Get.snackbar(
          'Erreur',
          'Une erreur inattendue est survenue: $e',
          backgroundColor: AppConstant.appMainColor,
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
      backgroundColor: AppConstant.appScendorColor,
      appBar: AppBar(
        backgroundColor: AppConstant.appMainColor,
        elevation: 0,
        title: Text(
          'Créer un compte client',
          style: TextStyle(
            color: AppConstant.appTextColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppConstant.appTextColor),
          onPressed: () => Get.back(),
        ),
      ),
      body: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                Container(
                  height: 100,
                  child: Image.asset(
                    'assets/images/logo mlewi.jpg',
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 20),

                // Informations personnelles
                Card(
                  color: Colors.white.withOpacity(0.9),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Icon(Icons.person_outline, color: AppConstant.appMainColor),
                            SizedBox(width: 8),
                            Text(
                              'Informations personnelles',
                              style: TextStyle(
                                color: AppConstant.appMainColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16),

                        // Nom et Prénom côte à côte
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _nomController,
                                decoration: InputDecoration(
                                  labelText: 'Nom *',
                                  labelStyle: TextStyle(color: AppConstant.appMainColor),
                                  border: OutlineInputBorder(),
                                  focusedBorder: OutlineInputBorder(
                                    borderSide: BorderSide(color: AppConstant.appMainColor),
                                  ),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Veuillez entrer votre nom';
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
                                  labelStyle: TextStyle(color: AppConstant.appMainColor),
                                  border: OutlineInputBorder(),
                                  focusedBorder: OutlineInputBorder(
                                    borderSide: BorderSide(color: AppConstant.appMainColor),
                                  ),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Veuillez entrer votre prénom';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16),

                        // Téléphone
                        TextFormField(
                          controller: _telephoneController,
                          keyboardType: TextInputType.phone,
                          decoration: InputDecoration(
                            labelText: 'Téléphone *',
                            labelStyle: TextStyle(color: AppConstant.appMainColor),
                            border: OutlineInputBorder(),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: AppConstant.appMainColor),
                            ),
                            prefixIcon: Icon(Icons.phone, color: AppConstant.appMainColor),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Veuillez entrer votre téléphone';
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

                        // Adresse
                        TextFormField(
                          controller: _adresseController,
                          maxLines: 2,
                          decoration: InputDecoration(
                            labelText: 'Adresse complète *',
                            labelStyle: TextStyle(color: AppConstant.appMainColor),
                            border: OutlineInputBorder(),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: AppConstant.appMainColor),
                            ),
                            prefixIcon: Icon(Icons.home, color: AppConstant.appMainColor),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Veuillez entrer votre adresse';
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
                  color: Colors.white.withOpacity(0.9),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Icon(Icons.lock_outline, color: AppConstant.appMainColor),
                            SizedBox(width: 8),
                            Text(
                              'Informations de connexion',
                              style: TextStyle(
                                color: AppConstant.appMainColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16),

                        // Email
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            labelText: 'Email *',
                            labelStyle: TextStyle(color: AppConstant.appMainColor),
                            border: OutlineInputBorder(),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: AppConstant.appMainColor),
                            ),
                            prefixIcon: Icon(Icons.email, color: AppConstant.appMainColor),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Veuillez entrer votre email';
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
                          obscureText: !_isPasswordVisible,
                          decoration: InputDecoration(
                            labelText: 'Mot de passe *',
                            labelStyle: TextStyle(color: AppConstant.appMainColor),
                            border: OutlineInputBorder(),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: AppConstant.appMainColor),
                            ),
                            prefixIcon: Icon(Icons.lock, color: AppConstant.appMainColor),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                                color: AppConstant.appMainColor,
                              ),
                              onPressed: () {
                                setState(() {
                                  _isPasswordVisible = !_isPasswordVisible;
                                });
                              },
                            ),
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
                        SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          child: Text(
                            'Le mot de passe doit contenir au moins 6 caractères',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 20),

                // Bouton d'inscription
                Container(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _signUp,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppConstant.appTextColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: _isLoading
                        ? SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(AppConstant.appMainColor),
                      ),
                    )
                        : Text(
                      "S'inscrire",
                      style: TextStyle(
                        color: AppConstant.appMainColor,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Lien vers connexion
                // Dans la méthode build(), cette section doit exister :
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "J'ai déjà un compte? ",
                      style: TextStyle(color: Colors.white),
                    ),
                    GestureDetector(
                      onTap: () {
                        Get.to(() => const SignInScreen());
                      },
                      child: Text(
                        'Se connecter',
                        style: TextStyle(
                          color: AppConstant.appTextColor,
                          fontWeight: FontWeight.bold,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),

                // ✅ ESPACE AJOUTÉ EN BAS
                SizedBox(height: 30), // Espace supplémentaire en bas

                // Optionnel : Ajouter un texte informatif ou un copyright
                Container(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: Text(
                    'BestMlawi - Votre boutique en ligne préférée',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                ),

                // Encore un peu d'espace pour que ça respire bien
                SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nomController.dispose();
    _prenomController.dispose();
    _telephoneController.dispose();
    _adresseController.dispose();
    super.dispose();
  }
}
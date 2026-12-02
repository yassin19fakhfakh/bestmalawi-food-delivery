import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../utils/app.constant.dart';
import '../admin-panel/admin_screen.dart';
import '../user-panel/main-screen.dart';
import 'sign_up_screen.dart';
import '../../services/user_service.dart';
import '../coordinator/coordinator_screen.dart';
import '../livreur/delivery_screen.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  bool _isPasswordVisible = false;
  bool _isLoading = false;

  Future<void> _signIn() async {
    String email = _emailController.text.trim();
    String password = _passwordController.text.trim();

    print('🔐 Tentative de connexion: $email');

    if (email.isEmpty || password.isEmpty) {
      Get.snackbar(
        'Erreur',
        'Veuillez remplir tous les champs',
        backgroundColor: AppConstant.appMainColor,
        colorText: Colors.white,
      );
      return;
    }

    // Validation email simple - vérification du symbole @
    if (!email.contains('@')) {
      Get.snackbar(
        'Erreur',
        'Veuillez entrer un email valide (doit contenir @)',
        backgroundColor: AppConstant.appMainColor,
        colorText: Colors.white,
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Vérifier le rôle et rediriger
      UserService userService = UserService();
      String userRole = await userService.getUserRole(userCredential.user!.uid);

      print('🎯 Rôle détecté dans sign_in: $userRole pour $email');

      // ✅ CORRECTION: Redirection basée sur le rôle exact
      switch (userRole) {
        case 'admin':
          Get.offAll(() => const AdminScreen());
          Get.snackbar(
            'Bienvenue Admin',
            'Connexion réussie à l\'espace administrateur',
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );
          break;

        case 'coordinateur':
          Get.offAll(() => const CoordinatorScreen());
          Get.snackbar(
            'Bienvenue Coordinateur',
            'Connexion réussie à votre espace coordinateur',
            backgroundColor: Colors.blue,
            colorText: Colors.white,
          );
          break;

        case 'livreur':
          Get.offAll(() => const DeliveryScreen());
          Get.snackbar(
            'Bienvenue Livreur',
            'Connexion réussie à votre espace livreur',
            backgroundColor: Colors.orange,
            colorText: Colors.white,
          );
          break;

        default:
          Get.offAll(() => const MainScreen());
          Get.snackbar(
            'Bienvenue',
            'Connexion réussie à votre espace client',
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );
      }

    } on FirebaseAuthException catch (e) {
      String errorMessage = 'Une erreur est survenue';

      if (e.code == 'user-not-found') {
        errorMessage = 'Aucun utilisateur trouvé avec cet email';
      } else if (e.code == 'wrong-password') {
        errorMessage = 'Mot de passe incorrect';
      } else if (e.code == 'invalid-email') {
        errorMessage = 'Email invalide';
      } else if (e.code == 'user-disabled') {
        errorMessage = 'Ce compte a été désactivé';
      }

      print('❌ Erreur Auth: ${e.code} - $errorMessage');

      Get.snackbar(
        'Erreur de connexion',
        errorMessage,
        backgroundColor: AppConstant.appMainColor,
        colorText: Colors.white,
      );
    } catch (e) {
      print('❌ Erreur inattendue: $e');
      Get.snackbar(
        'Erreur',
        'Une erreur inattendue est survenue',
        backgroundColor: AppConstant.appMainColor,
        colorText: Colors.white,
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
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
          'Se connecter',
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
          child: Column(
            children: [
              Container(
                height: 150,
                child: Image.asset(
                  'assets/images/logo mlewi.jpg',
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 30),

              TextFormField(
                controller: _emailController,
                cursorColor: AppConstant.appTextColor,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'Email',
                  labelStyle: TextStyle(color: Colors.white70),
                  prefixIcon: Icon(Icons.email, color: AppConstant.appTextColor),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                style: TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 20),

              TextFormField(
                controller: _passwordController,
                obscureText: !_isPasswordVisible,
                cursorColor: AppConstant.appTextColor,
                decoration: InputDecoration(
                  labelText: 'Mot de passe',
                  labelStyle: TextStyle(color: Colors.white70),
                  prefixIcon: Icon(Icons.lock, color: AppConstant.appTextColor),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                      color: AppConstant.appTextColor,
                    ),
                    onPressed: () {
                      setState(() {
                        _isPasswordVisible = !_isPasswordVisible;
                      });
                    },
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                style: TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 30),

              Container(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _signIn,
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
                    'Se connecter',
                    style: TextStyle(
                      color: AppConstant.appMainColor,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Dans la méthode build(), ajoutez cette section en bas :
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Vous n'avez pas de compte? ",
                    style: TextStyle(color: Colors.white),
                  ),
                  GestureDetector(
                    onTap: () {
                      Get.to(() => const SignUpScreen());
                    },
                    child: Text(
                      'Créer un compte',
                      style: TextStyle(
                        color: AppConstant.appTextColor,
                        fontWeight: FontWeight.bold,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
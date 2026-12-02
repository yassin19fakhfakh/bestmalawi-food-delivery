import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import '../../utils/app.constant.dart';
import '../user-panel/main-screen.dart';
import 'sign_in_screen.dart';
import 'sign_up_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstant.appMainColor,
      appBar: AppBar(
        backgroundColor: AppConstant.appMainColor,
        elevation: 0,
        title: Text(
          'Welcome to BestMlawi',
          style: TextStyle(
            color: AppConstant.appTextColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center, // Centrer verticalement tout le contenu
          children: [
            // Logo centré
            Container(
              height: MediaQuery.of(context).size.height / 3,
              child: Center( // Ajout du Center pour centrer l'image
                child: Image.asset(
                  'assets/images/logo mlewi.jpg',
                  fit: BoxFit.contain,
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Texte de bienvenue
            Container(
              child: Text(
                'Happy Shopping',
                textAlign: TextAlign.center, // Centrer le texte
                style: TextStyle(
                  color: AppConstant.appTextColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

            const SizedBox(height: 40),

            // BOUTON SE CONNECTER
            Container(
              width: double.infinity,
              height: MediaQuery.of(context).size.height / 12,
              decoration: BoxDecoration(
                color: AppConstant.appTextColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: TextButton(
                onPressed: () {
                  Get.to(() => SignInScreen());
                },
                child: Text(
                  'Se connecter',
                  style: TextStyle(
                    color: AppConstant.appMainColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),

            SizedBox(height: 15),

            // BOUTON S'INSCRIRE
            Container(
              width: double.infinity,
              height: MediaQuery.of(context).size.height / 12,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppConstant.appMainColor),
              ),
              child: TextButton(
                onPressed: () {
                  Get.to(() => SignUpScreen());
                },
                child: Text(
                  'Créer un compte',
                  style: TextStyle(
                    color: AppConstant.appMainColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            SizedBox(height: 15),

            // BOUTON CONTINUER SANS COMPTE
            Container(
              width: double.infinity,
              height: MediaQuery.of(context).size.height / 14,
              decoration: BoxDecoration(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white),
              ),
              child: TextButton(
                onPressed: () {
                  Get.to(() => const MainScreen());
                },
                child: Text(
                  'Continuer sans compte',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
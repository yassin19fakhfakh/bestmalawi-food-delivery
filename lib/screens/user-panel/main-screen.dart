import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../auth_ui/splash_green.dart';
import '../../utils/app.constant.dart';
import 'shop_screen.dart';  // Import de l'écran boutique
import 'cart_screen.dart';
import '../../services/qr_service.dart';
import '../../services/language_service.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // ✅ CORRECTION : Get.find() doit être dans build(), pas dans les variables de classe
      final QRService _qrService = Get.find();
      final LanguageService _languageService = Get.find();

      void _scanQRCode() {
        Get.bottomSheet(
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _languageService.translate('scan_qr'),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppConstant.appMainColor,
                    ),
                  ),
                  SizedBox(height: 20),
                  ListTile(
                    leading: Icon(Icons.camera_alt, color: AppConstant.appMainColor),
                    title: Text(_languageService.translate('scan_from_camera')),
                    onTap: () async {
                      Get.back();
                      final result = await _qrService.scanFromCamera();
                      if (result != null) {
                        _languageService.changeLanguageFromQR(result);
                      }
                    },
                  ),
                  ListTile(
                    leading: Icon(Icons.photo_library, color: AppConstant.appMainColor),
                    title: Text(_languageService.translate('scan_from_gallery')),
                    onTap: () async {
                      Get.back();
                      final result = await _qrService.scanFromGallery();
                      if (result != null) {
                        _languageService.changeLanguageFromQR(result);
                      }
                    },
                  ),
                  SizedBox(height: 10),
                  TextButton(
                    onPressed: () => Get.back(),
                    child: Text(_languageService.translate('cancel')),
                  ),
                ],
              ),
            ),
          ),
        );
      }

      Widget _buildFeatureCard({
        required IconData icon,
        required String title,
        required String subtitle,
        VoidCallback? onTap,
      }) {
        return Card(
          elevation: 2,
          margin: EdgeInsets.only(bottom: 16),
          child: ListTile(
            leading: Icon(icon, color: AppConstant.appMainColor, size: 40),
            title: Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: AppConstant.appMainColor,
              ),
            ),
            subtitle: Text(subtitle),
            trailing: Icon(Icons.arrow_forward_ios, color: AppConstant.appMainColor),
            onTap: onTap,
          ),
        );
      }

      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: AppConstant.appMainColor,
          title: Text(
            _languageService.translate('app_title'),
            style: TextStyle(
              color: AppConstant.appTextColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          centerTitle: true,
          elevation: 0,
          actions: [
            IconButton(
              icon: Icon(Icons.qr_code_scanner, color: AppConstant.appTextColor),
              onPressed: _scanQRCode,
            ),
            IconButton(
              icon: Icon(Icons.logout, color: AppConstant.appTextColor),
              onPressed: () async {
                await FirebaseAuth.instance.signOut();
                Get.offAll(() => const SplashScreen());
              },
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                color: AppConstant.appScendorColor,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Icon(Icons.person, color: Colors.white, size: 40),
                      SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _languageService.translate('welcome'),
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              _languageService.translate('discover_products'),
                              style: TextStyle(
                                color: Colors.white70,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Langue: ${_languageService.currentLanguage}',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 20),
              Expanded(
                child: ListView(
                  children: [
                    _buildFeatureCard(
                      icon: Icons.shopping_bag,
                      title: _languageService.translate('shop'),
                      subtitle: _languageService.translate('discover_products'),
                      onTap: () {
                        Get.to(() => ShopScreen());
                      },
                    ),
                    _buildFeatureCard(
                      icon: Icons.favorite,
                      title: _languageService.translate('favorites'),
                      subtitle: _languageService.translate('your_favorites'),
                      onTap: () {
                        Get.snackbar(
                          _languageService.translate('favorites'),
                          _languageService.translate('feature_soon'),
                          backgroundColor: AppConstant.appMainColor,
                          colorText: Colors.white,
                        );
                      },
                    ),
                    _buildFeatureCard(
                      icon: Icons.shopping_cart,
                      title: _languageService.translate('cart'),
                      subtitle: _languageService.translate('your_selected_items'),
                      onTap: () {
                        Get.to(() => CartScreen());
                      },
                    ),
                    _buildFeatureCard(
                      icon: Icons.history,
                      title: _languageService.translate('history'),
                      subtitle: _languageService.translate('your_past_orders'),
                      onTap: () {
                        Get.snackbar(
                          _languageService.translate('history'),
                          _languageService.translate('feature_soon'),
                          backgroundColor: AppConstant.appMainColor,
                          colorText: Colors.white,
                        );
                      },
                    ),
                    _buildFeatureCard(
                      icon: Icons.qr_code,
                      title: _languageService.translate('scan_qr'),
                      subtitle: _languageService.translate('change_language_qr'),
                      onTap: _scanQRCode,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
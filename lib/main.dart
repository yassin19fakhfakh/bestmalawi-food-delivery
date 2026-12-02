import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart' show DefaultFirebaseOptions;
import 'screens/auth_ui/splash_green.dart';
import 'screens/admin-panel/admin_screen.dart';
import 'screens/user-panel/main-screen.dart';
import 'screens/livreur/delivery_screen.dart';
import 'screens/coordinator/coordinator_screen.dart';
import 'services/user_service.dart';
import 'services/language_service.dart';
import 'services/qr_service.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'BestMalawi',
      initialBinding: AppBindings(),
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const SplashScreen();
          }

          if (snapshot.hasData && snapshot.data != null) {
            return FutureBuilder<String>(
              future: UserService().getUserRole(snapshot.data!.uid),
              builder: (context, roleSnapshot) {
                if (roleSnapshot.connectionState == ConnectionState.waiting) {
                  return const SplashScreen();
                }

                if (roleSnapshot.hasError) {
                  return const MainScreen();
                }

                final role = roleSnapshot.data ?? 'client';

                switch (role) {
                  case 'admin':
                    return const AdminScreen();
                  case 'coordinateur':
                    return const CoordinatorScreen();
                  case 'livreur':
                    return const DeliveryScreen();
                  case 'client':
                    return const MainScreen();
                  default:
                    return const MainScreen();
                }
              },
            );
          }

          return const SplashScreen();
        },
      ),
      debugShowCheckedModeBanner: false,
    );
  }
}

class AppBindings extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => LanguageService());
    Get.lazyPut(() => QRService());
  }
}
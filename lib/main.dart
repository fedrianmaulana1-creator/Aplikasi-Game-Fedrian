import 'package:app_game_fedrian/ui/screen/main_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:app_game_fedrian/controllers/game_controller.dart';
import 'package:app_game_fedrian/controllers/wishlist_controller.dart';
import 'package:app_game_fedrian/controllers/auth_controller.dart';
import 'ui/screen/login_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://ornxgsuakqbdaqvkczjf.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9ybnhnc3Vha3FiZGFxdmtjempmIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njg0MTAzOTQsImV4cCI6MjA4Mzk4NjM5NH0.vzf49t89Hs4MlpwenQfnnjhZNYudt7YaWND9nCRa4wY',
  );

  Get.put(AuthController(), permanent: true);
  Get.put(GameController(), permanent: true);
  Get.put(WishlistController(), permanent: true);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();

    return GetMaterialApp(
      title: 'Fenrys Store',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(brightness: Brightness.dark),

      home: Obx(() {
        if (authController.currentUser.value == null) {
          return LoginPage();
        } else {
          return const MainScreen();
        }
      }),
    );
  }
}

class RootWrapper extends StatelessWidget {
  const RootWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();

    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(brightness: Brightness.dark),

      home: Obx(() {
        if (authController.currentUser.value == null) {
          return LoginPage();
        } else {
          return const MainScreen();
        }
      }),
    );
  }
}

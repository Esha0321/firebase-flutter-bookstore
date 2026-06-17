import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'firebase_options.dart';
import 'homepage.dart';
import 'splashscreen.dart';
import 'cart_controller.dart';
import 'ReviewForm.dart';
import 'order_history_screen.dart';
import 'single-category-product-screen.dart';
import 'order_success_screen.dart';
import 'Checkout_Form_Screen.dart';
import 'LoginPage.dart';
import 'track_order_screen.dart';
import 'wishlistscreen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // ✅ Register CartController globally once
  Get.put(CartController());

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'The Bookish Hearth',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.red,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        scaffoldBackgroundColor: Colors.white,
      ),
      home: FutureBuilder<bool>(
        future: checkLoginStatus(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasData && snapshot.data == true) {
            return const Homepage(); // ✅ Go to Homepage if logged in
          } else {
            return const Splashscreen(); // ✅ Otherwise, show splash/login
          }
        },
      ),
      getPages: [
        GetPage(
          name: '/SingleCategoryProductScreen',
          page: () => const SingleCategoryProductScreen(categoryId: '0'),
        ),
        GetPage(
          name: '/home',
          page: () => const Homepage(),
        ),
        GetPage(
          name: '/review',
          page: () => ReviewForm(),
        ),
        GetPage(
          name: '/success/:trackingNumber',
          page: () {
            final parameters = Get.parameters;
            return OrderSuccessScreen(
              trackingNumber: parameters['trackingNumber'] ?? 'No tracking number',
            );
          },
        ),
        GetPage(
          name: '/checkout',
          page: () => const CheckoutFormScreen(),
        ),
        GetPage(
          name: '/login',
          page: () => const LoginPage(),
        ),
        GetPage(
          name: '/wishlist',
          page: () => const WishlistScreen(),
        ),
        GetPage(
          name: '/order-history',
          page: () => const OrderHistoryScreen(),
        ),
        GetPage(
          name: '/track-order/:trackingNumber',
          page: () => const TrackOrderScreen(),
        ),
      ],
    );
  }

  Future<bool> checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('isLoggedIn') ?? false;
  }
}

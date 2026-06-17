// logout_button.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'Homepage.dart';
import 'cart_controller.dart';

class LogoutButton extends StatelessWidget {
  const LogoutButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.logout, color: Colors.white),
      onPressed: () async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.clear(); // 🔐 Logout user

        final cartController = Get.find<CartController>();
        cartController.clearCart(); // 🧼 Clear cart

        Get.offAll(() => const Homepage()); // 🔁 Go to home, refresh UI
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'adminwishlistscreen.dart';
import 'wishlistscreen.dart';

class RoleBasedWishlistPage extends StatelessWidget {
  const RoleBasedWishlistPage({super.key});

  Future<String> getRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('role') ?? 'user';
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: getRole(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final role = snapshot.data!;
        if (role == 'admin') {
          return const AdminWishlistScreen();
        } else {
          return const WishlistScreen();
        }
      },
    );
  }
}

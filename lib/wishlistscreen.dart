import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  // Encode email for Firestore-safe usage
  String encodeEmail(String email) {
    return email.replaceAll('.', '_dot_').replaceAll('@', '_at_');
  }

  Future<List<DocumentSnapshot>> _getWishlist() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString('email') ?? '';
    final encodedEmail = encodeEmail(email);

    final snapshot = await FirebaseFirestore.instance
        .collection('wishlists')
        .doc(encodedEmail)
        .collection('books')
        .orderBy('timestamp', descending: true)
        .get();

    return snapshot.docs;
  }

  Future<void> _removeFromWishlist(String email, String docId) async {
    final encodedEmail = encodeEmail(email);

    await FirebaseFirestore.instance
        .collection('wishlists')
        .doc(encodedEmail)
        .collection('books')
        .doc(docId)
        .delete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Wishlist'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<DocumentSnapshot>>(
        future: _getWishlist(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Your wishlist is empty'));
          }

          final wishlist = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(10),
            itemCount: wishlist.length,
            itemBuilder: (context, index) {
              final item = wishlist[index];
              final prodName = item['prodname'] ?? 'Unnamed Book';
              final prodPrice = item['prodprice'] ?? '0';
              final prodImage = item['prodimage'] ?? 'https://via.placeholder.com/50';

              return Card(
                elevation: 3,
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Image.network(
                      prodImage,
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(Icons.broken_image),
                    ),
                  ),
                  title: Text(prodName),
                  subtitle: Text('Rs. $prodPrice'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () async {
                      final prefs = await SharedPreferences.getInstance();
                      final email = prefs.getString('email') ?? '';
                      await _removeFromWishlist(email, item.id);

                      Get.snackbar(
                        'Removed',
                        'Book removed from wishlist!',
                        backgroundColor: Colors.red,
                        colorText: Colors.white,
                        duration: const Duration(seconds: 2),
                      );

                      // (context as Element).reassemble(); // Refresh UI
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

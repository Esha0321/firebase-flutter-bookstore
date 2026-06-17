import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminWishlistScreen extends StatelessWidget {
  const AdminWishlistScreen({super.key});

  String decodeEmail(String encoded) {
    return encoded.replaceAll('_at_', '@').replaceAll('_dot_', '.');
  }

  Future<List<QueryDocumentSnapshot>> _getAllWishlists() async {
    final snapshot =
        await FirebaseFirestore.instance.collection('wishlists').get();
    return snapshot.docs;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Users Wishlists'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<QueryDocumentSnapshot>>(
        future: _getAllWishlists(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No wishlists found'));
          }

          final allDocs = snapshot.data!;
          final uniqueWishlists = {
            for (var doc in allDocs) doc.id: doc
          }.values.toList();

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: uniqueWishlists.length,
            itemBuilder: (context, index) {
              final wishlistDoc = uniqueWishlists[index];
              final encodedEmail = wishlistDoc.id;
              final decodedEmail = decodeEmail(encodedEmail);

              return Card(
                elevation: 3,
                margin: const EdgeInsets.symmetric(vertical: 6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(horizontal: 16),
                  title: Text(
                    decodedEmail,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  childrenPadding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    FutureBuilder<QuerySnapshot>(
                      future: FirebaseFirestore.instance
                          .collection('wishlists')
                          .doc(encodedEmail)
                          .collection('books')
                          .orderBy('timestamp', descending: true)
                          .get(),
                      builder: (context, booksSnapshot) {
                        if (booksSnapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Padding(
                            padding: EdgeInsets.all(16),
                            child: CircularProgressIndicator(),
                          );
                        }

                        if (!booksSnapshot.hasData ||
                            booksSnapshot.data!.docs.isEmpty) {
                          return const Padding(
                            padding: EdgeInsets.all(16),
                            child: Text(
                              'No books in wishlist',
                              style: TextStyle(color: Colors.grey),
                            ),
                          );
                        }

                        final books = booksSnapshot.data!.docs;
                        return ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: books.length,
                          itemBuilder: (context, bookIndex) {
                            final book = books[bookIndex];
                            final prodName =
                                book['prodname'] ?? 'Unnamed Book';
                            final prodPrice = book['prodprice'] ?? '0';
                            final prodImage = book['prodimage'] ??
                                'https://via.placeholder.com/50';

                            return ListTile(
                              leading: ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: Image.network(
                                  prodImage,
                                  width: 50,
                                  height: 50,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) =>
                                      const Icon(Icons.broken_image),
                                ),
                              ),
                              title: Text(
                                prodName,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600),
                              ),
                              subtitle: Text(
                                'Rs. $prodPrice',
                                style: const TextStyle(color: Colors.red),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
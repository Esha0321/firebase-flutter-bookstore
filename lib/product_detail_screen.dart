
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'cart_controller.dart';



Future<void> addToWishlist({
  required String email,
  required String prodname,
  required String prodprice,
  required String prodimage,
}) async {
  final encodedEmail = email.replaceAll('.', '_dot_').replaceAll('@', '_at_');
  final docRef = FirebaseFirestore.instance.collection('wishlists').doc(encodedEmail);
  await docRef.set({'createdAt': FieldValue.serverTimestamp()}, SetOptions(merge: true));

  final booksRef = docRef.collection('books');

  // 🔍 Check if book already exists in wishlist
  final existing = await booksRef
      .where('prodname', isEqualTo: prodname)
      .limit(1)
      .get();

  if (existing.docs.isNotEmpty) {
    // 🔁 Already added
    Get.snackbar(
      "Already in Wishlist",
      "This book is already in your wishlist.",
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red,
      colorText: Colors.white,
    );
    return;
  }


  await booksRef.add({
    'prodname': prodname,
    'prodprice': prodprice,
    'prodimage': prodimage,
    'timestamp': FieldValue.serverTimestamp(),
  });

  Get.snackbar(
    "Added",
    "Book added to wishlist",
    snackPosition: SnackPosition.BOTTOM,
    colorText: Colors.white,
    backgroundColor: Colors.red,
  );
}



class ProductDetailScreen extends StatelessWidget {
  final Map<String, dynamic> product;
  const ProductDetailScreen({required this.product, super.key});

  Future<List<QueryDocumentSnapshot>> fetchAllBooksExceptCurrent() async {
    final snap = await FirebaseFirestore.instance
        .collection('image_products')
        .where('prodname', isNotEqualTo: product['prodname'])
        .limit(20)
        .get();
    return snap.docs;
  }

  Future<List<QueryDocumentSnapshot>> fetchBooksBySameGenre() async {
    final snap = await FirebaseFirestore.instance
        .collection('image_products')
        .where('genreid', isEqualTo: product['genreid'])
        .where('prodname', isNotEqualTo: product['prodname'])
        .limit(10)
        .get();
    return snap.docs;
  }

  @override
  Widget build(BuildContext context) {
    final cartController = Get.find<CartController>();
    final price = '\$${product['prodprice'] ?? ''}';
    final productId = product['id'];

    return Scaffold(
      appBar: AppBar(
        title: Text(product['prodname'] ?? 'Product Detail'),
        backgroundColor: Colors.red,
        // backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            height: 400,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              image: DecorationImage(
                image: NetworkImage(product['image_url'] ?? ''),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(product['prodname'] ?? '',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(children: [
            const Icon(Icons.person, color: Colors.red),
            const SizedBox(width: 6),
            Text("Author: ${product['authorname'] ?? 'N/A'}")
          ]),
          const SizedBox(height: 8),
          Row(children: [
            const Icon(Icons.book, color: Colors.red),
            const SizedBox(width: 6),
            Text("Genre: ${product['genrename'] ?? 'N/A'}")
          ]),
          const SizedBox(height: 8),
          Row(children: [
            const Icon(Icons.category, color: Colors.red),
            const SizedBox(width: 6),
            Text("Category: ${product['prodcatname'] ?? 'N/A'}")
          ]),
          const SizedBox(height: 16),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(Icons.description, color: Colors.red),
            const SizedBox(width: 6),
            Expanded(child: Text(product['proddescrp'] ?? 'No description')),
          ]),
          const SizedBox(height: 20),

          Obx(() {
            final index = cartController.cartItems.indexWhere((item) => item['id'] == productId);
            final quantity = index != -1 ? cartController.cartItems[index]['quantity'] : 0;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Price: $price',
                    style: const TextStyle(fontSize: 16, color: Colors.red, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.grey.shade100,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove, size: 24, color: Colors.red),
                            onPressed: () => cartController.removeFromCart(productId),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: Colors.red),
                            ),
                            child: Text('$quantity',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add, size: 24, color: Colors.red),
                            onPressed: () async {
                              final prefs = await SharedPreferences.getInstance();
                              final isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
                              if (!isLoggedIn) {
                                Get.snackbar("Login Required", "Please login to add items to cart.",
                                    snackPosition: SnackPosition.BOTTOM,
                                    backgroundColor: Colors.red,
                                    colorText: Colors.white);
                                return;
                              }
                              cartController.addToCart(product);
                              Get.snackbar("Success", "${product['prodname']} added to cart.",
                                  snackPosition: SnackPosition.BOTTOM,
                                  backgroundColor: Colors.red,
                                  colorText: Colors.white);
                            },
                          ),
                        ],
                      ),
                      ElevatedButton.icon(
                        onPressed: () async {
                          final prefs = await SharedPreferences.getInstance();
                          final isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
                          if (!isLoggedIn) {
                            Get.snackbar("Login Required", "Please login to add to cart.",
                                snackPosition: SnackPosition.BOTTOM,
                                backgroundColor: Colors.red,
                                colorText: Colors.white);
                            return;
                          }
                          cartController.addToCart(product);
                          Get.snackbar("Added", "Book added to cart",
                              snackPosition: SnackPosition.BOTTOM,
                              colorText: Colors.white,
                              backgroundColor: Colors.red);
                          Get.toNamed('/cart');
                        },
                        icon: const Icon(Icons.shopping_cart_checkout),
                        label: const Text("Add to Cart"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                // ✅ Wishlist Button
                TextButton.icon(
                  onPressed: () async {
                    final prefs = await SharedPreferences.getInstance();
                    final isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
                    final email = prefs.getString('email') ?? '';
                    if (!isLoggedIn || email.isEmpty) {
                      Get.snackbar("Login Required", "Please login to add to wishlist.",
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: Colors.red,
                          colorText: Colors.white);
                      return;
                    }
                    await addToWishlist(
                      email: email,
                      prodname: product['prodname'],
                      prodprice: product['prodprice'],
                      prodimage: product['image_url'],
                    );
                    // Get.snackbar("Added", "Book added to wishlist",
                    //     snackPosition: SnackPosition.BOTTOM,
                    //     colorText: Colors.white,
                    //     backgroundColor: Colors.red);
                  },
                  icon: const Icon(Icons.favorite_border, color: Colors.red),
                  label: const Text("Add to Wishlist", style: TextStyle(color: Colors.red)),
                )
              ],
            );
          }),
          const SizedBox(height: 32),
          const Text("You May Also Like",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          _buildBookList(fetchAllBooksExceptCurrent()),
        ],
      ),
    );
  }

  Widget _buildBookList(Future<List<QueryDocumentSnapshot>> future) {
    return FutureBuilder<List<QueryDocumentSnapshot>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
              height: 140, child: Center(child: CircularProgressIndicator()));
        }
        final books = snapshot.data ?? [];
        if (books.isEmpty) {
          return const Padding(padding: EdgeInsets.symmetric(vertical: 20));
        }
        return SizedBox(
          height: 180,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: books.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final data = books[index].data() as Map<String, dynamic>;
              final bookPrice = '\$${data['prodprice'] ?? ''}';
              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => ProductDetailScreen(product: data)),
                  );
                },
                child: Container(
                  width: 120,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(10),
                    color: Colors.white,
                    boxShadow: const [
                      BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))
                    ],
                  ),
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: data['image_url'] != null
                              ? Image.network(data['image_url'],
                                  fit: BoxFit.cover, width: double.infinity)
                              : const Icon(Icons.image, size: 60),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        data['prodname'] ?? '',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        bookPrice,
                        style: const TextStyle(
                            fontSize: 14, color: Colors.red, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:get/get.dart';
// import 'cart_controller.dart';

// class ProductDetailScreen extends StatelessWidget {
//   final Map<String, dynamic> product;
//   const ProductDetailScreen({Key? key, required this.product}) : super(key: key);

//   Future<List<QueryDocumentSnapshot>> fetchAllBooksExceptCurrent() async {
//     final snap = await FirebaseFirestore.instance
//         .collection('image_products')
//         .where('prodname', isNotEqualTo: product['prodname'])
//         .limit(20)
//         .get();
//     return snap.docs;
//   }

//   Future<List<QueryDocumentSnapshot>> fetchBooksBySameAuthor() async {
//     final snap = await FirebaseFirestore.instance
//         .collection('image_products')
//         .where('authorid', isEqualTo: product['authorid'])
//         .where('prodname', isNotEqualTo: product['prodname'])
//         .limit(10)
//         .get();
//     return snap.docs;
//   }

//   Future<List<QueryDocumentSnapshot>> fetchBooksBySameGenre() async {
//     final snap = await FirebaseFirestore.instance
//         .collection('image_products')
//         .where('genreid', isEqualTo: product['genreid'])
//         .where('prodname', isNotEqualTo: product['prodname'])
//         .limit(10)
//         .get();
//     return snap.docs;
//   }

//   @override
//   Widget build(BuildContext context) {
//     final cartController = Get.find<CartController>();
//     final price = '\$${product['prodprice'] ?? ''}';
//     final productId = product['id'];

//     return Scaffold(
//       appBar: AppBar(
//         title: Text(product['prodname'] ?? 'Product Detail'),
//         backgroundColor: Colors.red.shade600,
//       ),
//       body: ListView(
//         padding: const EdgeInsets.all(16),
//         children: [
//           Container(
//             height: 400,
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(12),
//               boxShadow: const [
//                 BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4))
//               ],
//               image: DecorationImage(
//                 image: NetworkImage(product['image_url'] ?? ''),
//                 fit: BoxFit.cover,
//               ),
//             ),
//           ),
//           const SizedBox(height: 20),
//           Text(product['prodname'] ?? '', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
//           const SizedBox(height: 12),
//           Row(children: [const Icon(Icons.person, color: Colors.red), const SizedBox(width: 6), Text("Author: ${product['authorname'] ?? 'N/A'}")]),
//           const SizedBox(height: 8),
//           Row(children: [const Icon(Icons.book, color: Colors.red), const SizedBox(width: 6), Text("Genre: ${product['genrename'] ?? 'N/A'}")]),
//           const SizedBox(height: 8),
//           Row(children: [const Icon(Icons.category, color: Colors.red), const SizedBox(width: 6), Text("Category: ${product['prodcatname'] ?? 'N/A'}")]),
//           const SizedBox(height: 16),
//           Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
//             const Icon(Icons.description, color: Colors.red),
//             const SizedBox(width: 6),
//             Expanded(child: Text(product['proddescrp'] ?? 'No description')),
//           ]),
//           const SizedBox(height: 20),

//           Obx(() {
//             final index = cartController.cartItems.indexWhere((item) => item['id'] == productId);
//             final quantity = index != -1 ? cartController.cartItems[index]['quantity'] : 0;

//             return Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text('Price: $price', style: const TextStyle(fontSize: 16, color: Colors.red, fontWeight: FontWeight.bold)),
//                 const SizedBox(height: 10),

//                 Container(
//                   padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
//                   decoration: BoxDecoration(
//                     borderRadius: BorderRadius.circular(12),
//                     color: Colors.grey.shade100,
//                   ),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Row(
//                         children: [
//                           IconButton(
//                             icon: const Icon(Icons.remove, size: 24, color: Colors.red),
//                             onPressed: () => cartController.removeFromCart(productId),
//                           ),
//                           Container(
//                             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//                             decoration: BoxDecoration(
//                               color: Colors.white,
//                               borderRadius: BorderRadius.circular(6),
//                               border: Border.all(color: Colors.red),
//                             ),
//                             child: Text(
//                               '$quantity',
//                               style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
//                             ),
//                           ),
//                           IconButton(
//                             icon: const Icon(Icons.add, size: 24, color: Colors.green),
//                             onPressed: () => cartController.addToCart(product),
//                           ),
//                         ],
//                       ),
//                       ElevatedButton.icon(
//                         onPressed: () {
//                           cartController.addToCart(product);
//                           Get.snackbar("Added", "Book added to cart",
//                               snackPosition: SnackPosition.BOTTOM,
//                               backgroundColor: Colors.green.shade100);
//                           Get.toNamed('/cart');
//                         },
//                         icon: const Icon(Icons.shopping_cart_checkout),
//                         label: const Text("Add to Cart"),
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.red,
//                           foregroundColor: Colors.white,
//                           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//                           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//                           textStyle: const TextStyle(fontWeight: FontWeight.bold),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             );
//           }),

//           // const SizedBox(height: 32),
//           // const Text("More Books from This Author", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//           // const SizedBox(height: 12),
//           // _buildBookList(fetchBooksBySameAuthor()),
//           // const SizedBox(height: 32),
//           // const Text("Similar Books in This Genre", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//           // const SizedBox(height: 12),
//           _buildBookList(fetchBooksBySameGenre()),
//           const SizedBox(height: 32),
//           const Text("You May Also Like", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//           const SizedBox(height: 12),
//           _buildBookList(fetchAllBooksExceptCurrent()),
//         ],
//       ),
//     );
//   }

//   Widget _buildBookList(Future<List<QueryDocumentSnapshot>> future) {
//     return FutureBuilder<List<QueryDocumentSnapshot>>(
//       future: future,
//       builder: (context, snapshot) {
//         if (snapshot.connectionState == ConnectionState.waiting) {
//           return const SizedBox(height: 140, child: Center(child: CircularProgressIndicator()));
//         }

//         final books = snapshot.data ?? [];
//         if (books.isEmpty) {
//           return const Padding(
//             padding: EdgeInsets.symmetric(vertical: 20),
//             child: Text("No related books found."),
//           );
//         }

//         return SizedBox(
//           height: 180,
//           child: ListView.separated(
//             scrollDirection: Axis.horizontal,
//             itemCount: books.length,
//             separatorBuilder: (_, __) => const SizedBox(width: 12),
//             itemBuilder: (context, index) {
//               final data = books[index].data() as Map<String, dynamic>;
//               final bookPrice = '\$${data['prodprice'] ?? ''}';

//               return GestureDetector(
//                 onTap: () {
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(builder: (_) => ProductDetailScreen(product: data)),
//                   );
//                 },
//                 child: Container(
//                   width: 120,
//                   decoration: BoxDecoration(
//                     border: Border.all(color: Colors.grey.shade300),
//                     borderRadius: BorderRadius.circular(10),
//                     color: Colors.white,
//                     boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
//                   ),
//                   padding: const EdgeInsets.all(8),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Expanded(
//                         child: ClipRRect(
//                           borderRadius: BorderRadius.circular(6),
//                           child: data['image_url'] != null
//                               ? Image.network(data['image_url'], fit: BoxFit.cover, width: double.infinity)
//                               : const Icon(Icons.image, size: 60),
//                         ),
//                       ),
//                       const SizedBox(height: 6),
//                       Text(
//                         data['prodname'] ?? '',
//                         style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
//                         maxLines: 1,
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                       const SizedBox(height: 4),
//                       Text(
//                         bookPrice,
//                         style: const TextStyle(fontSize: 14, color: Colors.red, fontWeight: FontWeight.w600),
//                       ),
//                     ],
//                   ),
//                 ),
//               );
//             },
//           ),
//         );
//       },
//     );
//   }
// }

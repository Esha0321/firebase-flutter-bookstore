import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:myap/Homepage.dart';
import 'package:myap/Loginpage.dart';
import 'package:myap/reviewform.dart';
import 'product_detail_screen.dart';

class SingleCategoryProductScreen extends StatefulWidget {
  final String categoryId;

  const SingleCategoryProductScreen({super.key, required this.categoryId});

  @override
  State<SingleCategoryProductScreen> createState() =>
      _SingleCategoryProductScreenState();
}

class _SingleCategoryProductScreenState
    extends State<SingleCategoryProductScreen> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });

    if (index == 0) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const Homepage()),
      );
    } else if (index == 1) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
    } else if (index == 2) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => ReviewForm()),
      );
    }
  }

  Future<String> fetchCategoryName() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('productcategory')
          .doc(widget.categoryId.trim())
          .get();

      if (doc.exists) {
        final data = doc.data();
        return data?['catname'] ?? 'Category';
      }
    } catch (e) {
      print('Error fetching category: $e');
    }

    return 'Category';
  }

  Future<List<QueryDocumentSnapshot>> fetchProducts() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('image_products')
        .where('prodcatid', isEqualTo: widget.categoryId)
        .get();
    return snapshot.docs;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: fetchCategoryName(),
      builder: (context, catSnapshot) {
        if (catSnapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final categoryName = catSnapshot.data ?? 'Category';

        return Scaffold(
          appBar: AppBar(
            title: Text(categoryName), // This will be fetched name
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
          ),
          body: FutureBuilder<List<QueryDocumentSnapshot>>(
            future: fetchProducts(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Center(child: Text('Error loading products'));
              }

              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(
                    child: Text('No products found in this category.'));
              }

              final docs = snapshot.data!;

              return ListView.builder(
                padding: const EdgeInsets.all(12.0),
                itemCount: docs.length,
                itemBuilder: (context, index) {
                  final data = docs[index].data() as Map<String, dynamic>;
                  final dynamic rawPrice = data['prodprice'];
                  final String price =
                      rawPrice != null ? '\$${rawPrice.toString()}' : '';

                  return Card(
                    child: ListTile(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProductDetailScreen(product: data),
                          ),
                        );
                      },
                      leading: data['image_url'] != null
                          ? Image.network(data['image_url'],
                              width: 50, height: 50, fit: BoxFit.cover)
                          : const Icon(Icons.image),
                      title: Text(data['prodname'] ?? 'No Title'),
                      subtitle: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 4),
                          Text('Read More'),
                        ],
                      ),
                      trailing: Text(price),
                    ),
                  );
                },
              );
            },
          ),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _selectedIndex,
            selectedItemColor: Colors.red,
            unselectedItemColor: Colors.black,
            onTap: _onItemTapped,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.login),
                label: 'Login',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.reviews),
                label: 'Review',
              ),
            ],
          ),
        );
      },
    );
  }
}

// // ignore_for_file: use_super_parameters

// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:myap/Homepage.dart';
// import 'product_detail_screen.dart';

// class SingleCategoryProductScreen extends StatelessWidget {
//   final String categoryId;


//   const SingleCategoryProductScreen({Key? key, required this.categoryId})
//       : super(key: key);

//   Future<String> fetchCategoryName() async {
//     final snapshot = await FirebaseFirestore.instance
//         .collection('productcategory')
//         .where('catid', isEqualTo: categoryId)
//         .limit(1)
//         .get();

//     if (snapshot.docs.isNotEmpty) {
//       return snapshot.docs.first['catname'] ?? 'Category';
//     }
//     return 'Category';
//   }

//   Future<List<QueryDocumentSnapshot>> fetchProducts() async {
//     final snapshot = await FirebaseFirestore.instance
//         .collection('image_products')
//         .where('prodcatid', isEqualTo: categoryId)
//         .get();
//     return snapshot.docs;
//   }
//   @override
//   Widget build(BuildContext context) {
//     return FutureBuilder<String>(
//       future: fetchCategoryName(),
//       builder: (context, catSnapshot) {
//         if (catSnapshot.connectionState == ConnectionState.waiting) {
//           return const Scaffold(
//               body: Center(child: CircularProgressIndicator()));
//         }

//         final categoryName = catSnapshot.data ?? 'Category';

//         return Scaffold(
//           appBar: AppBar(
//             title: Text(categoryName),
//             backgroundColor: Colors.red,
//         foregroundColor: Colors.white,
//           ),
//           body: FutureBuilder<List<QueryDocumentSnapshot>>(
//             future: fetchProducts(),
//             builder: (context, snapshot) {
//               if (snapshot.hasError) {
//                 return const Center(child: Text('Error loading products'));
//               }

//               if (snapshot.connectionState == ConnectionState.waiting) {
//                 return const Center(child: CircularProgressIndicator());
//               }

//               if (!snapshot.hasData || snapshot.data!.isEmpty) {
//                 return const Center(
//                     child: Text('No products found in this category.'));
//               }

//               final docs = snapshot.data!;

//               return ListView.builder(
//                 padding: const EdgeInsets.all(12.0),
//                 itemCount: docs.length,
//                 itemBuilder: (context, index) {
//                   final data = docs[index].data() as Map<String, dynamic>;

//                   final dynamic rawPrice = data['prodprice'];
//                   final String price =
//                       rawPrice != null ? '\$${rawPrice.toString()}' : '';

//                   return Card(
//                     child: ListTile(
//                       onTap: () {
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (_) => ProductDetailScreen(
//                               product: data,
//                             ),
//                           ),
//                         );
//                       },
//                       leading: data['image_url'] != null
//                           ? Image.network(data['image_url'],
//                               width: 50, height: 50, fit: BoxFit.cover)
//                           : const Icon(Icons.image),
//                       title: Text(data['prodname'] ?? 'No Title'),
//                       subtitle: const Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           SizedBox(height: 4),
//                           Text('Read More'),
//                         ],
//                       ),
//                       trailing: Text(price),
//                     ),
//                   );
//                 },
//               );
//             },
//           ),
   
//         );
//       },
//     );
//   }
  
// }

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:myap/Adminindex.dart';
import 'package:myap/Loginpage.dart';
import 'package:myap/Reviewform.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'cart_controller.dart';
import 'product_detail_screen.dart';
import 'my_drawer.dart';
import 'Checkout_Form_Screen.dart';
import 'package:myap/single-category-product-screen.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:myap/contact_form.dart';

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

String? userEmail;

class _HomepageState extends State<Homepage> {
  void launchWhatsApp() async {
    const phoneNumber = '+9200000000'; // Replace with your WhatsApp number
    final url = Uri.parse('https://wa.me/${phoneNumber.replaceAll('+', '')}');

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not launch WhatsApp')),
      );
    }
  }

  int _selectedIndex = 0;

  final List<Widget> _pages = [
    Container(),
    const LoginPage(),
    ReviewForm(),
    // contact_form(),
    
    
  ];

  List<Map<String, dynamic>> productList = [];
  List<Map<String, dynamic>> filteredList = [];
  List<Map<String, dynamic>> categoryList = [];

  List<String> allGenres = ['All'];
  List<String> allAuthors = ['All'];
  List<String> categoryNames = [];

  String selectedGenre = 'All';
  String selectedAuthor = 'All';
  bool isLoading = true;
  bool isAdmin = false;
  String? userEmail; 

  late PageController bestSellerController;
  final TextEditingController searchController = TextEditingController();
  Timer? autoScrollTimer;

  final cartController = Get.find<CartController>();

  @override
  void initState() {
    super.initState();
    checkLoginStatus();
    checkIfAdmin();

    bestSellerController = PageController(viewportFraction: 0.99); // or 0.9

    fetchCategories();
    fetchProducts();
  }

  Future<void> checkIfAdmin() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      isAdmin = prefs.getBool('isAdmin') ?? false;
    });
  }

  void checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      userEmail = prefs.getString('email');
    });
  }
void logout() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.clear(); // session clear

  final cartController = Get.find<CartController>();
  cartController.clearCart(); // ✅ ye line ensure kare cart empty ho jaye

  Get.offAllNamed('/login');
}

  void fetchProducts() async {
    final snapshot =
        await FirebaseFirestore.instance.collection('image_products').get();
    final products = snapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return data;
    }).toList();

    final genres =
        products.map((e) => e['genrename']?.toString() ?? '').toSet().toList();
    final authors =
        products.map((e) => e['authorname']?.toString() ?? '').toSet().toList();

    setState(() {
      productList = products;
      filteredList = products;
      allGenres = ['All', ...genres];
      allAuthors = ['All', ...authors];
    });

    autoScrollTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (bestSellerController.hasClients && bestSellers.length > 1) {
        final next = (bestSellerController.page ?? 0).round() + 1;
        bestSellerController.animateToPage(
          next % bestSellers.length,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  void fetchCategories() async {
    final snapshot =
        await FirebaseFirestore.instance.collection('productcategory').get();

    setState(() {
      categoryList = snapshot.docs
          .map((doc) => {
                'catid': doc['catid'],
                'catname': doc['catname'],
              })
          .toList();
      isLoading = false;
    });
  }

  void searchProducts(String query) {
    final lower = query.toLowerCase();
    setState(() {
      filteredList = productList.where((p) {
        final name = (p['prodname'] ?? '').toString().toLowerCase();
        final author = (p['authorname'] ?? '').toString().toLowerCase();
        final genre = (p['genrename'] ?? '').toString().toLowerCase();
        final price = (p['prodprice'] ?? '').toString().toLowerCase();
        return name.contains(lower) ||
            author.contains(lower) ||
            genre.contains(lower) ||
            price.contains(lower);
      }).toList();
    });
  }

  void applyFilters() {
    setState(() {
      filteredList = productList.where((product) {
        final matchGenre =
            selectedGenre == 'All' || product['genrename'] == selectedGenre;
        final matchAuthor =
            selectedAuthor == 'All' || product['authorname'] == selectedAuthor;
        return matchGenre && matchAuthor;
      }).toList();
    });
  }

  List<Map<String, dynamic>> get bestSellers => productList
      .where((p) => (p['prodcatname']?.toLowerCase() == 'best sellers'))
      .toList();

  int getCrossAxisCount(double width) {
    if (width >= 1000) return 4;
    if (width >= 800) return 3;
    return 2;
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Widget buildSearchBox() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(30),
          ),
          child: TextField(
            controller: searchController,
            onChanged: searchProducts,
            decoration: const InputDecoration(
              icon: Icon(Icons.search, color: Colors.red),
              hintText: 'Search by title, author, genre or price...',
              border: InputBorder.none,
            ),
          ),
        ),
      ],
    );
  }

  void showCartPopup() {
      final cartController = Get.find<CartController>(); //
    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (context) {
        return Align(
          alignment: Alignment.centerRight,
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: MediaQuery.of(context).size.width < 600
                  ? MediaQuery.of(context).size.width * 0.85
                  : 400,
              height: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 10,
                  )
                ],
              ),
              padding: const EdgeInsets.all(16),
              child: Obx(() {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.shopping_cart, color: Colors.red),
                        const SizedBox(width: 8),
                        const Text(
                          'Cart Summary',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const Spacer(),
IconButton(
  icon: const Icon(Icons.close),
  onPressed: () => Navigator.pop(context),
),


                      ],
                    ),
                    const Divider(),
                    Expanded(
                      child: cartController.cartItems.isEmpty
                          ? const Center(child: Text("Cart is empty"))
                          : ListView.separated(
                              itemCount: cartController.cartItems.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final item = cartController.cartItems[index];
                                return Container(
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade100,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  padding: const EdgeInsets.all(8),
                                  child: Row(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: Image.network(
                                          item['image_url'] ?? '',
                                          width: 50,
                                          height: 60,
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error,
                                                  stackTrace) =>
                                              const Icon(Icons.image, size: 50),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(item['prodname'] ?? '',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                    fontWeight:
                                                        FontWeight.bold)),
                                            const SizedBox(height: 4),
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Text(
                                                  "\$${item['prodprice'] ?? ''}",
                                                  style: const TextStyle(
                                                      fontSize: 14,
                                                      color: Colors.red),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          border: Border.all(
                                              color: Colors.grey.shade300),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            IconButton(
                                              icon: const Icon(Icons.remove,
                                                  size: 18),
                                              onPressed: () => cartController
                                                  .removeFromCart(item['id']),
                                            ),
                                            Text(
                                              '${item['quantity']}',
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.bold),
                                            ),
                                            IconButton(
                                              icon: const Icon(Icons.add,
                                                  size: 18),
                                              onPressed: () => cartController
                                                  .addToCart(item),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Total:",
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16)),
                        Text(
                            "\$${cartController.totalAmount.toStringAsFixed(2)}",
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.check_circle),
                        label: const Text("Proceed to Order"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          textStyle:
                              const TextStyle(fontWeight: FontWeight.bold),
                        ),
                    onPressed: () {
  final cartController = Get.find<CartController>();

  if (cartController.cartItems.isEmpty) {
    Get.snackbar(
      "Cart is empty",
      "Please add a book first before proceeding.",
      backgroundColor: Colors.red,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
    );
  } else {
    Navigator.pop(context);
    Get.to(() => const CheckoutFormScreen());
  }
},

                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: (_selectedIndex == 0) // Show AppBar ONLY on home tab
      ? (isAdmin
          ? AppBar(
              title: const Text(""),
              backgroundColor: Colors.red,
              actions: [
                IconButton(
                  icon: const Icon(Icons.dashboard),
                  onPressed: () => Get.to(() => const Adminindex()),
                ),
              ],
            )
          : userEmail == null
              ? AppBar(
                  backgroundColor: Colors.red,
                  title: const Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      // ClipOval(
                      //   child: Image.asset(
                      //     'image/logo.png',
                      //     height: 40,
                      //     width: 40,
                      //     fit: BoxFit.cover,
                      //   ),
                      // ),
                    ],
                  ),
                  actions: [
                    Obx(() {
                      return Stack(
                        children: [
                       IconButton(
  icon: const Icon(Icons.shopping_cart),
  onPressed: () async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    final email = prefs.getString('email') ?? '';

    if (!isLoggedIn || email.isEmpty) {
      Get.snackbar(
        'Login Required',
        'Please login to view your cart.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } else {
      showCartPopup(); 
    }
  },
),

                          if (cartController.totalQuantity > 0)
                            Positioned(
                              right: 4,
                              top: 4,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  '${cartController.totalQuantity}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.red,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    }),
                  ],
                )
              : null)
      : null, // ✅ No AppBar on LoginPage or ReviewForm

      // appBar: isAdmin
      //     ? AppBar(
      //         title: const Text(""),
      //         backgroundColor: Colors.red,
      //         actions: [
      //           IconButton(
      //             icon: const Icon(Icons.dashboard),
      //             onPressed: () => Get.to(() => const Adminindex()),
      //           ),
      //         ],
      //       )
      //     : userEmail == null
      //         ? AppBar(
      //             backgroundColor: Colors.red,
      //             title: Row(
      //               mainAxisAlignment: MainAxisAlignment.start,
      //               children: [
      //                 ClipOval(
      //                   child: Image.asset(
      //                     'image/logo.png',
      //                     height: 40,
      //                     width: 40,
      //                     fit: BoxFit.cover,
      //                   ),
      //                 ),
      //               ],
      //             ),
      //             actions: [
      //               Obx(() {
      //                 return Stack(
      //                   children: [
      //                     IconButton(
      //                       icon: const Icon(Icons.shopping_cart),
      //                       onPressed: showCartPopup,
      //                     ),
      //                     if (cartController.totalQuantity > 0)
      //                       Positioned(
      //                         right: 4,
      //                         top: 4,
      //                         child: Container(
      //                           padding: const EdgeInsets.all(4),
      //                           decoration: const BoxDecoration(
      //                             color: Colors.white,
      //                             shape: BoxShape.circle,
      //                           ),
      //                           child: Text(
      //                             '${cartController.totalQuantity}',
      //                             style: const TextStyle(
      //                               fontSize: 12,
      //                               color: Colors.red,
      //                               fontWeight: FontWeight.bold,
      //                             ),
      //                           ),
      //                         ),
      //                       ),
      //                   ],
      //                 );
      //               }),
      //             ],
      //           )
      //         : null,
      drawer: (isAdmin || userEmail != null) ? null : const MyDrawer(),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildSearchBox(),
                  const SizedBox(height: 12),

                  /// 🔁 Carousel
                  CarouselSlider(
                    options: CarouselOptions(
                      height: 200,
                      autoPlay: true,
                      enlargeCenterPage: true,
                      viewportFraction: 1.0,
                      aspectRatio: 16 / 9,
                      autoPlayInterval: const Duration(seconds: 3),
                      autoPlayAnimationDuration:
                          const Duration(milliseconds: 800),
                      autoPlayCurve: Curves.fastOutSlowIn,
                    ),
                    items: bannerImages.map((url) {
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          url,
                          fit: BoxFit.cover,
                          width: double.infinity,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),

                  /// 🔁 Categories
                  SizedBox(
                    height: 50,
                    child: isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: categoryList.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 10),
                            itemBuilder: (context, index) {
                              final category = categoryList[index];
                              return GestureDetector(
                                onTap: () {
                                  Get.to(() => SingleCategoryProductScreen(
                                        categoryId:
                                            category['catid'].toString(),
                                      ));
                                },
                                child: Chip(
                                  backgroundColor: Colors.red,
                                  label: Text(
                                    category['catname'] ?? '',
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                  avatar: const Icon(Icons.menu_book,
                                      color: Colors.white, size: 18),
                                ),
                              );
                            },
                          ),
                  ),
                  const SizedBox(height: 20),

                  /// 🔁 Best Sellers
                  if (bestSellers.isNotEmpty) ...[
                    const Text("Best Sellers",
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 18)),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 300,
                      child: PageView.builder(
                        controller: bestSellerController,
                        itemCount: bestSellers.length,
                        itemBuilder: (context, index) {
                          final product = bestSellers[index];
                          return GestureDetector(
                            onTap: () => Get.to(
                                () => ProductDetailScreen(product: product)),
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 4.0),
                              child: BookCard(
                                product: product,
                                onAdded: showCartPopup,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),

                  /// 🔁 Filters
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButton<String>(
                          value: selectedGenre,
                          isExpanded: true,
                          onChanged: (value) {
                            selectedGenre = value!;
                            applyFilters();
                          },
                          items: allGenres
                              .map((g) =>
                                  DropdownMenuItem(value: g, child: Text(g)))
                              .toList(),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButton<String>(
                          value: selectedAuthor,
                          isExpanded: true,
                          onChanged: (value) {
                            selectedAuthor = value!;
                            applyFilters();
                          },
                          items: allAuthors
                              .map((a) =>
                                  DropdownMenuItem(value: a, child: Text(a)))
                              .toList(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  /// 🔁 All Books
                  const Text("All Books",
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  const SizedBox(height: 10),
                  GridView.builder(
                    itemCount: filteredList.length,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: getCrossAxisCount(width),
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.58,
                    ),
                    itemBuilder: (context, index) {
                      final product = filteredList[index];
                      return GestureDetector(
                        onTap: () =>
                            Get.to(() => ProductDetailScreen(product: product)),
                        child:
                            BookCard(product: product, onAdded: showCartPopup),
                      );
                    },
                  )
                ],
              ),
            ),
          ),
          if (userEmail == null) const LoginPage(),
          ReviewForm(),
        ],
      ),
     bottomNavigationBar: BottomNavigationBar(
  type: BottomNavigationBarType.fixed,
  selectedItemColor: Colors.red,
  unselectedItemColor: Colors.black,
  currentIndex: _selectedIndex,
  onTap: (index) async {
    // WhatsApp index is always last
    final whatsappIndex = userEmail == null ? 3 : 2;

    if (index == whatsappIndex) {
      launchWhatsApp();
    } else if (userEmail == null && index == 1) {
      // Login navigation
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => const LoginPage(),
          fullscreenDialog: true,
        ),
      );
      checkLoginStatus(); // Update email after login
      setState(() {
        _selectedIndex = 0;
      });
    } else if ((userEmail != null && index == 1) || (userEmail == null && index == 2)) {
      // ReviewForm
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => ReviewForm(),
          fullscreenDialog: true,
        ),
      );
      setState(() {
        _selectedIndex = 0;
      });
    } else {
      setState(() {
        _selectedIndex = index;
      });
    }
  },
  items: [
    const BottomNavigationBarItem(
      icon: Icon(Icons.home),
      label: 'Home',
    ),
    if (userEmail == null)
      const BottomNavigationBarItem(
        icon: Icon(Icons.login),
        label: 'Login',
      ),
    const BottomNavigationBarItem(
      icon: Icon(Icons.reviews),
      label: 'Review',
    ),
    const BottomNavigationBarItem(
      icon: FaIcon(FontAwesomeIcons.whatsapp),
      label: 'WhatsApp',
    ),
  ],
),

    );
  }
}

class BookCard extends StatelessWidget {
  final Map<String, dynamic> product;
  final VoidCallback onAdded;

  const BookCard({super.key, required this.product, required this.onAdded});

  @override
  Widget build(BuildContext context) {
    final cartController = Get.find<CartController>();

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product Image
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            child: Image.network(
              product['image_url'] ?? '',
              height: 160,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.broken_image, size: 160),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product['prodname'] ?? '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 1),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "\$${product['prodprice'] ?? ''}",
                      style: const TextStyle(fontSize: 14, color: Colors.red),
                    ),
                    IconButton(
                      icon:
                          const Icon(Icons.favorite_border, color: Colors.red),
                      onPressed: () async {
                        final prefs = await SharedPreferences.getInstance();
                        final email = prefs.getString('email') ?? '';
                        final isLoggedIn = prefs.getBool('isLoggedIn') ?? false;

                        if (!isLoggedIn || email.isEmpty) {
                          Get.snackbar(
                            'Login Required',
                            'Please login to add to wishlist.',
                            backgroundColor: Colors.red,
                            colorText: Colors.white,
                            snackPosition: SnackPosition.BOTTOM,
                          );
                          return;
                        }

                        final encodedEmail = email
                            .replaceAll('.', '_dot_')
                            .replaceAll('@', '_at_');
                        final docRef = FirebaseFirestore.instance
                            .collection('wishlists')
                            .doc(encodedEmail);
                        await docRef.set(
                            {'createdAt': FieldValue.serverTimestamp()},
                            SetOptions(merge: true));

                        final booksRef = docRef.collection('books');

                        final existing = await booksRef
                            .where('prodname', isEqualTo: product['prodname'])
                            .limit(1)
                            .get();

                        if (existing.docs.isNotEmpty) {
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
                          'prodname': product['prodname'] ?? '',
                          'prodprice': product['prodprice']?.toString() ?? '',
                          'prodimage': product['image_url'] ?? '',
                          'timestamp': FieldValue.serverTimestamp(),
                        });

                        Get.snackbar(
                          'Wishlist',
                          'Book added to wishlist!',
                          backgroundColor: Colors.red,
                          colorText: Colors.white,
                          snackPosition: SnackPosition.BOTTOM,
                        );
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 2),

                // Add to Cart Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      final prefs = await SharedPreferences.getInstance();
                      final userEmail = prefs.getString('email') ?? '';

                      if (userEmail.isEmpty) {
                        Get.snackbar(
                          "Login Required",
                          "Please login to add item to cart.",
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: Colors.red,
                          colorText: Colors.white,
                          icon: const Icon(Icons.warning, color: Colors.white),
                          margin: const EdgeInsets.all(12),
                          duration: const Duration(seconds: 3),
                        );
                        return;
                      }

                      cartController.addToCart(product);

                      Get.snackbar(
                        "Added",
                        "Book added to cart successfully!",
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: Colors.red,
                        colorText: Colors.white,
                        icon:
                            const Icon(Icons.check_circle, color: Colors.white),
                        margin: const EdgeInsets.all(12),
                        duration: const Duration(seconds: 3),
                      );

                      onAdded();
                    },
                    style:
                        ElevatedButton.styleFrom(backgroundColor: Colors.red),
                    icon: const Icon(Icons.shopping_cart, color: Colors.white),
                    label: const Text("Add to Cart",
                        style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

final List<String> bannerImages = [
  'assets/image/banner.png',
  'assets/image/banner2.png',
];

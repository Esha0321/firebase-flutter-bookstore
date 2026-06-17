import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'cart_controller.dart';
import 'checkout_form_screen.dart';

class CartScreen extends StatelessWidget {
  final CartController cartController = Get.put(CartController());

  CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Your Cart"),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
      body: Obx(() {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Expanded(
                child: cartController.cartItems.isEmpty
                    ? const Center(child: Text("Your cart is empty"))
                    : ListView.separated(
                        itemCount: cartController.cartItems.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final item = cartController.cartItems[index];
                          return Container(
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.all(8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // 📚 Book Image
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    item['image_url'] ?? '',
                                    width: 50,
                                    height: 60,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) =>
                                        const Icon(Icons.image, size: 50),
                                  ),
                                ),
                                const SizedBox(width: 10),

                                // 📚 Book Name + Delete Button
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              item['prodname'] ?? '',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.delete_outline, color: Colors.red),
                                            tooltip: "Remove from cart",
                                            onPressed: () {
                                              cartController.cartItems.removeAt(index);
                                              cartController.cartItems.refresh(); // UI refresh
                                              Get.snackbar(
                                                "Removed",
                                                "Book removed from cart.",
                                                backgroundColor: Colors.red,
                                                colorText: Colors.white,
                                                snackPosition: SnackPosition.BOTTOM,
                                              );
                                            },
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),

                                      // 💲 Price + Wishlist Button
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            "\$${item['prodprice'] ?? ''}",
                                            style: const TextStyle(fontSize: 14, color: Colors.red),
                                          ),
                                          // IconButton(
                                          //   icon: const Icon(Icons.favorite_border, color: Colors.red),
                                          //   onPressed: () async {
                                          //     final prefs = await SharedPreferences.getInstance();
                                          //     final email = prefs.getString('email') ?? '';

                                          //     if (email.isEmpty) {
                                          //       Get.snackbar(
                                          //         'Login Required',
                                          //         'Please login to add to wishlist.',
                                          //         backgroundColor: Colors.red,
                                          //         colorText: Colors.white,
                                          //         snackPosition: SnackPosition.BOTTOM,
                                          //         icon: const Icon(Icons.warning, color: Colors.white),
                                          //       );
                                          //       return;
                                          //     }

                                          //     final bookId = item['id'] ?? DateTime.now().millisecondsSinceEpoch.toString();

                                          //     await FirebaseFirestore.instance
                                          //         .collection('wishlists')
                                          //         .doc(email)
                                          //         .collection('books')
                                          //         .doc(bookId)
                                          //         .set({
                                          //       'prodname': item['prodname'],
                                          //       'prodprice': item['prodprice'],
                                          //       'prodimage': item['image_url'],
                                          //       'timestamp': FieldValue.serverTimestamp(),
                                          //     });

                                          //     Get.snackbar(
                                          //       'Wishlist',
                                          //       'Book added to wishlist!',
                                          //       backgroundColor: Colors.red,
                                          //       colorText: Colors.white,
                                          //       snackPosition: SnackPosition.BOTTOM,
                                          //       icon: const Icon(Icons.check_circle, color: Colors.white),
                                          //     );
                                          //   },
                                          // ),
                                        ],
                                      )
                                    ],
                                  ),
                                ),

                                // 🔢 Quantity Control
                                Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: Colors.grey.shade300),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.remove, size: 18),
                                        onPressed: () => cartController.removeFromCart(item['id']),
                                      ),
                                      Text(
                                        '${item['quantity']}',
                                        style: const TextStyle(fontWeight: FontWeight.bold),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.add, size: 18),
                                        onPressed: () => cartController.addToCart(item),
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

              // 🧾 Total
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Total:",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  Text(
                    "\$${cartController.totalAmount.toStringAsFixed(2)}",
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // ✅ Proceed Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.check_circle),
                  label: const Text("Proceed to Order"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    textStyle: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  onPressed: () {
                    if (cartController.cartItems.isEmpty) {
                      Get.snackbar(
                        "Cart is empty",
                        "Please add a book first before proceeding.",
                        backgroundColor: Colors.red,
                        colorText: Colors.white,
                        snackPosition: SnackPosition.BOTTOM,
                      );
                    } else {
                      Navigator.pop(context); // pop current screen
                      Get.to(() => const CheckoutFormScreen());
                    }
                  },
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

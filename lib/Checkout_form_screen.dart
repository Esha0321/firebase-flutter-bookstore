import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:myap/cart_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'order_success_screen.dart';

class CheckoutFormScreen extends StatefulWidget {
  const CheckoutFormScreen({super.key});
  
  @override
  State<CheckoutFormScreen> createState() => _CheckoutFormScreenState();
}

class _CheckoutFormScreenState extends State<CheckoutFormScreen> {
  final _checkoutformKey = GlobalKey<FormState>();
  final CartController cartController = Get.find();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController cityController = TextEditingController();

  final String paymentMethod = 'Cash on Delivery';

void placeOrder() async {
  if (_checkoutformKey.currentState!.validate()) {
    try {
      // Generate a unique tracking number
      String trackingNumber = DateTime.now().millisecondsSinceEpoch.toString();

      // Add order to Firestore
      await FirebaseFirestore.instance.collection('orders').add({
        'name': nameController.text,
        'email': emailController.text,
        'address': addressController.text,
        'city': cityController.text,
        'phone': phoneController.text,
        'paymentMethod': paymentMethod,
        'totalAmount': cartController.totalAmount,
        'cartItems': cartController.cartItems
            .map((item) => {
                  'id': item['id'],
                  'prodname': item['prodname'],
                  'prodprice': item['prodprice'],
                  'image_url': item['image_url'],
                  'quantity': item['quantity'],
                })
            .toList(),
        'timestamp': FieldValue.serverTimestamp(),
        'trackingNumber': trackingNumber, // Store tracking number
      });

      // Store tracking number in SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('currentTrackingNumber', trackingNumber);

      // Clear the cart
      cartController.clearCart();

      // Navigate to the order success screen with tracking number

Get.toNamed('/success/$trackingNumber');
      // Get.to(() => OrderSuccessScreen(trackingNumber: trackingNumber));
    } catch (e) {
      Get.snackbar("Error", "Order failed: $e");
    }
  }
}
  // void placeOrder() async {
  //   if (_checkoutformKey.currentState!.validate()) {
  //     try {
  //       // Generate a unique tracking number
  //       String trackingNumber = DateTime.now().millisecondsSinceEpoch.toString();

  //       // Add order to Firestore
  //       await FirebaseFirestore.instance.collection('orders').add({
  //         'name': nameController.text,
  //         'email': emailController.text,
  //         'address': addressController.text,
  //         'city': cityController.text,
  //         'phone': phoneController.text,
  //         'paymentMethod': paymentMethod,
  //         'totalAmount': cartController.totalAmount,
  //         'cartItems': cartController.cartItems
  //             .map((item) => {
  //                   'id': item['id'],
  //                   'prodname': item['prodname'],
  //                   'prodprice': item['prodprice'],
  //                   'image_url': item['image_url'],
  //                   'quantity': item['quantity'],
  //                 })
  //             .toList(),
  //         'timestamp': FieldValue.serverTimestamp(),
  //         'trackingNumber': trackingNumber, // Store tracking number
  //       });

  //       // Store tracking number in SharedPreferences
  //       final prefs = await SharedPreferences.getInstance();
  //       await prefs.setString('currentTrackingNumber', trackingNumber);

  //       // Clear the cart
  //       cartController.clearCart();

  //       // Navigate to the order success screen
  //       Get.to(() => const OrderSuccessScreen());
  //     } catch (e) {
  //       Get.snackbar("Error", "Order failed: $e");
  //     }
  //   }
  // }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    TextInputType inputType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: inputType,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          filled: true,
          fillColor: Colors.grey.shade100,
        ),
        validator: validator,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Checkout"),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _checkoutformKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.person, color: Colors.red),
                    SizedBox(width: 8),
                    Text("Customer Details",
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 20),
                _buildTextField(
                  label: "Full Name",
                  controller: nameController,
                  validator: (value) =>
                      value!.isEmpty ? "Enter your name" : null,
                ),
                _buildTextField(
                  label: "Email Address",
                  controller: emailController,
                  inputType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Enter email';
                    if (!RegExp(r'^[\w-.]+@([\w-]+\.)+[\w]{2,4}$')
                        .hasMatch(value)) {
                      return 'Enter a valid email';
                    }
                    return null;
                  },
                ),
          _buildTextField(
  label: "Phone Number",
  controller: phoneController,
  inputType: TextInputType.phone,
  validator: (value) {
    if (value == null || value.isEmpty) return "Enter phone number";
    if (!RegExp(r'^\d{11}$').hasMatch(value)) {
      return "Phone number must be exactly 11 digits";
    }
    return null;
  },
),

                _buildTextField(
                  label: "Address",
                  controller: addressController,
                  validator: (value) => value!.isEmpty ? "Enter address" : null,
                ),
                _buildTextField(
                  label: "City",
                  controller: cityController,
                  validator: (value) => value!.isEmpty ? "Enter city" : null,
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.grey.shade100,
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.payment, color: Colors.red),
                      SizedBox(width: 8),
                      Text("Payment Method: Cash on Delivery",
                          style: TextStyle(fontSize: 16)),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.check_circle),
                    label: const Text(
                      "Place Order",
                      style: TextStyle(fontSize: 18),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: placeOrder,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

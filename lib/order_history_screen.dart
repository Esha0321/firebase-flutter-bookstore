import 'package:flutter/material.dart';
 import 'package:get/get.dart';
 import 'package:cloud_firestore/cloud_firestore.dart';
 import 'package:myap/track_order_screen.dart';
 import 'package:shared_preferences/shared_preferences.dart';


class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
             leading: IconButton(
    icon: const Icon(Icons.arrow_back),
    onPressed: () {
      Navigator.pop(context);
    },
  ),
        title: const Text('Order History'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<QuerySnapshot>(
        future: _getUserOrders(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No orders found'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final order = snapshot.data!.docs[index];
              return OrderCard(order: order);
            },
          );
        },
      ),
    );
  }

  Future<QuerySnapshot> _getUserOrders() async {
    final prefs = await SharedPreferences.getInstance();
    final userEmail = prefs.getString('email') ?? '';

  //  return FirebaseFirestore.instance
  //   .collection('orders')
  //   .where('email', isEqualTo: userEmail)
  //   .where('orderStatus', isNotEqualTo: 'Cancelled') // 👈 Filter out cancelled orders
  //   .orderBy('orderStatus') // 👈 Required for Firestore indexing when using isNotEqualTo
  //   .orderBy('timestamp', descending: true)
  //   .get();

    return FirebaseFirestore.instance
        .collection('orders')
        .where('email', isEqualTo: userEmail)
        .orderBy('timestamp', descending: true)
        .get();
  }
}

// class OrderCard extends StatelessWidget {
//   final QueryDocumentSnapshot order;

//   const OrderCard({super.key, required this.order});

//   @override
//   Widget build(BuildContext context) {
//     final name = order['name'] ?? 'N/A';
//     final email = order['email'] ?? 'N/A';
//     final phone = order['phone'] ?? 'N/A';
//     final address = order['address'] ?? 'N/A';
//     final city = order['city'] ?? 'N/A';
//     final timestamp = order['timestamp'] as Timestamp?;
//     final totalAmount = order['totalAmount'] ?? 0.0;
//     final paymentMethod = order['paymentMethod'] ?? 'N/A';
//     final cartItems = order['cartItems'] as List<dynamic>? ?? [];
//     // final orderStatus = order['orderStatus'] ?? 'Pending';
//     final orderStatus = order.data().toString().contains('orderStatus') 
//   ? order['orderStatus'] 
//   : 'Pending';

//     final date = timestamp != null ? timestamp.toDate() : DateTime.now();

//     return Card(
//       margin: const EdgeInsets.only(bottom: 16),
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       elevation: 4,
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               'Date: ${date.day}/${date.month}/${date.year} - ${date.hour}:${date.minute.toString().padLeft(2, '0')}',
//               style: TextStyle(color: Colors.grey[600]),
//             ),
//             const Divider(height: 20),

//             /// Name, Email, Phone
//             Text('Name: $name'),
//             Text('Email: $email'),
//             Text('Phone: $phone'),
//             const SizedBox(height: 8),

//             /// Address
//             Text('Address: $address'),
//             Text('City: $city'),
//             const SizedBox(height: 8),

//             /// Total + Payment Method
//             Text('Total Amount: \$${totalAmount.toStringAsFixed(2)}'),
//             Text('Payment Method: $paymentMethod'),
//             const SizedBox(height: 8),

//             Text('Status: $orderStatus', style: const TextStyle(fontWeight: FontWeight.bold)),

//             const SizedBox(height: 12),

//             /// Cart Items
//             if (cartItems.isNotEmpty) ...[
//               const Text('Items:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
//               const SizedBox(height: 6),
//               ...cartItems.map((item) {
//                 final title = item['prodname'] ?? 'Unnamed Book';
//                 final quantity = item['quantity'] ?? 1;
//                 final price = double.tryParse(item['prodprice'].toString()) ?? 0.0;
//                 return Padding(
//                   padding: const EdgeInsets.symmetric(vertical: 2),
//                   child: Text('- $title (x$quantity) @ \$${price.toStringAsFixed(2)}'),
//                 );
//               }).toList(),
//             ] else
//               const Text('No items in order'),

//             const SizedBox(height: 16),

//             /// Buttons
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 /// Cancel Order Button
//                 ElevatedButton(
//                   onPressed: (orderStatus == 'Cancelled' || orderStatus == 'Completed')
//                       ? null
//                       : () async {
//                           final confirm = await showDialog<bool>(
//                             context: context,
//                             builder: (_) => AlertDialog(
//                               title: const Text('Cancel Order'),
//                               content: const Text('Are you sure you want to cancel this order?'),
//                               actions: [
//                                 TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('No')),
//                                 TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Yes')),
//                               ],
//                             ),
//                           );

//                           if (confirm == true) {
//                             await FirebaseFirestore.instance
//                                 .collection('orders')
//                                 .doc(order.id)
//                                 .update({'orderStatus': 'Cancelled'});

//                             Get.snackbar('Order Cancelled', 'Your order has been cancelled.',
//                                 backgroundColor: Colors.red[100],
//                                 colorText: Colors.red[800],
//                                 snackPosition: SnackPosition.BOTTOM);
//                           }
//                         },
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.redAccent,
//                     foregroundColor: Colors.white,
//                   ),
//                   child: const Text('Cancel Order'),
//                 ),

//                 /// Track Order Button
//                 ElevatedButton(
//                   onPressed: () {
//                     Get.to(() => const TrackOrderScreen());
//                   },
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.red,
//                     foregroundColor: Colors.white,
//                   ),
//                   child: const Text('Track Order'),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

class OrderCard extends StatelessWidget {
  final QueryDocumentSnapshot order;

  const OrderCard({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final name = order['name'] ?? 'N/A';
    final email = order['email'] ?? 'N/A';
    final phone = order['phone'] ?? 'N/A';
    final address = order['address'] ?? 'N/A';
    final city = order['city'] ?? 'N/A';
    final timestamp = order['timestamp'] as Timestamp?;
    // final trackingNumber = order['trackingNumber'] ?? 'N/A';
    final totalAmount = order['totalAmount'] ?? 0.0;
    final paymentMethod = order['paymentMethod'] ?? 'N/A';
    final cartItems = order['cartItems'] as List<dynamic>? ?? [];

    final date = timestamp != null
        ? timestamp.toDate()
        : DateTime.now();

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Date: ${date.day}/${date.month}/${date.year} - ${date.hour}:${date.minute.toString().padLeft(2, '0')}',
              style: TextStyle(color: Colors.grey[600]),
            ),
            const Divider(height: 20),

            /// Name, Email, Phone
            Text('Name: $name'),
            Text('Email: $email'),
            Text('Phone: $phone'),
            const SizedBox(height: 8),

            /// Address
            Text('Address: $address'),
            Text('City: $city'),
            const SizedBox(height: 8),

            /// Total + Payment Method
            Text('Total Amount: \$${totalAmount.toStringAsFixed(2)}'),
            Text('Payment Method: $paymentMethod'),
            const SizedBox(height: 12),

            /// Cart Items
            if (cartItems.isNotEmpty) ...[
              const Text(
                'Items:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 6),
              ...cartItems.map((item) {
  final title = item['prodname'] ?? 'Unnamed Book';
  final quantity = item['quantity'] ?? 1;
  final price = double.tryParse(item['prodprice'].toString()) ?? 0.0;
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Text('- $title (x$quantity) @ \$${price.toStringAsFixed(2)}'),
  );
}),

            ] else
              const Text('No items in order'),

            const SizedBox(height: 12),

            /// Track Order Button
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton(
                onPressed: () {
                  Get.toNamed('/track-order/$TrackOrderScreen()');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Track Order'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'track_order_screen.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// class OrderHistoryScreen extends StatelessWidget {
//   const OrderHistoryScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Order History'),
//         backgroundColor: Colors.red,
//         foregroundColor: Colors.white,
//       ),
//       body: FutureBuilder<QuerySnapshot>(
//         future: _getUserOrders(),
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           }
//           if (snapshot.hasError) {
//             return Center(child: Text('Error: ${snapshot.error}'));
//           }
//           if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//             return const Center(child: Text('No orders found'));
//           }

//           return ListView.builder(
//             padding: const EdgeInsets.all(16),
//             itemCount: snapshot.data!.docs.length,
//             itemBuilder: (context, index) {
//               final order = snapshot.data!.docs[index];
//               return OrderCard(order: order);
//             },
//           );
//         },
//       ),
//     );
//   }

//   Future<QuerySnapshot> _getUserOrders() async {
//     final prefs = await SharedPreferences.getInstance();
//     final userEmail = prefs.getString('email') ?? '';

//     return FirebaseFirestore.instance
//         .collection('orders')
//         .where('email', isEqualTo: userEmail)
//         .orderBy('timestamp', descending: true)
//         .get();
//   }
// }

// class OrderCard extends StatelessWidget {
//   final QueryDocumentSnapshot order;

//   const OrderCard({super.key, required this.order});

//   @override
//   Widget build(BuildContext context) {
//     final name = order['name'] ?? 'N/A';
//     final email = order['email'] ?? 'N/A';
//     final phone = order['phone'] ?? 'N/A';
//     final address = order['address'] ?? 'N/A';
//     final city = order['city'] ?? 'N/A';
//     final timestamp = order['timestamp'] as Timestamp?;
//     final trackingNumber = order['trackingNumber'] ?? 'N/A';
//     final totalAmount = order['totalAmount'] ?? 0.0;
//     final paymentMethod = order['paymentMethod'] ?? 'N/A';
//     final cartItems = order['cartItems'] as List<dynamic>? ?? [];

//     final date = timestamp != null
//         ? timestamp.toDate()
//         : DateTime.now();

//     return Card(
//       margin: const EdgeInsets.only(bottom: 16),
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(12),
//       ),
//       elevation: 4,
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             OrderTracking + Timestamp
//             Text(
//               'Order #$trackingNumber',
//               style: const TextStyle(
//                 fontWeight: FontWeight.bold,
//                 fontSize: 18,
//               ),
//             ),
//             Text(
//               'Date: ${date.day}/${date.month}/${date.year} - ${date.hour}:${date.minute.toString().padLeft(2, '0')}',
//               style: TextStyle(color: Colors.grey[600]),
//             ),
//             const Divider(height: 20),

//             /// Name, Email, Phone
//             Text('Name: $name'),
//             Text('Email: $email'),
//             Text('Phone: $phone'),
//             const SizedBox(height: 8),

//             /// Address
//             Text('Address: $address'),
//             Text('City: $city'),
//             const SizedBox(height: 8),

//             /// Total + Payment Method
//             Text('Total Amount: \$${totalAmount.toStringAsFixed(2)}'),
//             Text('Payment Method: $paymentMethod'),
//             const SizedBox(height: 12),

//             /// Cart Items
//             if (cartItems.isNotEmpty) ...[
//               const Text(
//                 'Items:',
//                 style: TextStyle(
//                   fontWeight: FontWeight.bold,
//                   fontSize: 16,
//                 ),
//               ),
//               const SizedBox(height: 6),
//               ...cartItems.map((item) {
//                 final title = item['title'] ?? 'Unnamed Book';
//                 final quantity = item['quantity'] ?? 1;
//                 return Padding(
//                   padding: const EdgeInsets.symmetric(vertical: 2),
//                   child: Text('- $title (x$quantity)'),
//                 );
//               }).toList(),
//             ] else
//               const Text('No items in order'),

//             const SizedBox(height: 12),

//             /// Track Order Button
//             Align(
//               alignment: Alignment.centerRight,
//               child: ElevatedButton(
//                 onPressed: () {
//                   Get.toNamed('/track-order/$trackingNumber');
//                 },
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.red,
//                   foregroundColor: Colors.white,
//                 ),
//                 child: const Text('Track Order'),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// class OrderHistoryScreen extends StatelessWidget {
//   const OrderHistoryScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Order History'),
//         backgroundColor: Colors.red,
//         foregroundColor: Colors.white,
//       ),
//       body: FutureBuilder<QuerySnapshot>(
//         future: _getUserOrders(),
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           }
//           if (snapshot.hasError) {
//             return Center(child: Text('Error: ${snapshot.error}'));
//           }
//           if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//             return const Center(child: Text('No orders found'));
//           }

//           return ListView.builder(
//             padding: const EdgeInsets.all(16),
//             itemCount: snapshot.data!.docs.length,
//             itemBuilder: (context, index) {
//               final order = snapshot.data!.docs[index];
//               return OrderCard(order: order);
//             },
//           );
//         },
//       ),
//     );
//   }

//   Future<QuerySnapshot> _getUserOrders() async {
//     final prefs = await SharedPreferences.getInstance();
//     final userEmail = prefs.getString('email') ?? '';
    
//     return await FirebaseFirestore.instance
//         .collection('orders')
//         .where('email', isEqualTo: userEmail)
//         .orderBy('timestamp', descending: true)
//         .get();
//   }
// }

// class OrderCard extends StatelessWidget {
//   final QueryDocumentSnapshot order;

//   const OrderCard({super.key, required this.order});

//   @override
//   Widget build(BuildContext context) {
//     return Card(
//       margin: const EdgeInsets.only(bottom: 16),
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(
//                   'Order #${order['trackingNumber']}',
//                   style: const TextStyle(
//                     fontWeight: FontWeight.bold,
//                     fontSize: 18,
//                   ),
//                 ),
//                 Chip(
//                   backgroundColor: Colors.green[50],
//                   label: Text(
//                     'Completed',
//                     style: TextStyle(color: Colors.green[800]),
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 8),
//             Text(
//               'Date: ${(order['timestamp'] as Timestamp).toDate()}',
//               style: TextStyle(color: Colors.grey[600]),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               'Total Amount: \$${order['totalAmount']}',
//               style: const TextStyle(
//                 fontWeight: FontWeight.bold,
//                 fontSize: 16,
//               ),
//             ),
//             const SizedBox(height: 12),
//             ElevatedButton(
//               onPressed: () {
//                 Get.toNamed('/track-order/${order['trackingNumber']}');
//               },
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.red,
//                 foregroundColor: Colors.white,
//               ),
//               child: const Text('Track Order'),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AdminOrdersScreen extends StatelessWidget {
  const AdminOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
     appBar: AppBar(
  title: const Text("All Orders"),
  backgroundColor: Colors.red,
           foregroundColor: Colors.white,
),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No orders found"));
          }

          final orders = snapshot.data!.docs;

          return ListView.builder(
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final orderDoc = orders[index];
              final order = orderDoc.data() as Map<String, dynamic>;
              final orderId = orderDoc.id;

              // Safe cartItems extraction
              List<Map<String, dynamic>> items = [];
              if (order.containsKey('cartItems') && order['cartItems'] is List) {
                try {
                  items = List<Map<String, dynamic>>.from(order['cartItems']);
                } catch (e) {
                  items = [];
                }
              }

              final status = order['status'] ?? 'Pending';
              final name = order['name'] ?? 'Unknown';
               final email = order['email'] ?? 'Unknown';
              final phone = order['phone'] ?? 'N/A';
              final address = order['address'] ?? 'N/A';
              final paymentMethod = order['paymentMethod'] ?? 'N/A';

              return Card(
                margin: const EdgeInsets.all(12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("👤 Name: $name", style: const TextStyle(fontWeight: FontWeight.bold)),
                         Text("📧 Email: $email"),
                      Text("📞 Phone: $phone"),
                      Text("📍 Address: $address"),
                      Text("💵 Payment: $paymentMethod"),
                      Text("🚚 Status: $status", style: const TextStyle(color: Colors.blue)),
                      const SizedBox(height: 8),
                      const Text("🛒 Ordered Books:", style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),

                      if (items.isEmpty)
                        const Text("No cart items found.", style: TextStyle(color: Colors.red)),
                      ...items.map((item) => ListTile(
                            leading: item['image_url'] != null
                                ? Image.network(
                                    item['image_url'],
                                    width: 50,
                                    height: 50,
                                    fit: BoxFit.cover,
                                  )
                                : const Icon(Icons.book),
                            title: Text(item['prodname'] ?? 'No name'),
                            subtitle: Text(
                                "Qty: ${item['quantity'] ?? 0} | Price: \$${item['prodprice'] ?? 0}"),
                          )),

                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          ElevatedButton.icon(
                            onPressed: () async {
                              await FirebaseFirestore.instance
                                  .collection('orders')
                                  .doc(orderId)
                                  .update({'status': 'Delivered'});

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Order marked as delivered'),
                                ),
                              );
                            },
                            icon: const Icon(Icons.done),
                            label: const Text("Mark as Delivered"),
                            style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green),
                          ),
                                  ElevatedButton.icon(
                            onPressed: () async {
                              await FirebaseFirestore.instance
                                  .collection('orders')
                                  .doc(orderId)
                                  .update({'status': 'Cancelled'});

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Order Cancelled'),
                                ),
                              );
                            },
                            icon: const Icon(Icons.done),
                            label: const Text("Cancel"),
                            style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange),
                          ),
                        ],
                      ),
                    ],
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


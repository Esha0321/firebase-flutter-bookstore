import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class MyOrdersScreen extends StatelessWidget {
  const MyOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("My Orders"),
      backgroundColor: Colors.red,
        foregroundColor: Colors.white,),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .orderBy('created_at', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text("Something went wrong"));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final orders = snapshot.data!.docs;

          return ListView.builder(
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              final items = order['items'] as List;

              return Card(
                margin: const EdgeInsets.all(10),
                child: ExpansionTile(
                  title: Text(order['name']),
                  subtitle: Text("Status: ${order['status']}"),
                  children: items.map<Widget>((item) {
                    return ListTile(
                      leading: item['image_url'] != null
                          ? Image.network(
                              item['image_url'],
                              width: 50,
                              height: 50,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(Icons.broken_image),
                            )
                          : const Icon(Icons.image_not_supported),
                      title: Text(item['prodname']),
                      subtitle: Text(
                          "Price: ${item['prodprice']} x ${item['quantity']}"),
                    );
                  }).toList(),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

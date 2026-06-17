import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class TrackOrderScreen extends StatefulWidget {
  const TrackOrderScreen({super.key});

  @override
  State<TrackOrderScreen> createState() => _TrackOrderScreenState();
}

class _TrackOrderScreenState extends State<TrackOrderScreen> {
  final TextEditingController _trackingController = TextEditingController();
  DocumentSnapshot? _order;
  bool _isLoading = false;
  String? _errorMessage;

  Future<void> _searchOrder() async {
    setState(() {
      _isLoading = true;
      _order = null;
      _errorMessage = null;
    });

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('orders')
          .where('trackingNumber', isEqualTo: _trackingController.text.trim())
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) {
        setState(() {
          _errorMessage = 'Order not found';
        });
      } else {
        setState(() {
          _order = snapshot.docs.first;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Track Order'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _trackingController,
              decoration: InputDecoration(
                labelText: 'Enter Tracking Number',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: _searchOrder,
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_isLoading)
              const CircularProgressIndicator()
            else if (_errorMessage != null)
              Text(_errorMessage!, style: const TextStyle(color: Colors.red))
            else if (_order != null)
              Expanded(child: OrderStatusTimeline(order: _order!)),
          ],
        ),
      ),
    );
  }
}

class OrderStatusTimeline extends StatelessWidget {
  final DocumentSnapshot order;

  const OrderStatusTimeline({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final data = order.data() as Map<String, dynamic>;

    final status = data.containsKey('status') ? data['status'] : 'Processing';
    // final name = data.containsKey('name') ? data['name'] : 'N/A';
    // final email = data.containsKey('email') ? data['email'] : 'N/A';
    // final address = data.containsKey('address') ? data['address'] : 'N/A';
    // final amount = data.containsKey('totalAmount') ? data['totalAmount'] : 'N/A';
    final tracking = data.containsKey('trackingNumber') ? data['trackingNumber'] : 'N/A';

    final bool isCancelled = status == 'Cancelled';

    final steps = isCancelled
        ? [
            _TimelineStep(
              title: 'Order Placed',
              isCompleted: true,
              icon: Icons.shopping_cart,
            ),
            _TimelineStep(
              title: 'Cancelled',
              isCompleted: true,
              icon: Icons.cancel,
            ),
          ]
        : [
            _TimelineStep(
              title: 'Order Placed',
              isCompleted: true,
              icon: Icons.shopping_cart,
            ),
            _TimelineStep(
              title: 'Processing',
              isCompleted: status != 'Placed',
              icon: Icons.pending_actions,
            ),
            _TimelineStep(
              title: 'Shipped',
              isCompleted: ['Shipped', 'Delivered'].contains(status),
              icon: Icons.local_shipping,
            ),
            _TimelineStep(
              title: 'Delivered',
              isCompleted: status == 'Delivered',
              icon: Icons.check_circle,
            ),
          ];

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isCancelled)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 8),
              color: Colors.red[100],
              child: const Text(
                '⚠️ This order has been cancelled.',
                style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
              ),
            ),
          Card(
            margin: const EdgeInsets.symmetric(vertical: 16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tracking Number: $tracking',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  const SizedBox(height: 8),
                  // Text('Name: $name'),
                  // Text('Email: $email'),
                  // Text('Address: $address'),
                  // Text('Total Amount: Rs. $amount'),
                  const SizedBox(height: 8),
                  Text('Status: $status'),
                  const SizedBox(height: 8),
                  Text('Estimated Delivery: ${_getDeliveryDate(data)}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Order Timeline',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 16),
          Column(
            children: steps.asMap().entries.map((entry) {
              final index = entry.key;
              final step = entry.value;
              return _buildTimelineStep(
                step: step,
                isLast: index == steps.length - 1,
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  String _getDeliveryDate(Map<String, dynamic> data) {
    if (!data.containsKey('timestamp')) return 'N/A';
    final timestamp = data['timestamp'] as Timestamp;
    final deliveryDate = timestamp.toDate().add(const Duration(days: 7));
    return '${deliveryDate.day}/${deliveryDate.month}/${deliveryDate.year}';
  }

  Widget _buildTimelineStep({
    required _TimelineStep step,
    required bool isLast,
  }) {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: step.isCompleted ? Colors.green : Colors.grey,
              ),
              child: Icon(
                step.icon,
                color: Colors.white,
                size: 16,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: Text(
                  step.title,
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
        if (!isLast)
          Container(
            margin: const EdgeInsets.only(left: 11),
            width: 2,
            height: 20,
            color: Colors.grey.shade300,
          ),
      ],
    );
  }
}

// class OrderStatusTimeline extends StatelessWidget {
//   final DocumentSnapshot order;

//   const OrderStatusTimeline({super.key, required this.order});

//   @override
//   Widget build(BuildContext context) {
//     final status = order.data().toString().contains('status')
//     ? order['status']
//     : 'Processing';

//     // final status = order['status'] ?? 'Processing';
//     final steps = [
//       _TimelineStep(
//         title: 'Order Placed',
//         isCompleted: true,
//         icon: Icons.shopping_cart,
//       ),
//       _TimelineStep(
//         title: 'Processing',
//         isCompleted: status != 'Placed',
//         icon: Icons.pending_actions,
//       ),
//       _TimelineStep(
//         title: 'Shipped',
//         isCompleted: ['Shipped', 'Delivered'].contains(status),
//         icon: Icons.local_shipping,
//       ),
//       _TimelineStep(
//         title: 'Delivered',
//         isCompleted: status == 'Delivered',
//         icon: Icons.check_circle,
//       ),
//     ];

//     return SingleChildScrollView(
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Card(
//             margin: const EdgeInsets.symmetric(vertical: 16),
//             child: Padding(
//               padding: const EdgeInsets.all(16),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     'Tracking Number: ${order['trackingNumber']}',
//                     style: const TextStyle(
//                       fontWeight: FontWeight.bold,
//                       fontSize: 18,
//                     ),
//                   ),
//                   const SizedBox(height: 8),
//                   Text('Status: $status'),
//                   const SizedBox(height: 8),
//                   Text('Estimated Delivery: ${_getDeliveryDate()}'),
//                 ],
//               ),
//             ),
//           ),
//           const SizedBox(height: 8),
//           const Text(
//             'Order Timeline',
//             style: TextStyle(
//               fontWeight: FontWeight.bold,
//               fontSize: 18,
//             ),
//           ),
//           const SizedBox(height: 16),
//           Column(
//             children: steps.asMap().entries.map((entry) {
//               final index = entry.key;
//               final step = entry.value;
//               return _buildTimelineStep(
//                 step: step,
//                 isLast: index == steps.length - 1,
//               );
//             }).toList(),
//           ),
//         ],
//       ),
//     );
//   }

//   String _getDeliveryDate() {
//     final timestamp = order['timestamp'] as Timestamp;
//     final deliveryDate = timestamp.toDate().add(const Duration(days: 7));
//     return '${deliveryDate.day}/${deliveryDate.month}/${deliveryDate.year}';
//   }

//   Widget _buildTimelineStep({
//     required _TimelineStep step,
//     required bool isLast,
//   }) {
//     return Column(
//       children: [
//         Row(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Container(
//               width: 24,
//               height: 24,
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 color: step.isCompleted ? Colors.green : Colors.grey,
//               ),
//               child: Icon(
//                 step.icon,
//                 color: Colors.white,
//                 size: 16,
//               ),
//             ),
//             const SizedBox(width: 16),
//             Expanded(
//               child: Padding(
//                 padding: const EdgeInsets.only(bottom: 24),
//                 child: Text(
//                   step.title,
//                   style: const TextStyle(fontSize: 16),
//                 ),
//               ),
//             ),
//           ],
//         ),
//         if (!isLast)
//           Container(
//             margin: const EdgeInsets.only(left: 11),
//             width: 2,
//             height: 20,
//             color: Colors.grey.shade300,
//           ),
//       ],
//     );
//   }
// }

class _TimelineStep {
  final String title;
  final bool isCompleted;
  final IconData icon;

  _TimelineStep({
    required this.title,
    required this.isCompleted,
    required this.icon,
  });
}

// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';

// class TrackOrderScreen extends StatelessWidget {
//   const TrackOrderScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final trackingNumber = Get.parameters['trackingNumber'] ?? '';

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Track Order'),
//         backgroundColor: Colors.red,
//         foregroundColor: Colors.white,
//       ),
//       body: FutureBuilder<QuerySnapshot>(
//         future: FirebaseFirestore.instance
//             .collection('orders')
//             .where('trackingNumber', isEqualTo: trackingNumber)
//             .limit(1)
//             .get(),
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           }
//           if (snapshot.hasError) {
//             return Center(child: Text('Error: ${snapshot.error}'));
//           }
//           if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//             return const Center(child: Text('Order not found'));
//           }

//           final order = snapshot.data!.docs.first;
//           return OrderStatusTimeline(order: order);
//         },
//       ),
//     );
//   }
// }

// class OrderStatusTimeline extends StatelessWidget {
//   final DocumentSnapshot order;

//   const OrderStatusTimeline({super.key, required this.order});

//   @override
//   Widget build(BuildContext context) {
//     final status = order['status'] ?? 'Processing';
//     final steps = [
//       _TimelineStep(
//         title: 'Order Placed',
//         isCompleted: true,
//         icon: Icons.shopping_cart,
//       ),
//       _TimelineStep(
//         title: 'Processing',
//         isCompleted: status != 'Placed',
//         icon: Icons.pending_actions,
//       ),
//       _TimelineStep(
//         title: 'Shipped',
//         isCompleted: ['Shipped', 'Delivered'].contains(status),
//         icon: Icons.local_shipping,
//       ),
//       _TimelineStep(
//         title: 'Delivered',
//         isCompleted: status == 'Delivered',
//         icon: Icons.check_circle,
//       ),
//     ];

//     return Padding(
//       padding: const EdgeInsets.all(16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Card(
//             child: Padding(
//               padding: const EdgeInsets.all(16),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     'Tracking Number: ${order['trackingNumber']}',
//                     style: const TextStyle(
//                       fontWeight: FontWeight.bold,
//                       fontSize: 18,
//                     ),
//                   ),
//                   const SizedBox(height: 8),
//                   Text('Status: $status'),
//                   const SizedBox(height: 8),
//                   Text('Estimated Delivery: ${_getDeliveryDate()}'),
//                 ],
//               ),
//             ),
//           ),
//           const SizedBox(height: 24),
//           const Text(
//             'Order Timeline',
//             style: TextStyle(
//               fontWeight: FontWeight.bold,
//               fontSize: 18,
//             ),
//           ),
//           const SizedBox(height: 16),
//           Column(
//             children: steps.asMap().entries.map((entry) {
//               final index = entry.key;
//               final step = entry.value;
//               return _buildTimelineStep(
//                 step: step,
//                 isLast: index == steps.length - 1,
//               );
//             }).toList(),
//           ),
//         ],
//       ),
//     );
//   }

//   String _getDeliveryDate() {
//     final timestamp = order['timestamp'] as Timestamp;
//     final deliveryDate = timestamp.toDate().add(const Duration(days: 7));
//     return '${deliveryDate.day}/${deliveryDate.month}/${deliveryDate.year}';
//   }

//   Widget _buildTimelineStep({
//     required _TimelineStep step,
//     required bool isLast,
//   }) {
//     return Column(
//       children: [
//         Row(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Container(
//               width: 24,
//               height: 24,
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 color: step.isCompleted ? Colors.green : Colors.grey,
//               ),
//               child: Icon(
//                 step.icon,
//                 color: Colors.white,
//                 size: 16,
//               ),
//             ),
//             const SizedBox(width: 16),
//             Expanded(
//               child: Padding(
//                 padding: const EdgeInsets.only(bottom: 24),
//                 child: Text(
//                   step.title,
//                   style: const TextStyle(
//                     fontSize: 16,
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//         if (!isLast)
//           Container(
//             margin: const EdgeInsets.only(left: 11),
//             width: 2,
//             height: 20,
//             color: Colors.grey.shade300,
//           ),
//       ],
//     );
//   }
// }

// class _TimelineStep {
//   final String title;
//   final bool isCompleted;
//   final IconData icon;

//   _TimelineStep({
//     required this.title,
//     required this.isCompleted,
//     required this.icon,
//   });
// }

// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';

// class TrackOrderScreen extends StatelessWidget {
//   const TrackOrderScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final trackingNumber = Get.parameters['trackingNumber'] ?? '';

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Track Order'),
//         backgroundColor: Colors.red,
//         foregroundColor: Colors.white,
//       ),
//       body: FutureBuilder<DocumentSnapshot>(
//         future: FirebaseFirestore.instance
//             .collection('orders')
//             .where('trackingNumber', isEqualTo: trackingNumber)
//             .limit(1)
//             .get()
//             .then((snapshot) => snapshot.docs.first),
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           }
//           if (snapshot.hasError) {
//             return Center(child: Text('Error: ${snapshot.error}'));
//           }
//           if (!snapshot.hasData) {
//             return const Center(child: Text('Order not found'));
//           }

//           final order = snapshot.data!;
//           return OrderStatusTimeline(order: order);
//         },
//       ),
//     );
//   }
// }

// class OrderStatusTimeline extends StatelessWidget {
//   final DocumentSnapshot order;

//   const OrderStatusTimeline({super.key, required this.order});

//   @override
//   Widget build(BuildContext context) {
//     final status = order['status'] ?? 'Processing';
//     final steps = [
//       _TimelineStep(
//         title: 'Order Placed',
//         isCompleted: true,
//         icon: Icons.shopping_cart,
//       ),
//       _TimelineStep(
//         title: 'Processing',
//         isCompleted: status != 'Placed',
//         icon: Icons.pending_actions,
//       ),
//       _TimelineStep(
//         title: 'Shipped',
//         isCompleted: ['Shipped', 'Delivered'].contains(status),
//         icon: Icons.local_shipping,
//       ),
//       _TimelineStep(
//         title: 'Delivered',
//         isCompleted: status == 'Delivered',
//         icon: Icons.check_circle,
//       ),
//     ];

//     return Padding(
//       padding: const EdgeInsets.all(16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Card(
//             child: Padding(
//               padding: const EdgeInsets.all(16),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     'Tracking Number: ${order['trackingNumber']}',
//                     style: const TextStyle(
//                       fontWeight: FontWeight.bold,
//                       fontSize: 18,
//                     ),
//                   ),
//                   const SizedBox(height: 8),
//                   Text('Status: $status'),
//                   const SizedBox(height: 8),
//                   Text('Estimated Delivery: ${_getDeliveryDate()}'),
//                 ],
//               ),
//             ),
//           ),
//           const SizedBox(height: 24),
//           const Text(
//             'Order Timeline',
//             style: TextStyle(
//               fontWeight: FontWeight.bold,
//               fontSize: 18,
//             ),
//           ),
//           const SizedBox(height: 16),
//           Column(
//             children: steps.asMap().entries.map((entry) {
//               final index = entry.key;
//               final step = entry.value;
//               return _buildTimelineStep(
//                 step: step,
//                 isLast: index == steps.length - 1,
//               );
//             }).toList(),
//           ),
//         ],
//       ),
//     );
//   }

//   String _getDeliveryDate() {
//     final timestamp = order['timestamp'] as Timestamp;
//     final deliveryDate = timestamp.toDate().add(const Duration(days: 7));
//     return '${deliveryDate.day}/${deliveryDate.month}/${deliveryDate.year}';
//   }

//   Widget _buildTimelineStep({
//     required _TimelineStep step,
//     required bool isLast,
//   }) {
//     return Column(
//       children: [
//         Row(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Container(
//               width: 24,
//               height: 24,
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 color: step.isCompleted ? Colors.green : Colors.grey,
//               ),
//               child: Icon(
//                 step.icon,
//                 color: Colors.white,
//                 size: 16,
//               ),
//             ),
//             const SizedBox(width: 16),
//             Expanded(
//               child: Padding(
//                 padding: const EdgeInsets.only(bottom: 24),
//                 child: Text(
//                   step.title,
//                   style: const TextStyle(
//                     fontSize: 16,
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//         if (!isLast)
//           Container(
//             margin: const EdgeInsets.only(left: 11),
//             width: 2,
//             height: 20,
//             color: Colors.grey.shade300,
//           ),
//       ],
//     );
//   }
// }

// class _TimelineStep {
//   final String title;
//   final bool isCompleted;
//   final IconData icon;

//   _TimelineStep({
//     required this.title,
//     required this.isCompleted,
//     required this.icon,
//   });
// }
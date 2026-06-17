import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ReviewPage extends StatefulWidget {
  const ReviewPage({super.key});

  @override
  _ReviewPageState createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  // Function to show edit dialog
  void _showEditDialog(DocumentSnapshot review) {
    final nameController = TextEditingController(text: review['name']);
    final commentController = TextEditingController(text: review['comment']);
    double updatedRating = (review['rating'] as num).toDouble();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Review'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Your Name'),
                ),
                TextField(
                  controller: commentController,
                  decoration: const InputDecoration(labelText: 'Comment'),
                  maxLines: 3,
                ),
                const SizedBox(height: 10),
                const Text("Update Rating:"),
                RatingBar.builder(
                  initialRating: updatedRating,
                  minRating: 1,
                  allowHalfRating: false,
                  itemCount: 5,
                  itemBuilder: (context, _) =>
                      const Icon(Icons.star, color: Colors.amber),
                  onRatingUpdate: (rating) {
                    updatedRating = rating;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.pop(context),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Update'),
              onPressed: () async {
                await FirebaseFirestore.instance
                    .collection('reviews')
                    .doc(review.id)
                    .update({
                  'name': nameController.text,
                  'comment': commentController.text,
                  'rating': updatedRating,
                });

                Navigator.pop(context);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Review updated')),
                );
              },
            ),
          ],
        );
      },
    );
  }

  // Build review list
  Widget _buildReviewList() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('reviews')
          .orderBy('timestamp', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text('No reviews yet.'));
        }

        final reviews = snapshot.data!.docs;

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: reviews.length,
          itemBuilder: (context, index) {
            final review = reviews[index];

            return Card(
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: ListTile(
                title: Text(
                  review['name'],
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(review['comment']),
                    const SizedBox(height: 5),
                    RatingBarIndicator(
                      rating: (review['rating'] as num).toDouble(),
                      itemBuilder: (context, _) =>
                          const Icon(Icons.star, color: Colors.amber),
                      itemCount: 5,
                      itemSize: 20,
                    ),
                  ],
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.green),
                      onPressed: () => _showEditDialog(review),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () async {
                        await FirebaseFirestore.instance
                            .collection('reviews')
                            .doc(review.id)
                            .delete();

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Review deleted')),
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Client Reviews'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
      body: _buildReviewList(),
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:flutter_rating_bar/flutter_rating_bar.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';

// class ReviewPage extends StatefulWidget {
//   @override
//   _ReviewPageState createState() => _ReviewPageState();
// }

// class _ReviewPageState extends State<ReviewPage> {
//   final GlobalKey<FormState> _reviewFormKey = GlobalKey<FormState>();
//   String _name = '';
//   String _comment = '';
//   double _rating = 0;

//   void _submitReview() async {
//     if (_reviewFormKey.currentState!.validate()) {
//       _reviewFormKey.currentState!.save();

//       final docRef = FirebaseFirestore.instance.collection('reviews').doc();

//       await docRef.set({
//         'review_id': docRef.id, // custom review_id field
//         'name': _name,
//         'comment': _comment,
//         'rating': _rating,
//         'timestamp': FieldValue.serverTimestamp(),
//       });

//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Review submitted!')),
//       );

//       _reviewFormKey.currentState!.reset();
//       setState(() {
//         _rating = 0;
//       });
//     }
//   }

//   Widget _buildReviewList() {
//     return StreamBuilder<QuerySnapshot>(
//       stream: FirebaseFirestore.instance
//           .collection('reviews')
//           .orderBy('timestamp', descending: true)
//           .snapshots(),
//       builder: (context, snapshot) {
//         if (snapshot.connectionState == ConnectionState.waiting) {
//           return CircularProgressIndicator();
//         }
//         if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//           return Text('No reviews yet.');
//         }

//         final reviews = snapshot.data!.docs;

//         return ListView.builder(
//           shrinkWrap: true,
//           physics: NeverScrollableScrollPhysics(),
//           itemCount: reviews.length,
//           itemBuilder: (context, index) {
//             final review = reviews[index];
//             return Card(
//               margin: EdgeInsets.symmetric(vertical: 8),
//               child: ListTile(
//                 title: Text(
//                   review['name'],
//                   maxLines: 1,
//                   overflow: TextOverflow.ellipsis,
//                   style: TextStyle(fontWeight: FontWeight.bold),
//                 ),
//                 subtitle: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(review['comment']),
//                     SizedBox(height: 5),
//                     RatingBarIndicator(
//                       rating: (review['rating'] as num).toDouble(),
//                       itemBuilder: (context, _) =>
//                           Icon(Icons.star, color: Colors.amber),
//                       itemCount: 5,
//                       itemSize: 20,
//                     ),
//                   ],
//                 ),
//                 trailing: IconButton(
//                   icon: Icon(Icons.delete, color: Colors.red),
//                   onPressed: () async {
//                     final reviewId = review['review_id'];

//                     final querySnapshot = await FirebaseFirestore.instance
//                         .collection('reviews')
//                         .where('review_id', isEqualTo: reviewId)
//                         .get();

//                     for (var doc in querySnapshot.docs) {
//                       await doc.reference.delete();
//                     }

//                     ScaffoldMessenger.of(context).showSnackBar(
//                       SnackBar(content: Text('Review deleted')),
//                     );
//                   },
//                 ),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text('Reviews')),
//       body: ListView(
//         padding: EdgeInsets.all(16),
//         children: [
//           Form(
//             key: _reviewFormKey,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text("Rate your experience:", style: TextStyle(fontSize: 18)),
//                 RatingBar.builder(
//                   initialRating: 0,
//                   minRating: 1,
//                   itemCount: 5,
//                   itemBuilder: (context, _) =>
//                       Icon(Icons.star, color: Colors.amber),
//                   onRatingUpdate: (rating) {
//                     _rating = rating;
//                   },
//                 ),
//                 SizedBox(height: 10),
//                 TextFormField(
//                   decoration: InputDecoration(labelText: 'Your Name'),
//                   validator: (value) =>
//                       value == null || value.isEmpty ? 'Enter your name' : null,
//                   onSaved: (value) => _name = value!,
//                 ),
//                 SizedBox(height: 10),
//                 TextFormField(
//                   decoration: InputDecoration(labelText: 'Comment'),
//                   maxLines: 3,
//                   validator: (value) => value == null || value.isEmpty
//                       ? 'Enter your comment'
//                       : null,
//                   onSaved: (value) => _comment = value!,
//                 ),
//                 SizedBox(height: 10),
//                 ElevatedButton(
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.red,
//                     foregroundColor: Colors.white,
//                   ),
//                   onPressed: _submitReview,
//                   child: Text('Submit Review'),
//                 ),
//                 SizedBox(height: 30),
//                 Divider(),
//                 Text(
//                   "Client Reviews:",
//                   style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//                 ),
//                 SizedBox(height: 10),
//               ],
//             ),
//           ),
//           _buildReviewList(), // 👈 Put review list directly inside ListView
//         ],
//       ),
//     );
//   }
// }

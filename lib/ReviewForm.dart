import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:myap/Homepage.dart';
import 'package:myap/Loginpage.dart';
import 'package:myap/ReviewForm.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReviewForm extends StatefulWidget {
  const ReviewForm({super.key});

  @override
  _ReviewFormState createState() => _ReviewFormState();
}

class _ReviewFormState extends State<ReviewForm> {
  final int _selectedIndex = 0;
  final List<Widget> _pages = [
    const Homepage(),
    const LoginPage(),
    ReviewForm(),
  ];

  final _ssformKey = GlobalKey<FormState>();
  String _name = '';
  String _comment = '';
  double _rating = 0;
  bool isAdmin = false;

  @override
  void initState() {
    super.initState();
    _checkAdmin();
  }

  Future<void> _checkAdmin() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString('email') ?? '';
    if (email == 'admin@gmail.com') {
      setState(() {
        isAdmin = true;
      });
    }
  }

  void _submitReview() async {
    if (_ssformKey.currentState!.validate()) {
      _ssformKey.currentState!.save();

      await FirebaseFirestore.instance.collection('reviews').add({
        'name': _name,
        'comment': _comment,
        'rating': _rating,
        'timestamp': FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Review submitted!')),
      );

      _ssformKey.currentState!.reset();
      setState(() {
        _rating = 0;
      });
    }
  }

  void _onItemTapped(int index) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => _pages[index]),
    );
  }

  Widget _buildReviewList() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('reviews')
          .orderBy('timestamp', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const CircularProgressIndicator();
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Text('No reviews yet.');
        }

        final reviews = snapshot.data!.docs;

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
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
                trailing: isAdmin
                    ? IconButton(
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
                      )
                    : null,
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
       appBar: AppBar(title: const Text('Leave a Review'),
        backgroundColor: Colors.red,
       foregroundColor: Colors.white,
  leading: IconButton(
    icon: const Icon(Icons.arrow_back),
    onPressed: () {
      Navigator.pop(context);
    },
  ),
),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Form(
              key: _ssformKey,
              child: Column(
                children: [
                  const Text("Rate your experience:", style: TextStyle(fontSize: 18)),
                  const SizedBox(height: 10),
                  RatingBar.builder(
                    initialRating: 0,
                    minRating: 1,
                    allowHalfRating: false,
                    itemCount: 5,
                    itemBuilder: (context, _) =>
                        const Icon(Icons.star, color: Colors.amber),
                    onRatingUpdate: (rating) {
                      _rating = rating;
                    },
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'Your Name'),
                    validator: (value) => value == null || value.isEmpty
                        ? 'Please enter your name'
                        : null,
                    onSaved: (value) => _name = value!,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'Comment'),
                    maxLines: 3,
                    validator: (value) => value == null || value.isEmpty
                        ? 'Please enter a comment'
                        : null,
                    onSaved: (value) => _comment = value!,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _submitReview,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Submit Review'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            const Divider(),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text("Client Reviews:",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 10),
            _buildReviewList(),
          ],
        ),
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:flutter_rating_bar/flutter_rating_bar.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:myap/Homepage.dart';
// import 'package:myap/Loginpage.dart';
// import 'package:myap/ReviewForm.dart';

// class ReviewForm extends StatefulWidget {
//   @override
//   _ReviewFormState createState() => _ReviewFormState();
// }

// class _ReviewFormState extends State<ReviewForm> {
//   // Optional: Can also show content without navigation
//   final List<Widget> _pages = [
//     const Homepage(),
//     const LoginPage(),
//     ReviewForm(),
//     // ReviewPage()
//   ];
//   final _ssformKey = GlobalKey<FormState>();
//   String _name = '';
//   String _comment = '';
//   double _rating = 0;

//   void _submitReview() async {
//     if (_ssformKey.currentState!.validate()) {
//       _ssformKey.currentState!.save();

//       await FirebaseFirestore.instance.collection('reviews').add({
//         'name': _name,
//         'comment': _comment,
//         'rating': _rating,
//         'timestamp': FieldValue.serverTimestamp(),
//       });

//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Review submitted!')),
//       );

//       _ssformKey.currentState!.reset();
//       setState(() {
//         _rating = 0;
//       });
//     }
//   }
//   void _onItemTapped(int index) {
//     Navigator.push(
//       context,
//       MaterialPageRoute(builder: (_) => _pages[index]),
//     );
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
//                     await FirebaseFirestore.instance
//                         .collection('reviews')
//                         .doc(review.id)
//                         .delete();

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
//       // appBar: AppBar(title: Text('Leave a Review'),
//       // backgroundColor: Colors.red,
//       //   foregroundColor: Colors.white,),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           children: [
//             Form(
//               key: _ssformKey,
//               child: Column(
//                 children: [
//                   Text("Rate your experience:", style: TextStyle(fontSize: 18)),
//                   SizedBox(height: 10),
//                   RatingBar.builder(
//                     initialRating: 0,
//                     minRating: 1,
//                     allowHalfRating: false,
//                     itemCount: 5,
//                     itemBuilder: (context, _) =>
//                         Icon(Icons.star, color: Colors.amber),
//                     onRatingUpdate: (rating) {
//                       _rating = rating;
//                     },
//                   ),
//                   SizedBox(height: 20),
//                   TextFormField(
//                     decoration: InputDecoration(labelText: 'Your Name'),
//                     validator: (value) => value == null || value.isEmpty
//                         ? 'Please enter your name'
//                         : null,
//                     onSaved: (value) => _name = value!,
//                   ),
//                   SizedBox(height: 10),
//                   TextFormField(
//                     decoration: InputDecoration(labelText: 'Comment'),
//                     maxLines: 3,
//                     validator: (value) => value == null || value.isEmpty
//                         ? 'Please enter a comment'
//                         : null,
//                     onSaved: (value) => _comment = value!,
//                   ),
//                 SizedBox(height: 20),
// ElevatedButton(
//   onPressed: _submitReview,
//   style: ElevatedButton.styleFrom(
//     backgroundColor: Colors.red, // Background color
//     foregroundColor: Colors.white, // Text color
//   ),
//   child: Text('Submit Review'),
// ),

//                 ],
//               ),
//             ),
//             SizedBox(height: 30),
//             Divider(),
//             Align(
//               alignment: Alignment.centerLeft,
//               child: Text("Client Reviews:",
//                   style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
//             ),
//             SizedBox(height: 10),
//             _buildReviewList(),
//           ],
//         ),
//       ),
//     );
//   }
// }

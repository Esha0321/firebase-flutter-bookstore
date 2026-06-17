import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:myap/Checkout_form_screen.dart';
import 'package:myap/cart_controller.dart';
import 'package:myap/cartscreen.dart';
import 'package:myap/order_history_screen.dart';
import 'package:myap/product_detail_screen.dart';
import 'package:myap/track_order_screen.dart';
import 'package:myap/updateprofilescreen.dart';
import 'package:myap/wishlistscreen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'Homepage.dart';
import 'loginpage.dart'; // make sure you import your login page
import 'RoleBasedWishlistPage.dart'; 
import 'ShowContactsPage.dart';
class Userindex extends StatefulWidget {
  const Userindex({super.key});

  @override
  State<Userindex> createState() => _UserindexState();
}

class _UserindexState extends State<Userindex> {
  String email = 'Loading...';
  String role = 'Loading...';
  Widget _selectedPage = const Homepage();

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  Future<void> loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      email = prefs.getString('email') ?? 'No Email';
      role = prefs.getString('role') ?? 'No Role';
    });
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
  appBar: _selectedPage.runtimeType == Homepage
      ? AppBar(
          title: const Text(""),
          backgroundColor: Colors.red,
          foregroundColor: Colors.black,
          actions: [
            IconButton(
              icon: const Icon(Icons.shopping_cart),
              onPressed: () {
                Get.to(CartScreen());
              },
            ),
          ],
        )
      : null, // No AppBar on other pages
      drawer: Drawer(
        child: ListView(
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(color: Colors.red),
              accountName: Text(role),
              accountEmail: Text(email),
              currentAccountPicture: const CircleAvatar(
                child: Icon(Icons.person),
              ),
            ),

            //🔹 HOME
            ListTile(
              leading: const Icon(Icons.home, color: Colors.red),
              title: const Text("Home"),
              onTap: () {
                Navigator.pop(context);
                setState(() {
                  _selectedPage = const Homepage();
                });
              },
            ),

            // 🔹 PROFILE
         ListTile(
  leading: const Icon(Icons.person, color: Colors.red),
  title: const Text('Update Profile'),
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const UpdateProfileScreen()),
    );
  },
),

            // 🔹 ORDER HISTORY
         ListTile(
  leading: const Icon(Icons.history, color: Colors.red),
  title: const Text('Order History'),
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const OrderHistoryScreen()),
    );
  },
),

            // 🔹 TRACK ORDER
         ListTile(
  leading: const Icon(Icons.search, color: Colors.red),
  title: const Text('Track Order'),
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const TrackOrderScreen()),
    );
  },
),

            // Wishlist
         ListTile(
  leading: const Icon(Icons.favorite, color: Colors.red),
  title: const Text('Wishlist'),
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const RoleBasedWishlistPage()),
    );
  },
),


            // 🔹 LOGOUT
            ListTile(
              leading: const Icon(Icons.logout,color: Colors.red ),
              title: const Text("Logout"),
              onTap: () async {
                final prefs = await SharedPreferences.getInstance();
                await prefs.clear();

                if (context.mounted) {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (context) => const Homepage()),
                    (route) => false,
                  );
                }
              },
            ),
          ],
        ),
      ),

      // 🟢 Show selected page
      body: _selectedPage,
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:myap/order_history_screen.dart';
// import 'package:myap/track_order_screen.dart';
// import 'package:myap/updateprofilescreen.dart';
// import 'package:myap/wishlistscreen.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'updateprofilescreen.dart';
// import 'order_history_screen.dart';
// import 'track_order_screen.dart';
// import 'Homepage.dart';
// import 'loginpage.dart'; // make sure you import your login page

// class Userindex extends StatefulWidget {
//   const Userindex({super.key});

//   @override
//   State<Userindex> createState() => _UserindexState();
// }

// class _UserindexState extends State<Userindex> {
//   String email = 'Loading...';
//   String role = 'Loading...';
//   Widget _selectedPage = const Homepage();

//   @override
//   void initState() {
//     super.initState();
//     loadUserData();
//   }

//   Future<void> loadUserData() async {
//     final prefs = await SharedPreferences.getInstance();
//     setState(() {
//       email = prefs.getString('email') ?? 'No Email';
//       role = prefs.getString('role') ?? 'No Role';
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Book Store"),
//       ),
//       drawer: Drawer(
//         child: ListView(
//           children: [
//             UserAccountsDrawerHeader(
//               decoration: const BoxDecoration(color: Colors.red),
//               accountName: Text(role),
//               accountEmail: Text(email),
//               currentAccountPicture: const CircleAvatar(
//                 child: Icon(Icons.person),
//               ),
//             ),

//             //🔹 HOME
//             ListTile(
//               leading: const Icon(Icons.home),
//               title: const Text("Home"),
//               onTap: () {
//                 Navigator.pop(context);
//                 setState(() {
//                   _selectedPage = const Homepage();
//                 });
//               },
//             ),

//             // 🔹 PROFILE
//             ListTile(
//               leading: const Icon(Icons.person),
//               title: const Text("Update Profile"),
//               onTap: () {
//                 Navigator.pop(context);
//                 setState(() {
//                   _selectedPage = const UpdateProfileScreen();
//                 });
//               },
//             ),

//             // 🔹 ORDER HISTORY
//             ListTile(
//               leading: const Icon(Icons.history),
//               title: const Text("Order History"),
//               onTap: () {
//                 Navigator.pop(context);
//                 setState(() {
//                   _selectedPage = const OrderHistoryScreen();
//                 });
//               },
//             ),

//             // 🔹 TRACK ORDER
//             ListTile(
//               leading: const Icon(Icons.search),
//               title: const Text("Track Order"),
//               onTap: () {
//                 Navigator.pop(context);
//                 setState(() {
//                   _selectedPage = const TrackOrderScreen();
//                 });
//               },
//             ),

//             // Wishlist
//             ListTile(
//               leading: const Icon(Icons.favorite_outline_outlined),
//               title: const Text("My WishList"),
//               onTap: () {
//                 Navigator.pop(context);
//                 setState(() {
//                   _selectedPage = const WishlistScreen();
//                 });
//               },
//             ),

//             // 🔹 LOGOUT
//             ListTile(
//               leading: const Icon(Icons.logout),
//               title: const Text("Logout"),
//               onTap: () async {
//                 final prefs = await SharedPreferences.getInstance();
//                 await prefs.clear();

//                 if (context.mounted) {
//                   Navigator.of(context).pushAndRemoveUntil(
//                     MaterialPageRoute(builder: (context) => const Homepage()),
//                     (route) => false,
//                   );
//                 }
//               },
//             ),
//           ],
//         ),
//       ),

//       // 🟢 Show selected page
//       body: _selectedPage,
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:myap/ShowContactsPage.dart';
import 'package:myap/contact_form.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'Homepage.dart';
import 'AddCategory.dart';
import 'ShowCategory.dart';
import 'ShowUsersPage.dart';
import 'AdminOrdersScreen.dart';
import 'iAddImageProduct.dart';
import 'iShowImageProduct.dart';
import 'iAddAuthor.dart';
import 'ShowAuthor.dart';
import 'iAddgenre.dart';
import 'showgenre.dart';
import 'RoleBasedWishlistPage.dart';
import 'ReviewPage.dart';
import 'ShowContactsPage.dart';

class Adminindex extends StatefulWidget {
  const Adminindex({super.key});

  @override
  State<Adminindex> createState() => _AdminindexState();
}

class _AdminindexState extends State<Adminindex> {
  String email = '';
  String role = '';

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      email = prefs.getString('email') ?? 'No Email';
      role = prefs.getString('role') ?? 'No Role';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        title: const Text(''),
        centerTitle: true,
        backgroundColor: Colors.red,
        foregroundColor: Colors.black,
        elevation: 4,
      ),
      drawer: _buildDrawer(context),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            const Row(
              children: [
                Icon(Icons.admin_panel_settings, size: 32, color: Colors.red),
                SizedBox(width: 12),
                Text(
                  'Welcome, Admin!',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),
            GridView.count(
              shrinkWrap: true,
              crossAxisCount: MediaQuery.of(context).size.width > 600 ? 3 : 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.1,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _dashboardTile(Icons.category, "Categories", Colors.orange, const ShowCategory()),
                _dashboardTile(Icons.book, "Books", Colors.blue, const iShowImageProducts()),
                _dashboardTile(Icons.person, "Authors", Colors.green, const Showauthor()),
                _dashboardTile(Icons.music_note, "Genres", Colors.purple, const Showgenre()),
                _dashboardTile(Icons.shopping_cart, "Orders", Colors.teal, const AdminOrdersScreen()),
                _dashboardTile(Icons.people, "Users", Colors.deepOrange, const ShowUsersPage()),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Drawer _buildDrawer(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: Colors.red),
            accountName: Text(role),
            accountEmail: Text(email),
            currentAccountPicture: const CircleAvatar(
              backgroundImage: AssetImage("image/admin.jpg"),
            ),
          ),
          Expanded(
            child: ListView(
              children: [
                _navItem(Icons.home, "Home", const Homepage()),
                _navItem(Icons.people, "Users", const ShowUsersPage()),
                _navItem(Icons.category, "Add Category", const AddCategory()),
                _navItem(Icons.list, "Show Category", const ShowCategory()),
                _navItem(Icons.book, "Add Book", const iAddImageProduct()),
                _navItem(Icons.library_books, "Show Books", const iShowImageProducts()),
                _navItem(Icons.person_add, "Add Author", const Iaddauthor()),
                _navItem(Icons.people_alt, "Show Author", const Showauthor()),
                _navItem(Icons.add_circle, "Add Genre", const Iaddgenre()),
                _navItem(Icons.music_note, "Show Genre", const Showgenre()),
                _navItem(Icons.reviews, "Reviews", const ReviewPage()),
                         _navItem(Icons.reviews, "Show contact",  const ShowContactsPage()),
                _navItem(Icons.shopping_cart, "Orders", const AdminOrdersScreen()),
                _navItem(Icons.favorite, "Wishlist", const RoleBasedWishlistPage()),
                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.red),
                  title: const Text("Logout"),
                  onTap: () async {
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.clear();
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const Homepage()),
                      (_) => false,
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  ListTile _navItem(IconData icon, String title, Widget page) {
    return ListTile(
      leading: Icon(icon, color: Colors.red),
      title: Text(title),
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => page));
      },
    );
  }

  Widget _dashboardTile(IconData icon, String title, Color color, Widget page) {
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => page));
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.4), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.2),
              blurRadius: 6,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}




// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// import 'Homepage.dart';
// import 'AddCategory.dart';
// import 'ShowCategory.dart';
// import 'ShowUsersPage.dart';
// import 'AdminOrdersScreen.dart';
// import 'iAddImageProduct.dart';
// import 'iShowImageProduct.dart';
// import 'iAddAuthor.dart';
// import 'ShowAuthor.dart';
// import 'iAddgenre.dart';
// import 'showgenre.dart';

// class Adminindex extends StatefulWidget {
//   const Adminindex({Key? key}) : super(key: key);

//   @override
//   AdminindexState createState() => AdminindexState();
// }

// class AdminindexState extends State<Adminindex> {
//   String email = 'Loading...';
//   String role = 'Loading...';

//   @override
//   void initState() {
//     super.initState();
//     loadUserData();
//   }

//   Future<void> loadUserData() async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       setState(() {
//         email = prefs.getString('email') ?? 'No Email';
//         role = prefs.getString('role') ?? 'No Role';
//       });
//     } catch (e) {
//       setState(() {
//         email = 'Error loading email';
//         role = 'Error loading role';
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Admin Dashboard'),
//         centerTitle: true,
//       ),
//       drawer: Drawer(
//         child: ListView(
//           children: [
//             UserAccountsDrawerHeader(
//               decoration: const BoxDecoration(color: Colors.red),
//               accountName: Text(role),
//               accountEmail: Text(email),
//               currentAccountPicture: const CircleAvatar(
//                 backgroundImage: AssetImage("image/admin.jpg"),
//               ),
//             ),
//             ListTile(
//               leading: const Icon(Icons.home),
//               title: const Text("Go to home"),
//               onTap: () {
//                 Navigator.push(context, MaterialPageRoute(builder: (_) => const Homepage()));
//               },
//             ),
//             ListTile(
//               leading: const Icon(Icons.file_copy),
//               title: const Text('Show Registered Users'),
//               onTap: () {
//                 Navigator.push(context, MaterialPageRoute(builder: (_) => const ShowUsersPage()));
//               },
//             ),
//             ListTile(
//               leading: const Icon(Icons.add),
//               title: const Text("Add Category"),
//               onTap: () {
//                 Navigator.push(context, MaterialPageRoute(builder: (_) => const AddCategory()));
//               },
//             ),
//             ListTile(
//               leading: const Icon(Icons.category),
//               title: const Text("Show Category"),
//               onTap: () {
//                 Navigator.push(context, MaterialPageRoute(builder: (_) => const ShowCategory()));
//               },
//             ),
//             ListTile(
//               leading: const Icon(Icons.add),
//               title: const Text("Add Books"),
//               onTap: () {
//                 Navigator.push(context, MaterialPageRoute(builder: (_) => const iAddImageProduct()));
//               },
//             ),
//             ListTile(
//               leading: const Icon(Icons.book),
//               title: const Text("Show Books"),
//               onTap: () {
//                 Navigator.push(context, MaterialPageRoute(builder: (_) => const iShowImageProducts()));
//               },
//             ),
//             ListTile(
//               leading: const Icon(Icons.add),
//               title: const Text("Add Author"),
//               onTap: () {
//                 Navigator.push(context, MaterialPageRoute(builder: (_) => const Iaddauthor()));
//               },
//             ),
//             ListTile(
//               leading: const Icon(Icons.people),
//               title: const Text("Show Author"),
//               onTap: () {
//                 Navigator.push(context, MaterialPageRoute(builder: (_) => const Showauthor()));
//               },
//             ),
//             ListTile(
//               leading: const Icon(Icons.add),
//               title: const Text("Add Genre"),
//               onTap: () {
//                 Navigator.push(context, MaterialPageRoute(builder: (_) => const Iaddgenre()));
//               },
//             ),
//             ListTile(
//               leading: const Icon(Icons.generating_tokens),
//               title: const Text("Show Genre"),
//               onTap: () {
//                 Navigator.push(context, MaterialPageRoute(builder: (_) => const Showgenre()));
//               },
//             ),
//             ListTile(
//               leading: const Icon(Icons.shopping_cart_checkout),
//               title: const Text("Card User Show"),
//               onTap: () {
//                 Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminOrdersScreen()));
//               },
//             ),
//             ListTile(
//               leading: const Icon(Icons.logout),
//               title: const Text("Logout"),
//               onTap: () async {
//                 final prefs = await SharedPreferences.getInstance();
//                 await prefs.clear();
//                 Navigator.pushAndRemoveUntil(
//                   context,
//                   MaterialPageRoute(builder: (_) => const Homepage()),
//                   (Route<dynamic> route) => false,
//                 );
//               },
//             ),
//           ],
//         ),
//       ),
//       body: const Center(
//         child: Text("Welcome to Admin Dashboard"),
//       ),
//     );
//   }
// }

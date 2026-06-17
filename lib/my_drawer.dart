import 'package:flutter/material.dart';
import 'package:myap/Adminindex.dart';
import 'package:myap/Registrationpage.dart';
import 'package:myap/contact_form.dart';
import 'package:myap/loginpage.dart';
import 'package:myap/contact_form.dart';

class MyDrawer extends StatefulWidget {
  const MyDrawer({super.key});

  @override
  _MyDrawerState createState() => _MyDrawerState();
}

class _MyDrawerState extends State<MyDrawer> {
  @override
  Widget build(BuildContext context) {
    return Drawer(
      
      child: ListView(
        children: [
          const UserAccountsDrawerHeader(
         decoration: BoxDecoration(
        color:Colors.red
         ),
             accountName: Text("Book Store"),
              accountEmail: Text("BookStoregmail.com"),
         currentAccountPicture: CircleAvatar(
          backgroundImage: AssetImage("image/logo.png"),
         ),
            ),
          ListTile(
            leading: const Icon(Icons.app_registration_sharp,color: Colors.red),
            title: const Text("Registration"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const Registrationpage()),
              );
            },
          ),
                ListTile(
            leading: const Icon(Icons.login_rounded, color: Color.fromARGB(255, 250, 20, 4)),
            title: const Text("Login"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
              );
            },
          ),
                      ListTile(
            leading: const Icon(Icons.contact_emergency, color: Color.fromARGB(255, 248, 29, 13)),
            title: const Text("Contact Us"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ContactForm()),
              );
            },
          ),
          //               ListTile(
          //   leading: const Icon(Icons.login_rounded),
          //   title: const Text("admin"),
          //   onTap: () {
          //     Navigator.push(
          //       context,
          //       MaterialPageRoute(builder: (_) => Adminindex()),
          //     );
          //   },
          // )
        ],
      ),
    );
  }
}

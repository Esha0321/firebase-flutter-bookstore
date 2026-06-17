import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'Userindex.dart';
import 'Adminindex.dart';
import 'ForgetPasswordPage.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _loginformKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool obscureText = true;

Future<void> login() async {
  if (!_loginformKey.currentState!.validate()) return;

  final email = emailController.text.trim();
  final password = passwordController.text.trim();

  try {
    final snapshot = await FirebaseFirestore.instance
        .collection('registerusers')
        .where('Email', isEqualTo: email)
        .where('Pass', isEqualTo: password)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) {
      Get.snackbar('Login Failed', 'Invalid email or password');
      return;
    }

    final userData = snapshot.docs.first.data();
    final role = (userData['Role'] ?? '').toLowerCase();
    final emailSaved = userData['Email'];
    final name = userData['Name'] ?? 'User';

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', true);
    await prefs.setString('email', emailSaved);
    await prefs.setString('role', role);
    await prefs.setString('name', name);

    // ✅ STEP 1: Store isAdmin flag
    await prefs.setBool('isAdmin', role == 'admin');

    print('Login Success: $emailSaved as $role');

    if (role == 'admin') {
      Get.offAll(() => const Adminindex());
    } else if (role == 'user') {
      Get.offAll(() => const Userindex());
    } else {
      Get.snackbar('Error', 'Unknown user role!');
    }
  } catch (e) {
    Get.snackbar('Error', 'Login error: $e');
  }
}

  // Future<void> login() async {
  //   if (!_loginformKey.currentState!.validate()) return;

  //   final email = emailController.text.trim();
  //   final password = passwordController.text.trim();

  //   try {
  //     final snapshot = await FirebaseFirestore.instance
  //         .collection('registerusers')
  //         .where('Email', isEqualTo: email)
  //         .where('Pass', isEqualTo: password)
  //         .limit(1)
  //         .get();

  //     if (snapshot.docs.isEmpty) {
  //       Get.snackbar('Login Failed', 'Invalid email or password');
  //       return;
  //     }

  //     final userData = snapshot.docs.first.data();
  //     final role = (userData['Role'] ?? '').toLowerCase();
  //     final emailSaved = userData['Email'];
  //     final name = userData['Name'] ?? 'User';

  //     final prefs = await SharedPreferences.getInstance();
  //     await prefs.setBool('isLoggedIn', true);
  //     await prefs.setString('email', emailSaved);
  //     await prefs.setString('role', role);
  //     await prefs.setString('name', name);

  //     print('Login Success: $emailSaved as $role');

  //     if (role == 'admin') {
  //       Get.offAll(() => const Adminindex());
  //     } else if (role == 'user') {
  //       Get.offAll(() => const Userindex());
  //     } else {
  //       Get.snackbar('Error', 'Unknown user role!');
  //     }
  //   } catch (e) {
  //     Get.snackbar('Error', 'Login error: $e');
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(24, 60, 24, 40),
            decoration: const BoxDecoration(
              color: Colors.red,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(40),
                bottomRight: Radius.circular(40),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: const Icon(Icons.arrow_back,
                      color: Colors.white, size: 28),
                ),
                const SizedBox(height: 16),
                const Text(
                  "Welcome Back!",
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Login to your account",
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _loginformKey,
                child: Column(
                  children: [
                    buildInputField(
                      icon: Icons.email,
                      hint: "Enter your Email",
                      controller: emailController,
                      validator: (val) {
                        if (val == null || val.isEmpty) {
                          return "Email is required";
                        }
                        final emailRegex =
                            RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w]{2,4}$');
                        if (!emailRegex.hasMatch(val)) {
                          return "Enter a valid email";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    buildInputField(
                      icon: Icons.lock,
                      hint: "Enter your Password",
                      controller: passwordController,
                      isPassword: true,
                      obscureText: obscureText,
                      suffixIcon: IconButton(
                        icon: Icon(obscureText
                            ? Icons.visibility_off
                            : Icons.visibility),
                        onPressed: () {
                          setState(() => obscureText = !obscureText);
                        },
                      ),
                      validator: (val) {
                        if (val == null || val.isEmpty) {
                          return "Password is required";
                        }
                        if (val.length < 6) {
                          return "Minimum 6 characters";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: login,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: const Text(
                          "LOGIN",
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () {
                        Get.to(() => const ForgetPasswordPage());
                      },
                      child: const Text(
                        "Forgot Password?",
                        style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: const Text(
                        "Don't have an account? Register",
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildInputField({
    required IconData icon,
    required String hint,
    required TextEditingController controller,
    required String? Function(String?) validator,
    bool isPassword = false,
    bool obscureText = false,
    Widget? suffixIcon,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: isPassword ? obscureText : false,
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: Colors.grey.shade200,
        contentPadding: const EdgeInsets.symmetric(vertical: 20),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// import 'Userindex.dart'; // ✅ Drawer + Home
// import 'Adminindex.dart'; // ✅ Admin Page
// import 'ForgetPasswordPage.dart'; // ✅ Forgot Password

// class LoginPage extends StatefulWidget {
//   const LoginPage({Key? key}) : super(key: key);

//   @override
//   State<LoginPage> createState() => _LoginPageState();
// }

// class _LoginPageState extends State<LoginPage> {
//   final _loginformKey = GlobalKey<FormState>();
//   final TextEditingController emailController = TextEditingController();
//   final TextEditingController passwordController = TextEditingController();
//   bool obscureText = true;

//   Future<void> login() async {
//     if (!_loginformKey.currentState!.validate()) return;

//     final email = emailController.text.trim();
//     final password = passwordController.text.trim();

//     try {
//       final snapshot = await FirebaseFirestore.instance
//           .collection('registerusers')
//           .where('Email', isEqualTo: email)
//           .where('Pass', isEqualTo: password)
//           .limit(1)
//           .get();

//       if (snapshot.docs.isEmpty) {
//         Get.snackbar('Login Failed', 'Invalid email or password');
//         return;
//       }

//       final userData = snapshot.docs.first.data();
//       final role = (userData['Role'] ?? '').toLowerCase();
//       final emailSaved = userData['Email'];
//       final name = userData['Name'] ?? 'User';

//       final prefs = await SharedPreferences.getInstance();
//       await prefs.setBool('isLoggedIn', true);
//       await prefs.setString('email', emailSaved);
//       await prefs.setString('role', role);
//       await prefs.setString('name', name);

//       print('Login Success: $emailSaved as $role');

//       if (role == 'admin') {
//         Get.offAll(() => const Adminindex());
//       } else if (role == 'user') {
//         Get.offAll(() => const Userindex());
//       } else {
//         Get.snackbar('Error', 'Unknown user role!');
//       }
//     } catch (e) {
//       Get.snackbar('Error', 'Login error: $e');
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       body: Column(
//         children: [
//           Container(
//             width: double.infinity,
//             padding: const EdgeInsets.fromLTRB(24, 60, 24, 40),
//             decoration: const BoxDecoration(
//               color: Colors.red,
//               borderRadius: BorderRadius.only(
//                 bottomLeft: Radius.circular(40),
//                 bottomRight: Radius.circular(40),
//               ),
//             ),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: const [
//                 SizedBox(height: 16),
//                 Text(
//                   "Welcome Back!",
//                   style: TextStyle(
//                     fontSize: 32,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.white,
//                   ),
//                 ),
//                 SizedBox(height: 8),
//                 Text(
//                   "Login to your account",
//                   style: TextStyle(
//                     fontSize: 16,
//                     color: Colors.white70,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           Expanded(
//             child: SingleChildScrollView(
//               padding: const EdgeInsets.all(24),
//               child: Form(
//                 key: _loginformKey,
//                 child: Column(
//                   children: [
//                     buildInputField(
//                       icon: Icons.email,
//                       hint: "Enter your Email",
//                       controller: emailController,
//                       validator: (val) {
//                         if (val == null || val.isEmpty)
//                           return "Email is required";
//                         final emailRegex =
//                             RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w]{2,4}$');
//                         if (!emailRegex.hasMatch(val))
//                           return "Enter a valid email";
//                         return null;
//                       },
//                     ),
//                     const SizedBox(height: 16),
//                     buildInputField(
//                       icon: Icons.lock,
//                       hint: "Enter your Password",
//                       controller: passwordController,
//                       isPassword: true,
//                       obscureText: obscureText,
//                       suffixIcon: IconButton(
//                         icon: Icon(obscureText
//                             ? Icons.visibility_off
//                             : Icons.visibility),
//                         onPressed: () {
//                           setState(() => obscureText = !obscureText);
//                         },
//                       ),
//                       validator: (val) {
//                         if (val == null || val.isEmpty)
//                           return "Password is required";
//                         if (val.length < 6) return "Minimum 6 characters";
//                         return null;
//                       },
//                     ),
//                     const SizedBox(height: 32),
//                     SizedBox(
//                       width: double.infinity,
//                       height: 50,
//                       child: ElevatedButton(
//                         onPressed: login,
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.red,
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(30),
//                           ),
//                         ),
//                         child: const Text(
//                           "LOGIN",
//                           style: TextStyle(
//                             fontSize: 16,
//                             color: Colors.white,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 12),
//                     TextButton(
//                       onPressed: () {
//                         Get.to(() => const ForgetPasswordPage());
//                       },
//                       child: const Text(
//                         "Forgot Password?",
//                         style: TextStyle(
//                           color: Colors.red,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 20),
//                     GestureDetector(
//                       onTap: () {
//                         Navigator.pop(context);
//                       },
//                       child: const Text(
//                         "Don't have an account? Register",
//                         style: TextStyle(
//                           color: Colors.black,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget buildInputField({
//     required IconData icon,
//     required String hint,
//     required TextEditingController controller,
//     required String? Function(String?) validator,
//     bool isPassword = false,
//     bool obscureText = false,
//     Widget? suffixIcon,
//   }) {
//     return TextFormField(
//       controller: controller,
//       obscureText: isPassword ? obscureText : false,
//       validator: validator,
//       decoration: InputDecoration(
//         hintText: hint,
//         prefixIcon: Icon(icon),
//         suffixIcon: suffixIcon,
//         filled: true,
//         fillColor: Colors.grey.shade200,
//         contentPadding: const EdgeInsets.symmetric(vertical: 20),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(16),
//           borderSide: BorderSide.none,
//         ),
//       ),
//     );
//   }
// }

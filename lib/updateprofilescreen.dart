import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UpdateProfileScreen extends StatefulWidget {
  const UpdateProfileScreen({super.key});

  @override
  State<UpdateProfileScreen> createState() => _UpdateProfileScreenState();
}

class _UpdateProfileScreenState extends State<UpdateProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  bool isUpdated = false;
  Map<String, dynamic>? updatedData;

  String userEmail = '';

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString('email') ?? '';

    if (email.isEmpty) {
      setState(() => userEmail = '');
      return;
    }

    setState(() => userEmail = email);

    final doc = await FirebaseFirestore.instance
        .collection('registerusers')
        .where('Email', isEqualTo: email)
        .limit(1)
        .get();

    if (doc.docs.isNotEmpty) {
      final data = doc.docs.first.data();
      nameController.text = data['Name'] ?? '';
      phoneController.text = data['Phone'] ?? '';
      addressController.text = data['Address'] ?? '';
    }
  }

  Future<void> _updateProfile() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('registerusers')
          .where('Email', isEqualTo: userEmail)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("User not found")),
        );
        return;
      }

      final docId = snapshot.docs.first.id;

      await FirebaseFirestore.instance
          .collection('registerusers')
          .doc(docId)
          .update({
        'Name': nameController.text.trim(),
        'Phone': phoneController.text.trim(),
        'Address': addressController.text.trim(),
        'PaymentMethod': 'Cash on Delivery',
      });

      setState(() {
        isUpdated = true;
        updatedData = {
          'Name': nameController.text.trim(),
          'Phone': phoneController.text.trim(),
          'Address': addressController.text.trim(),
          'Email': userEmail,
          'PaymentMethod': 'Cash on Delivery',
        };
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile updated successfully!")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  Widget _buildTable(Map<String, dynamic> data) {
    return Table(
      columnWidths: const {
        0: IntrinsicColumnWidth(),
        1: FlexColumnWidth(),
      },
      border: TableBorder.all(color: Colors.grey.shade300),
      children: data.entries.map((entry) {
        return TableRow(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              color: Colors.grey[200],
              child: Text(entry.key, style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(entry.value),
            ),
          ],
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Update Profile'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: userEmail.isEmpty
            ? const Center(child: Text('User email not found. Please login again.'))
            : SingleChildScrollView(
                child: Column(
                  children: [
                    Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          TextFormField(
                            controller: nameController,
                            decoration: const InputDecoration(labelText: 'Name'),
                            validator: (value) =>
                                value!.isEmpty ? 'Enter name' : null,
                          ),
                          TextFormField(
                            controller: phoneController,
                            decoration: const InputDecoration(labelText: 'Phone'),
                            keyboardType: TextInputType.phone,
                            validator: (value) =>
                                value!.isEmpty ? 'Enter phone' : null,
                          ),
                          TextFormField(
                            controller: addressController,
                            decoration: const InputDecoration(labelText: 'Address'),
                            validator: (value) =>
                                value!.isEmpty ? 'Enter address' : null,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _updateProfile,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Update'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (isUpdated && updatedData != null) ...[
                      const Text(
                        'Updated Information',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _buildTable(updatedData!),
                    ]
                  ],
                ),
              ),
      ),
    );
  }
}


// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// class UserProfilePage extends StatefulWidget {
//   const UserProfilePage({Key? key}) : super(key: key);

//   @override
//   State<UserProfilePage> createState() => _UserProfilePageState();
// }

// class _UserProfilePageState extends State<UserProfilePage> {
//   final _profileformKey = GlobalKey<FormState>();

//   TextEditingController nameController = TextEditingController();
//   TextEditingController addressController = TextEditingController();
//   TextEditingController phoneController = TextEditingController();
//   String email = '';
//   String paymentMethod = 'Cash on Delivery';

//   @override
//   void initState() {
//     super.initState();
//     loadUserData();
//   }

//   Future<void> loadUserData() async {
//     final prefs = await SharedPreferences.getInstance();
//     email = prefs.getString('userEmail') ?? '';

//     final userDoc = await FirebaseFirestore.instance
//         .collection('registerusers')
//         .doc(email)
//         .get();

//     if (userDoc.exists) {
//       final data = userDoc.data()!;
//       nameController.text = data['Name'] ?? '';
//       addressController.text = data['Address'] ?? '';
//       phoneController.text = data['Phone'] ?? '';
//       setState(() {
//         paymentMethod = data['Payment'] ?? 'Cash on Delivery';
//       });
//     }
//   }

//   Future<void> updateProfile() async {
//     await FirebaseFirestore.instance
//         .collection('registerusers')
//         .doc(email)
//         .update({
//       'Name': nameController.text,
//       'Address': addressController.text,
//       'Phone': phoneController.text,
//       'Payment': paymentMethod,
//     });

//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(content: Text('Profile updated successfully')),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("User Profile")),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Form(
//           key: _profileformKey,
//           child: ListView(
//             children: [
//               buildTextField("Name", nameController),
//               buildTextField("Phone Number", phoneController),
//               buildTextField("Shipping Address", addressController),
//               const SizedBox(height: 10),
//               DropdownButtonFormField<String>(
//                 value: paymentMethod,
//                 items: ["Cash on Delivery"]
//                     .map((method) =>
//                         DropdownMenuItem(value: method, child: Text(method)))
//                     .toList(),
//                 onChanged: (value) {
//                   setState(() => paymentMethod = value!);
//                 },
//                 decoration: const InputDecoration(labelText: "Payment Method"),
//               ),
//               const SizedBox(height: 20),
//               ElevatedButton(
//                 onPressed: updateProfile,
//                 child: const Text("Update Profile"),
//               )
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget buildTextField(String label, TextEditingController controller) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 16),
//       child: TextFormField(
//         controller: controller,
//         decoration: InputDecoration(
//           labelText: label,
//           border: const OutlineInputBorder(),
//         ),
//       ),
//     );
//   }
// }

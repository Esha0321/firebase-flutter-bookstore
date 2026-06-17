import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ShowUsersPage extends StatefulWidget {
  const ShowUsersPage({super.key});

  @override
  State<ShowUsersPage> createState() => _ShowUsersPageState();
}

class _ShowUsersPageState extends State<ShowUsersPage> {
  final CollectionReference registerusers =
      FirebaseFirestore.instance.collection('registerusers');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          "Registered Users",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.white),
        ),
        backgroundColor: Colors.red,
         foregroundColor: Colors.white,

        centerTitle: true,
        elevation: 3,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: registerusers.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(
              child: Text(
                "No users found!",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          return LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                scrollDirection: Axis.vertical,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Card(
                      elevation: 5,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minWidth: constraints.maxWidth),
                        child: DataTable(
                          columnSpacing: 25,
                          horizontalMargin: 20,
                          headingRowColor: WidgetStateProperty.all(Colors.red[100]),
                          dataRowColor: WidgetStateProperty.all(Colors.white),
                          dividerThickness: 1.2,
                          headingTextStyle: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.black,
                          ),
                          dataTextStyle: const TextStyle(
                            fontSize: 15,
                            color: Colors.black87,
                          ),
                          columns: const [
                            DataColumn(label: Text("Name")),
                            DataColumn(label: Text("Email")),
                            DataColumn(label: Text("Password")),
                            DataColumn(label: Text("Role")),
                            DataColumn(label: Text("Actions")),
                          ],
                          rows: docs.map((e) {
                            final data = e.data() as Map<String, dynamic>;
                            return DataRow(
                              cells: [
                                DataCell(Text(data["Name"] ?? "")),
                                DataCell(Text(data["Email"] ?? "")),
                                DataCell(Text(data["Pass"] ?? "")),
                                DataCell(Text(data["Role"] ?? "")),
                                DataCell(Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit, color: Colors.green),
                                      tooltip: "Edit User",
                                      onPressed: () => _showEditDialog(context, e.id, data),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete, color: Colors.red),
                                      tooltip: "Delete User",
                                      onPressed: () => _confirmDelete(context, e.id),
                                    ),
                                  ],
                                )),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, String docId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete User"),
        content: const Text("Are you sure you want to delete this user?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel")),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await registerusers.doc(docId).delete();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("User deleted successfully!"), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _showEditDialog(BuildContext context, String docId, Map<String, dynamic> data) async {
    final nameController = TextEditingController(text: data['Name'] ?? '');
    final emailController = TextEditingController(text: data['Email'] ?? '');
    final passController = TextEditingController(text: data['Pass'] ?? '');
    final roleController = TextEditingController(text: data['Role'] ?? '');

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Edit User"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildInputField("Name", nameController),
              const SizedBox(height: 10),
              _buildInputField("Email", emailController),
              const SizedBox(height: 10),
              _buildInputField("Password", passController),
              const SizedBox(height: 10),
              _buildInputField("Role", roleController),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Update"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await registerusers.doc(docId).update({
        'Name': nameController.text.trim(),
        'Email': emailController.text.trim(),
        'Pass': passController.text.trim(),
        'Role': roleController.text.trim(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("User updated successfully!"), backgroundColor: Colors.red),
        );
      }
    }
  }

  Widget _buildInputField(String label, TextEditingController controller) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
  }
}

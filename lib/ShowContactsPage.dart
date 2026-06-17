import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ShowContactsPage extends StatefulWidget {
  const ShowContactsPage({super.key});

  @override
  State<ShowContactsPage> createState() => _ShowContactsPageState();
}

class _ShowContactsPageState extends State<ShowContactsPage> {
  final CollectionReference contacts =
      FirebaseFirestore.instance.collection('contacts');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          "Contact Form Submissions",
          style: TextStyle(
              fontWeight: FontWeight.bold, fontSize: 20, color: Colors.white),
        ),
        backgroundColor: Colors.red,
        centerTitle: true,
        elevation: 3,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: contacts.orderBy('timestamp', descending: true).snapshots(),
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
                "No contact submissions found!",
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
                        constraints:
                            BoxConstraints(minWidth: constraints.maxWidth),
                        child: DataTable(
                          columnSpacing: 20,
                          horizontalMargin: 20,
                          headingRowColor:
                              WidgetStateProperty.all(Colors.red[100]),
                          dataRowColor:
                              WidgetStateProperty.all(Colors.white),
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
                            DataColumn(label: Text("Phone")),
                            DataColumn(label: Text("Message")),
                            DataColumn(label: Text("Submitted At")),
                            DataColumn(label: Text("Actions")), // NEW
                          ],
                          rows: docs.map((doc) {
                            final data = doc.data()! as Map<String, dynamic>;
                            final timestamp = data['timestamp'] as Timestamp?;
                            final dateStr = timestamp != null
                                ? DateTime.fromMillisecondsSinceEpoch(
                                        timestamp.millisecondsSinceEpoch)
                                    .toLocal()
                                    .toString()
                                : "N/A";

                            return DataRow(
                              cells: [
                                DataCell(Text(data["name"] ?? "")),
                                DataCell(Text(data["email"] ?? "")),
                                DataCell(Text(data["phone"] ?? "")),
                                DataCell(SizedBox(
                                  width: 200,
                                  child: Text(
                                    data["message"] ?? "",
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                )),
                                DataCell(Text(dateStr)),
                                DataCell(Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit,
                                          color: Colors.orange),
                                      onPressed: () =>
                                          editContact(doc.id, data),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete,
                                          color: Colors.red),
                                      onPressed: () =>
                                          deleteContact(doc.id),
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

  void deleteContact(String docId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirm Delete"),
        content: const Text("Are you sure you want to delete this contact?"),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("Cancel")),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text("Delete", style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm == true) {
      await contacts.doc(docId).delete();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Contact deleted')),
      );
    }
  }

  void editContact(String docId, Map<String, dynamic> data) {
    final nameController = TextEditingController(text: data["name"]);
    final emailController = TextEditingController(text: data["email"]);
    final phoneController = TextEditingController(text: data["phone"]);
    final messageController = TextEditingController(text: data["message"]);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Edit Contact"),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: nameController, decoration: const InputDecoration(labelText: "Name")),
              TextField(controller: emailController, decoration: const InputDecoration(labelText: "Email")),
              TextField(controller: phoneController, decoration: const InputDecoration(labelText: "Phone")),
              TextField(controller: messageController, decoration: const InputDecoration(labelText: "Message")),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          TextButton(
              onPressed: () async {
                await contacts.doc(docId).update({
                  "name": nameController.text,
                  "email": emailController.text,
                  "phone": phoneController.text,
                  "message": messageController.text,
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Contact updated')),
                );
              },
              child: const Text("Save")),
        ],
      ),
    );
  }
}

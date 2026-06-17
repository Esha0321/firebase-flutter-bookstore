import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'Adminindex.dart';

class Showauthor extends StatefulWidget {
  const Showauthor({super.key});

  @override
  _ShowauthorState createState() => _ShowauthorState();
}

class _ShowauthorState extends State<Showauthor> {
  final CollectionReference productcategory =
      FirebaseFirestore.instance.collection('Author_category');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
     
      appBar: AppBar(
        title: const Text("Author List"),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: productcategory.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text("Error: \${snapshot.error}"));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return const Center(child: Text("No Author found!"));
          }

          return LayoutBuilder(
            builder: (context, constraints) {
              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minWidth: constraints.maxWidth),
                    child: Card(
                      elevation: 5,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: DataTable(
                        headingRowColor:
                            WidgetStateProperty.all(Colors.red[100]),
                        columnSpacing: 40,
                        dataRowHeight: 60,
                        columns: const [
                          DataColumn(
                              label: Text("ID",
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16))),
                          DataColumn(
                              label: Text("Name",
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16))),
                          DataColumn(
                              label: Text("Delete",
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16))),
                          DataColumn(
                              label: Text("Update",
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16))),
                        ],
                        rows: List<DataRow>.generate(
                          docs.length,
                          (index) {
                            final e = docs[index];
                            final data = e.data() as Map<String, dynamic>;
                            final id = (data['Auid'] ?? '').toString();
                            final name = (data['Auname'] ?? '').toString();

                            return DataRow(
                              color:
                                  WidgetStateProperty.resolveWith<Color?>(
                                      (Set<WidgetState> states) {
                                return index % 2 == 0
                                    ? Colors.grey[100]
                                    : Colors.white;
                              }),
                              cells: [
                                DataCell(Text(id)),
                                DataCell(Text(name)),
                                DataCell(IconButton(
                                  icon: const Icon(Icons.delete,
                                      color: Colors.red, size: 26),
                                  tooltip: "Delete Author",
                                  onPressed: () async {
                                    final confirm = await showDialog<bool>(
                                      context: context,
                                      builder: (context) => AlertDialog(
                                        title:
                                            const Text("Confirm Delete"),
                                        content: const Text(
                                            "Are you sure you want to delete this author?"),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(context, false),
                                            child: const Text("Cancel"),
                                          ),
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(context, true),
                                            child: const Text("Delete"),
                                          ),
                                        ],
                                      ),
                                    );

                                    if (confirm == true) {
                                      await productcategory.doc(e.id).delete();
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                            content: Text(
                                                "Author Deleted Successfully!")),
                                      );
                                    }
                                  },
                                )),
                                DataCell(IconButton(
                                  icon: const Icon(Icons.edit,
                                      color: Colors.green, size: 26),
                                  tooltip: "Update Author",
                                  onPressed: () async {
                                    final TextEditingController
                                        nameController =
                                        TextEditingController(text: name);

                                    final confirm = await showDialog<bool>(
                                      context: context,
                                      builder: (context) => AlertDialog(
                                        title:
                                            const Text("Update Author"),
                                        content: TextField(
                                          controller: nameController,
                                          decoration: const InputDecoration(
                                              labelText: "Author Name"),
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(context, false),
                                            child: const Text("Cancel"),
                                          ),
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(context, true),
                                            child: const Text("Update"),
                                          ),
                                        ],
                                      ),
                                    );

                                    if (confirm == true) {
                                      await productcategory.doc(e.id).update({
                                        'Auname':
                                            nameController.text.trim(),
                                      });
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                            content: Text(
                                                "Author Updated Successfully!")),
                                      );
                                    }
                                  },
                                )),
                              ],
                            );
                          },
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
}

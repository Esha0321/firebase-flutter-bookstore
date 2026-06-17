import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'Adminindex.dart';

class ShowCategory extends StatefulWidget {
  const ShowCategory({super.key});

  @override
  _ShowCategoryState createState() => _ShowCategoryState();
}

class _ShowCategoryState extends State<ShowCategory> {
  final CollectionReference productcategory =
      FirebaseFirestore.instance.collection('productcategory');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
   
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          "Product Categories",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 4,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: productcategory.snapshots(),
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
                "No categories found!",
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
                    padding: const EdgeInsets.all(16.0),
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
                            DataColumn(label: Text("ID")),
                            DataColumn(label: Text("Name")),
                            DataColumn(label: Text("Delete")),
                            DataColumn(label: Text("Edit")),
                          ],
                          rows: docs.map((e) {
                            final data = e.data() as Map<String, dynamic>;
                            return DataRow(
                              cells: [
                                DataCell(Text(data["catid"]?.toString() ?? "")),
                                DataCell(Text(data["catname"]?.toString() ?? "")),
                                DataCell(
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    tooltip: "Delete Category",
                                    onPressed: () => _confirmDelete(context, e.id),
                                  ),
                                ),
                                DataCell(
                                  IconButton(
                                    icon: const Icon(Icons.edit, color: Colors.green),
                                    tooltip: "Edit Category",
                                    onPressed: () =>
                                        _showUpdateDialog(context, e.id, data),
                                  ),
                                ),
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
        title: const Text("Confirm Delete"),
        content: const Text("Are you sure you want to delete this category?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Delete"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await productcategory.doc(docId).delete();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Category Deleted Successfully!")),
        );
      }
    }
  }

  Future<void> _showUpdateDialog(
      BuildContext context, String docId, Map<String, dynamic> data) async {
    final TextEditingController catname =
        TextEditingController(text: data['catname']);

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Update Category"),
        content: TextField(
          controller: catname,
          decoration: const InputDecoration(
            labelText: "Category Name",
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Update"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await productcategory.doc(docId).update({
        'catname': catname.text.trim(),
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Category Updated Successfully!")),
        );
      }
    }
  }
}



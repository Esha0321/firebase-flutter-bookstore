import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'Adminindex.dart';

class Showgenre extends StatefulWidget {
  const Showgenre({super.key});

  @override
  _ShowgenreState createState() => _ShowgenreState();
}

class _ShowgenreState extends State<Showgenre> {
  final CollectionReference productcategory =
      FirebaseFirestore.instance.collection('genre_category');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
    
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          "Genre List",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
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
                "No Genre found!",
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
                          columnSpacing: 30,
                          horizontalMargin: 20,
                          headingRowColor:
                              WidgetStateProperty.all(Colors.red[100]),
                          dataRowColor:
                              WidgetStateProperty.all(Colors.white),
                          dividerThickness: 1,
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
                            DataColumn(label: Text("Update")),
                          ],
                          rows: docs.map((e) {
                            final data = e.data() as Map<String, dynamic>;
                            return DataRow(
                              cells: [
                                DataCell(Text((data['gtid'] ?? '').toString())),
                                DataCell(Text((data['gname'] ?? '').toString())),
                                DataCell(
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    tooltip: "Delete Genre",
                                    onPressed: () async {
                                      final confirm = await showDialog<bool>(
                                        context: context,
                                        builder: (context) => AlertDialog(
                                          title: const Text("Confirm Delete"),
                                          content: const Text(
                                              "Are you sure you want to delete this Genre?"),
                                          actions: [
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(context, false),
                                              child: const Text("Cancel"),
                                            ),
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(context, true),
                                              child: const Text(
                                                "Delete",
                                                style: TextStyle(color: Colors.red),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                      if (confirm == true) {
                                        await productcategory.doc(e.id).delete();
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content:
                                                Text("Genre Deleted Successfully!"),
                                            backgroundColor: Colors.red,
                                          ),
                                        );
                                      }
                                    },
                                  ),
                                ),
                                DataCell(
                                  IconButton(
                                    icon: const Icon(Icons.edit, color: Colors.green),
                                    tooltip: "Edit Genre",
                                    onPressed: () async {
                                      final TextEditingController catname =
                                          TextEditingController(text: data['gname']);

                                      final confirm = await showDialog<bool>(
                                        context: context,
                                        builder: (context) => AlertDialog(
                                          title: const Text("Update Genre"),
                                          content: TextField(
                                            controller: catname,
                                            decoration: const InputDecoration(
                                              labelText: "Genre Name",
                                              border: OutlineInputBorder(),
                                            ),
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(context, false),
                                              child: const Text("Cancel"),
                                            ),
                                            ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.red
                                              ),
                                              onPressed: () =>
                                                  Navigator.pop(context, true),
                                              child: const Text("Update"),
                                            ),
                                          ],
                                        ),
                                      );

                                      if (confirm == true) {
                                        await productcategory.doc(e.id).update({
                                          'gname': catname.text.trim(),
                                        });
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content: Text("Genre Updated Successfully!"),
                                            backgroundColor: Colors.red,
                                          ),
                                        );
                                      }
                                    },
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
}

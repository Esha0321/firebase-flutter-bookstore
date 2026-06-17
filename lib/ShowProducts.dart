import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:myap/AddCategory.dart';
// import 'package:myap/AddProduct.dart';
import 'package:myap/Homepage.dart';
import 'package:myap/ShowCategory.dart';
import 'Adminindex.dart';

class ShowProducts extends StatefulWidget {
  const ShowProducts({super.key});

  @override
  State<ShowProducts> createState() => _ShowProductTableState();
}

class _ShowProductTableState extends State<ShowProducts> {
  List<Map<String, dynamic>> productList = [];
  Map<String, String> categoryMap = {}; // catid => catname

  @override
  void initState() {
    super.initState();
    fetchAllData();
  }

  void fetchAllData() async {
    // Step 1: Fetch categories
    final categorySnapshot =
        await FirebaseFirestore.instance.collection('productcategory').get();

    final Map<String, String> tempMap = {};
    for (var doc in categorySnapshot.docs) {
      tempMap[doc['catid']] = doc['catname'];
    }

    // Step 2: Fetch products
    final productSnapshot =
        await FirebaseFirestore.instance.collection('products').get();

    setState(() {
      categoryMap = tempMap;
      productList = productSnapshot.docs
          .map((doc) => {
                'id': doc.id,
                ...doc.data(),
              })
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("All Categories Book"),
      backgroundColor: Colors.red,
        foregroundColor: Colors.white,),
      body: productList.isEmpty
          ? const Center(
              child: CircularProgressIndicator()) // Loading while fetching
          : SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('ID')),
                  DataColumn(label: Text('Name')),
                  DataColumn(label: Text('Image')),
                  DataColumn(label: Text('Category')),
                  DataColumn(label: Text('Price')),
                  DataColumn(label: Text('Description')),
                  DataColumn(label: Text('Author')),
                  DataColumn(label: Text('Genre')),
                  DataColumn(label: Text('Delete')),
                  DataColumn(label: Text('Update')),
                ],
                rows: productList.map((product) {
                  final String catId = product['prodcatid'] ?? '';
                  final String catName = categoryMap[catId] ?? 'Unknown';
                  String imageUrl = product['image'] ?? '';

                  return DataRow(
                    cells: [
                      DataCell(Text(product['prodid'] ?? product['id'] ?? '')),
                      DataCell(Text(product['prodname'] ?? '')),
                      DataCell(Text(product['image'] ?? '')),
                      DataCell(Text(catName)),
                      DataCell(Text(product['prodprice'] ?? '')),
                      DataCell(Text(product['proddescrp'] ?? '')),
                      DataCell(Text(product['author'] ?? '')),
                      DataCell(Text(product['genre'] ?? '')),
                      DataCell(
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () async {
                            await FirebaseFirestore.instance
                                .collection('products')
                                .doc(product['id'])
                                .delete();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Product Deleted")),
                            );
                            fetchAllData(); // refresh
                          },
                        ),
                      ),
                      DataCell(
                        IconButton(
                          icon: const Icon(Icons.update, color: Colors.green),
                          onPressed: () async {
                            final TextEditingController prodNameController =
                                TextEditingController(
                              text: product['prodname'] ?? '',
                            );

                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text("Update Product Name"),
                                content: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    TextField(
                                      controller: prodNameController,
                                      decoration: const InputDecoration(
                                          labelText: "Product Name"),
                                    ),
                                  ],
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
                              await FirebaseFirestore.instance
                                  .collection('products')
                                  .doc(product['id'])
                                  .update({
                                'prodname': prodNameController.text.trim()
                              });

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content:
                                        Text("Product updated successfully!")),
                              );

                              fetchAllData(); // Refresh after update
                            }
                          },
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
      drawer: const Adminindex(),
    );
  }
}

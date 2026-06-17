import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'Adminindex.dart';

class iShowProducts extends StatefulWidget {
  const iShowProducts({super.key});

  @override
  State<iShowProducts> createState() => _iShowProductTableState();
}

class _iShowProductTableState extends State<iShowProducts> {
  List<Map<String, dynamic>> productList = [];
  List<String> docIds = [];
  Map<String, String> categoryMap = {};

  @override
  void initState() {
    super.initState();
    fetchAllData();
  }

  void fetchAllData() async {
    final categorySnapshot =
        await FirebaseFirestore.instance.collection('image_productcategory').get();

    final Map<String, String> tempMap = {};
    for (var doc in categorySnapshot.docs) {
      tempMap[doc['catid']] = doc['catname'];
    }

    final productSnapshot =
        await FirebaseFirestore.instance.collection('image_products').get();

    setState(() {
      categoryMap = tempMap;
      productList = productSnapshot.docs
          .map((doc) => doc.data())
          .toList();
      docIds = productSnapshot.docs.map((doc) => doc.id).toList();
    });
  }

  void deleteProduct(String docId) async {
    await FirebaseFirestore.instance.collection('image_products').doc(docId).delete();
    fetchAllData();
  }

  void showEditDialog(Map<String, dynamic> product, String docId) {
    final nameController = TextEditingController(text: product['prodname']);
    final priceController = TextEditingController(text: product['prodprice']);
    final descrpController = TextEditingController(text: product['proddescrp']);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Edit Product"),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: "Name"),
              ),
              TextField(
                controller: priceController,
                decoration: const InputDecoration(labelText: "Price"),
              ),
              TextField(
                controller: descrpController,
                decoration: const InputDecoration(labelText: "Description"),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              await FirebaseFirestore.instance
                  .collection('image_products')
                  .doc(docId)
                  .update({
                'prodname': nameController.text,
                'prodprice': priceController.text,
                'proddescrp': descrpController.text,
              });

              Navigator.pop(context);
              fetchAllData();
            },
            child: const Text("Update"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const Adminindex(),
      appBar: AppBar(title: const Text("Image Product Table"),
      backgroundColor: Colors.red,
        foregroundColor: Colors.white,),
      body: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 1000),
          child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: DataTable(
              columns: const [
                DataColumn(label: Text('ID')),
                DataColumn(label: Text('Name')),
                DataColumn(label: Text('Category')),
                DataColumn(label: Text('Price')),
                DataColumn(label: Text('Description')),
                DataColumn(label: Text('Actions')),
              ],
              rows: List.generate(productList.length, (index) {
                final product = productList[index];
                final docId = docIds[index];
                final catId = product['prodcatid'] ?? '';
                final catName = categoryMap[catId] ?? 'Unknown';

                return DataRow(
                  cells: [
                    DataCell(Text(product['prodid'] ?? '')),
                    DataCell(Text(product['prodname'] ?? '')),
                    DataCell(Text(catName)),
                    DataCell(Text(product['prodprice'] ?? '')),
                    DataCell(
                      SizedBox(
                        width: 200,
                        child: Text(
                          product['proddescrp'] ?? '',
                          overflow: TextOverflow.ellipsis,
                          maxLines: 3,
                        ),
                      ),
                    ),
                    DataCell(
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () => showEditDialog(product, docId),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => deleteProduct(docId),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}


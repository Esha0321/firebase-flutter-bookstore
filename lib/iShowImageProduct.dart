import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'Adminindex.dart';

class iShowImageProducts extends StatefulWidget {
  const iShowImageProducts({super.key});

  @override
  State<iShowImageProducts> createState() => _iShowImageProductsState();
}

class _iShowImageProductsState extends State<iShowImageProducts> {
  List<Map<String, dynamic>> productList = [];
  List<String> docIds = [];
  List<Map<String, dynamic>> categoryList = [];

  @override
  void initState() {
    super.initState();
    fetchAllData();
  }

  Future<void> fetchAllData() async {
    final productSnapshot =
        await FirebaseFirestore.instance.collection('image_products').get();

    final categorySnapshot =
        await FirebaseFirestore.instance.collection('productcategory').get();

    setState(() {
      productList = productSnapshot.docs
          .map((doc) => doc.data())
          .toList();
      docIds = productSnapshot.docs.map((doc) => doc.id).toList();
      categoryList = categorySnapshot.docs
          .map((doc) => {
                'catid': doc['catid'].toString(),
                'catname': doc['catname'],
              })
          .toList();
    });
  }

  void deleteProduct(String docId) async {
    await FirebaseFirestore.instance
        .collection('image_products')
        .doc(docId)
        .delete();
    fetchAllData();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Product deleted successfully")),
    );
  }

  void showEditDialog(Map<String, dynamic> product, String docId) {
    final nameController =
        TextEditingController(text: product['prodname'] ?? '');
    final priceController =
        TextEditingController(text: '${product['prodprice'] ?? ''}');
    final descrpController =
        TextEditingController(text: product['proddescrp'] ?? '');

    String selectedCatId = product['prodcatid']?.toString() ?? '';
    String selectedCatName = product['prodcatname'] ?? '';

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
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
                    decoration:
                        const InputDecoration(labelText: "Description"),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: selectedCatId.isNotEmpty ? selectedCatId : null,
                    decoration: const InputDecoration(labelText: "Category"),
                    items: categoryList.map((category) {
                      return DropdownMenuItem<String>(
                        value: category['catid'],
                        child: Text(category['catname']),
                      );
                    }).toList(),
                    onChanged: (newCatId) {
                      final selected = categoryList.firstWhere(
                          (cat) => cat['catid'] == newCatId,
                          orElse: () => {'catid': '', 'catname': 'Unknown'});
                      setStateDialog(() {
                        selectedCatId = selected['catid'];
                        selectedCatName = selected['catname'];
                      });
                    },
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
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,

                ),
                onPressed: () async {
                  await FirebaseFirestore.instance
                      .collection('image_products')
                      .doc(docId)
                      .update({
                    'prodname': nameController.text,
                    'prodprice': priceController.text,
                    'proddescrp': descrpController.text,
                    'prodcatid': selectedCatId,
                    'prodcatname': selectedCatName,
                  });

                  Navigator.pop(context);
                  fetchAllData();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Product updated")),
                  );
                },
                child: const Text("Update"),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
     
      appBar: AppBar(
        title: const Text("Book Table"),
        backgroundColor: Colors.red,
      ),
      body: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 1000),
          child: Card(
            elevation: 6,
            color: Colors.white,
            margin: const EdgeInsets.all(20),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: DataTable(
                  columnSpacing: 20,
                  headingRowColor:
                      WidgetStateProperty.all(Colors.red[100]),
                  columns: const [
                    DataColumn(label: Text("Name")),
                    DataColumn(label: Text("Image")),
                    DataColumn(label: Text("Category")),
                    DataColumn(label: Text("Price")),
                    DataColumn(label: Text("Description")),
                    DataColumn(label: Text("Actions")),
                  ],
                  rows: List.generate(productList.length, (index) {
                    final product = productList[index];
                    final docId = docIds[index];

                    return DataRow(
                      color: WidgetStateProperty.resolveWith<Color?>(
                          (Set<WidgetState> states) {
                        return index % 2 == 0
                            ? Colors.grey[100]
                            : Colors.white;
                      }),
                      cells: [
                        DataCell(Text(product['prodname'] ?? '')),
                        DataCell(
                          product['image_url'] != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: Image.network(
                                    product['image_url'],
                                    width: 50,
                                    height: 70,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : const Text("No Image"),
                        ),
                        DataCell(Text(product['prodcatname'] ?? 'Unknown')),
                        DataCell(Text('${product['prodprice'] ?? ''}')),
                        DataCell(SizedBox(
                          width: 250,
                          child: Text(
                            product['proddescrp'] ?? 'No Description',
                            overflow: TextOverflow.ellipsis,
                            maxLines: 3,
                             style: const TextStyle(color: Colors.black87),
                          ),
                        )),
                        DataCell(Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit,
                                  color: Colors.green),
                              tooltip: "Edit Product",
                              onPressed: () => showEditDialog(product, docId),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete,
                                  color: Colors.red),
                              tooltip: "Delete Product",
                              onPressed: () => deleteProduct(docId),
                            ),
                          ],
                        )),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

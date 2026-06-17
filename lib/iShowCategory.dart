import 'dart:js_interop';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'AddCategory.dart';
import 'ShowCategory.dart';
import 'Adminindex.dart';
import 'iAddcategory.dart';
import 'iAddProduct.dart';
import 'ShowProducts.dart';

class iShowCategory extends StatefulWidget {
  const iShowCategory({super.key});

  @override
  _iShowCategoryState createState() => _iShowCategoryState();
}

class _iShowCategoryState extends State<iShowCategory> {
  final CollectionReference productcategory =
      FirebaseFirestore.instance.collection('image_productcategory');
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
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
            return const Center(child: Text("No users found!"));
          }
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [
                DataColumn(label: Text("ID")),
                DataColumn(label: Text("NAME")),
                DataColumn(label: Text("ACTION")),
                DataColumn(label: Text("ACTION")),
              ],
              rows: docs.map((e) {
                final data = e.data() as Map<String, dynamic>;
                return DataRow(
                  cells: [
                    DataCell(Text((data['catid'] ?? '').toString())),
                    DataCell(Text((data['catname'] ?? '').toString())),
                    const DataCell(Text("update")),
                    const DataCell(Text("delete")),
                  ],
                );
              }).toList(),
            ),
          );
        },
      ),
      drawer: const Adminindex(),
    );
  }
}

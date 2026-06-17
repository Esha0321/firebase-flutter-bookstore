import 'package:myap/Adminindex.dart';
import 'iShowCategory.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'ShowAuthor.dart';

class Iaddauthor extends StatefulWidget {
  const Iaddauthor({super.key});

  @override
  _IaddauthorState createState() => _IaddauthorState();
}

class _IaddauthorState extends State<Iaddauthor> {
  final TextEditingController auidcontroller = TextEditingController();
  final TextEditingController aunamecontroller = TextEditingController();

  final CollectionReference productcategory =
      FirebaseFirestore.instance.collection("Author_category");

  @override
  void savecategory() async {
    String auid = auidcontroller.text.trim();
    String auname = aunamecontroller.text.trim();

    if (auname.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter an Author name")),
      );
      return;
    }

    try {
      await productcategory.doc(auid).set({
        'Auid': auid,
        'Auname': auname,
        'createdAt': Timestamp.now(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Author added successfully")),
      );

      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const Showauthor()),
      );

      aunamecontroller.clear();
      auidcontroller.clear();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.red[700],
        title: const Text("Add Author"),
          foregroundColor: Colors.white,

      ),
   
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              elevation: 10,
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: auidcontroller,
                      decoration: InputDecoration(
                        labelText: 'Author ID',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.red.shade700, width: 2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: aunamecontroller,
                      decoration: InputDecoration(
                        labelText: 'Author Name',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.red.shade700, width: 2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    ElevatedButton(
                      onPressed: savecategory,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red[700],
                        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Save Author',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold,color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

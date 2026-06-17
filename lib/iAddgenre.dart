import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:myap/showgenre.dart';
import 'Adminindex.dart';

class Iaddgenre extends StatefulWidget {
  const Iaddgenre({super.key});

  @override
  _IaddgenreState createState() => _IaddgenreState();
}

class _IaddgenreState extends State<Iaddgenre> {
  final TextEditingController gnamecontroller = TextEditingController();

  final CollectionReference productcategory =
      FirebaseFirestore.instance.collection("genre_category");

  void savecategory() async {
    String id = productcategory.doc().id; // auto-generated ID
    String name = gnamecontroller.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a Genre name")),
      );
      return;
    }

    try {
      await productcategory.doc(id).set({
        'gtid': id,
        'gname': name,
        'createdAt': Timestamp.now(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Genre added successfully")),
      );

      gnamecontroller.clear();

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const Showgenre()),
      );
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.red[700],
        title: const Text("Add Genre"),
        foregroundColor: Colors.white,

      ),
    
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              elevation: 10,
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: gnamecontroller,
                      decoration: InputDecoration(
                        labelText: 'Genre Name',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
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
                        'Save Genre',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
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

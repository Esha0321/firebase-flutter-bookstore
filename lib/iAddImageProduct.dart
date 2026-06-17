import 'dart:typed_data';
import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

import 'iShowImageProduct.dart';

class iAddImageProduct extends StatefulWidget {
  const iAddImageProduct({super.key});

  @override
  State<iAddImageProduct> createState() => _iAddImageProductState();
}

class _iAddImageProductState extends State<iAddImageProduct> {
  final _addimageformKey = GlobalKey<FormState>();
  final prodIdController = TextEditingController();
  final prodNameController = TextEditingController();
  final prodPriceController = TextEditingController();
  final prodDescController = TextEditingController();

  String? selectedCategoryId;
  String? selectedAuthorId;
  String? selectedGenreId;
  String cloudinaryUrl = '';
  Uint8List? _webImage;
  File? _image;
  XFile? _pickedFile;
  bool uploading = false;

  List<Map<String, dynamic>> categories = [];
  List<Map<String, dynamic>> authors = [];
  List<Map<String, dynamic>> genres = [];

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  void _initializeData() {
    prodIdController.text =
        FirebaseFirestore.instance.collection('image_products').doc().id;
    _fetchCategories();
    _fetchAuthors();
    _fetchGenres();
  }

  Future<void> _fetchCategories() async {
    final snapshot =
        await FirebaseFirestore.instance.collection('productcategory').get();
    setState(() {
      categories = snapshot.docs
          .map((doc) => {'id': doc.id, 'name': doc['catname']})
          .toList();
    });
  }

  Future<void> _fetchAuthors() async {
    final snapshot =
        await FirebaseFirestore.instance.collection('Author_category').get();
    setState(() {
      authors = snapshot.docs
          .map((doc) => {'id': doc.id, 'name': doc['Auname']})
          .toList();
    });
  }

  Future<void> _fetchGenres() async {
    final snapshot =
        await FirebaseFirestore.instance.collection('genre_category').get();
    setState(() {
      genres = snapshot.docs
          .map((doc) => {'id': doc.id, 'name': doc['gname']})
          .toList();
    });
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      _pickedFile = picked;
      if (kIsWeb) {
        final bytes = await picked.readAsBytes();
        setState(() => _webImage = bytes);
      } else {
        setState(() => _image = File(picked.path));
      }
    }
  }

  Future<void> _uploadImageToCloudinary() async {
    if (_pickedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('⚠️ Please pick an image first')),
      );
      return;
    }

    setState(() => uploading = true);

    try {
      final uri =
          Uri.parse('https://api.cloudinary.com/v1_1/dpurovbtk/image/upload');

      var request = http.MultipartRequest('POST', uri)
        ..fields['upload_preset'] = 'my_images';

      if (kIsWeb) {
        request.files.add(http.MultipartFile.fromBytes('file', _webImage!,
            filename: _pickedFile!.name));
      } else {
        request.files
            .add(await http.MultipartFile.fromPath('file', _image!.path));
      }

      final response = await request.send();
      final resStr = await response.stream.bytesToString();
      final resJson = json.decode(resStr);

      if (response.statusCode == 200) {
        setState(() => cloudinaryUrl = resJson['secure_url']);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Image uploaded!')),
        );
      } else {
        throw Exception('Upload failed with status ${response.statusCode}');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Upload failed: ${e.toString()}')),
      );
    } finally {
      setState(() => uploading = false);
    }
  }

  void _saveProduct() async {
    if (!_addimageformKey.currentState!.validate() ||
        cloudinaryUrl.isEmpty ||
        selectedCategoryId == null ||
        selectedAuthorId == null ||
        selectedGenreId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⚠️ Fill all fields and upload image")),
      );
      return;
    }

    final category = categories.firstWhere(
        (cat) => cat['id'] == selectedCategoryId,
        orElse: () => {'name': 'Unknown'});
    final author = authors.firstWhere((auth) => auth['id'] == selectedAuthorId,
        orElse: () => {'name': 'Unknown'});
    final genre = genres.firstWhere((gen) => gen['id'] == selectedGenreId,
        orElse: () => {'name': 'Unknown'});

    final productData = {
      'prodid': prodIdController.text.trim(),
      'prodname': prodNameController.text.trim(),
      'prodcatid': selectedCategoryId,
      'prodcatname': category['name'],
      'authorid': selectedAuthorId,
      'authorname': author['name'],
      'genreid': selectedGenreId,
      'genrename': genre['name'],
      'prodprice': prodPriceController.text.trim(),
      'proddescrp': prodDescController.text.trim(),
      'image_url': cloudinaryUrl,
    };

    try {
      await FirebaseFirestore.instance
          .collection('image_products')
          .doc(prodIdController.text.trim())
          .set(productData);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Book Saved!")),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const iShowImageProducts()),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Error saving product: ${e.toString()}")),
      );
    }
  }

  Widget _inputField({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
      validator: (value) => value!.isEmpty ? 'Required' : null,
    );
  }

  Widget _dropdown({
    required String label,
    required String? value,
    required List<Map<String, dynamic>> items,
    required Function(String?) onChanged,
  }) {
    return LayoutBuilder(builder: (context, constraints) {
      return ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 300),
        child: DropdownButtonFormField<String>(
          isExpanded: true,
          initialValue: value,
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
          items: items
              .map((item) => DropdownMenuItem<String>(
                    value: item['id'],
                    child: Text(
                      item['name'],
                      overflow: TextOverflow.ellipsis,
                    ),
                  ))
              .toList(),
          onChanged: onChanged,
          validator: (value) => value == null ? 'Required' : null,
        ),
      );
    });
  }

  Widget _buildImagePreview() {
    if (cloudinaryUrl.isNotEmpty) {
      return Image.network(cloudinaryUrl, height: 150);
    } else if (kIsWeb && _webImage != null) {
      return Image.memory(_webImage!, height: 150);
    } else if (!kIsWeb && _image != null) {
      return Image.file(_image!, height: 150);
    }
    return const Text("No image selected");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Book"),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Form(
                key: _addimageformKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _inputField(label: 'Book ID', controller: prodIdController),
                    const SizedBox(height: 12),
                    _inputField(
                        label: 'Book Name', controller: prodNameController),
                    const SizedBox(height: 12),
                    _dropdown(
                      label: 'Category',
                      value: selectedCategoryId,
                      items: categories,
                      onChanged: (val) =>
                          setState(() => selectedCategoryId = val),
                    ),
                    const SizedBox(height: 12),
                    _dropdown(
                      label: 'Author',
                      value: selectedAuthorId,
                      items: authors,
                      onChanged: (val) =>
                          setState(() => selectedAuthorId = val),
                    ),
                    const SizedBox(height: 12),
                    _dropdown(
                      label: 'Genre',
                      value: selectedGenreId,
                      items: genres,
                      onChanged: (val) =>
                          setState(() => selectedGenreId = val),
                    ),
                    const SizedBox(height: 12),
                    _inputField(
                      label: 'Price',
                      controller: prodPriceController,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 12),
                    _inputField(
                      label: 'Description',
                      controller: prodDescController,
                    ),
                    const SizedBox(height: 20),
                    Center(child: _buildImagePreview()),
                    const SizedBox(height: 10),
                    uploading
                        ? const Center(child: CircularProgressIndicator())
                        : Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            alignment: WrapAlignment.center,
                            children: [
                              ElevatedButton(
                                onPressed: _pickImage,
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red),
                                child: const Text("Pick Image",
                                    style: TextStyle(color: Colors.white)),
                              ),
                              ElevatedButton(
                                onPressed: _uploadImageToCloudinary,
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red),
                                child: const Text("Upload Image",
                                    style: TextStyle(color: Colors.white)),
                              ),
                            ],
                          ),
                    const SizedBox(height: 30),
                    ElevatedButton(
                      onPressed: _saveProduct,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        minimumSize: const Size(double.infinity, 50),
                      ),
                      child: const Text("Save Product",
                          style: TextStyle(color: Colors.white)),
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

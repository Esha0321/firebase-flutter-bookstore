import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'Adminindex.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart'; // for kIsWeb
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:myap/imageUpload.dart';
import 'package:myap/ImageListScreen.dart';
import 'Homepage.dart';
import 'ShowProducts.dart';
// import 'AddProduct.dart';

class ImageUpload extends StatefulWidget {
  const ImageUpload({super.key});

  @override
  _ImageUploadState createState() => _ImageUploadState();
}

class _ImageUploadState extends State<ImageUpload> {
  File? _image; // for mobile
  Uint8List? _webImage; // for web
  XFile? _pickedFile; // for upload both
  final ImagePicker _picker = ImagePicker();
  final TextEditingController _nameController = TextEditingController();

  String cloudinaryUrl = '';
  bool uploading = false;

  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      _pickedFile = picked;
      if (kIsWeb) {
        final bytes = await picked.readAsBytes();
        setState(() {
          _webImage = bytes;
        });
      } else {
        setState(() {
          _image = File(picked.path);
        });
      }
    }
  }

  Future<void> _uploadToCloudinary() async {
    if (_pickedFile == null || _nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select image & enter name')),
      );
      return;
    }

    setState(() {
      uploading = true;
    });

    const cloudName = 'dpurovbtk';
    const uploadPreset = 'my_images';

    final uri =
        Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload');

    var request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = uploadPreset;

    if (kIsWeb) {
      request.files.add(http.MultipartFile.fromBytes(
        'file',
        _webImage!,
        filename: _pickedFile!.name,
      ));
    } else {
      request.files.add(await http.MultipartFile.fromPath(
        'file',
        _image!.path,
      ));
    }

    final response = await request.send();

    if (response.statusCode == 200) {
      final resStr = await response.stream.bytesToString();
      final resJson = json.decode(resStr);

      setState(() {
        cloudinaryUrl = resJson['secure_url'];
      });

      await FirebaseFirestore.instance.collection('uploaded_images').add({
        'name': _nameController.text.trim(),
        'image_url': cloudinaryUrl,
        'timestamp': FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Uploaded and saved to Firestore')),
      );
    } else {
      print('Upload failed. Status code: ${response.statusCode}');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Upload failed')),
      );
    }

    setState(() {
      uploading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget imagePreview = const Text('No image selected');
    if (kIsWeb && _webImage != null) {
      imagePreview = Image.memory(_webImage!, height: 200);
    } else if (!kIsWeb && _image != null) {
      imagePreview = Image.file(_image!, height: 200);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Upload Image to Cloudinary')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Enter your name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              imagePreview,
              const SizedBox(height: 20),
              uploading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: _pickImage,
                      child: const Text('Pick Image'),
                    ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: _uploadToCloudinary,
                child: const Text('Upload'),
              ),
              const SizedBox(height: 20),
              if (cloudinaryUrl.isNotEmpty) ...[
                const Text("Image Uploaded:"),
                SelectableText(cloudinaryUrl),
                Image.network(cloudinaryUrl, height: 200),
              ],
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ImageListScreen()),
                  );
                },
                child: const Text('View Uploaded Images'),
              ),
            ],
          ),
        ),
      ),
      drawer: const Adminindex(),
    );
  }
}

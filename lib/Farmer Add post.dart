import 'dart:io'; // Required for File operations
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'Farmer View Post.dart';




class AddPostPage extends StatefulWidget {
  @override
  _AddPostPageState createState() => _AddPostPageState();
}

class _AddPostPageState extends State<AddPostPage> {
  // List to store product data
  List<Map<String, String>> products = [];

  // Controllers to manage input

  final descriptionController = TextEditingController();
  XFile? _image;

  // Image picking methods
  _imgFromGallery() async {
    try {
      XFile? image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
      );
      if (image != null) {
        setState(() {
          _image = image;
        });
      }
    } catch (e) {
      print("Error picking image from gallery: $e");
    }
  }

  _imgFromCamera() async {
    try {
      XFile? image = await ImagePicker().pickImage(
        source: ImageSource.camera,
        imageQuality: 50,
      );
      if (image != null) {
        setState(() {
          _image = image;
        });
      }
    } catch (e) {
      print("Error picking image from camera: $e");
    }
  }

  // Method to show image picker options
  void _showPicker(context) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext bc) {
        return SafeArea(
          child: Container(
            child: Wrap(
              children: <Widget>[
                ListTile(
                  leading: Icon(Icons.photo_library),
                  title: Text('Photo Library'),
                  onTap: () {
                    _imgFromGallery();
                    Navigator.of(context).pop();
                  },
                ),
                ListTile(
                  leading: Icon(Icons.photo_camera),
                  title: Text('Camera'),
                  onTap: () {
                    _imgFromCamera();
                    Navigator.of(context).pop();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF7E3), // Light background

      appBar: AppBar(
        title: const Text("Manage Products",style: TextStyle(
          fontSize: 24,
          fontFamily: 'Helvetica', // Uses custom font
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),),
        centerTitle: true, // Center-align the title for better visuals
        backgroundColor: const Color(0xFF9ABD6A),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Section Header
              const Text(
                "Add Product Details",
                style: TextStyle(
                  fontSize: 22.0,
                  fontWeight: FontWeight.bold,
                  color: Colors.indigo,
                ),
              ),
              const SizedBox(height: 20),

              // Product Description Input
              TextField(
                controller: descriptionController,
                decoration: InputDecoration(
                  labelText: "Product Description",
                  labelStyle: const TextStyle(color: Colors.indigo),
                  filled: true,
                  fillColor: Colors.grey[200], // Light background for input
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                    borderSide: BorderSide.none, // No border for a clean look
                  ),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 20),

              // Image Picker Section
              GestureDetector(
                onTap: () {
                  _showPicker(context);
                },
                child: Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(12.0),
                    border: Border.all(color: Colors.grey),
                  ),
                  child: _image == null
                      ? const Center(
                    child: Text(
                      "Tap to select an image",
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                  )
                      : ClipRRect(
                    borderRadius: BorderRadius.circular(12.0),
                    child: Image.file(
                      File(_image!.path),
                      fit: BoxFit.cover,
                      width: double.infinity,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Add Product Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    final sh = await SharedPreferences.getInstance();
                    String description = descriptionController.text.toString();

                    String url = sh.getString("url").toString();
                    var uri = Uri.parse(url + 'farmer_add_post');
                    var request = http.MultipartRequest('POST', uri);

                    if (_image != null) {
                      request.files.add(
                        await http.MultipartFile.fromPath('image', _image!.path),
                      );
                    }
                    request.fields['description'] = description;
                    request.fields['fid'] = sh.getString("fid").toString();

                    var response = await request.send();

                    if (response.statusCode == 200) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Successfully Registered'),
                          duration: Duration(seconds: 4),
                        ),
                      );
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => ViewPostPage()),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Failed to upload image'),
                        ),
                      );
                    }
                  },
                  child: const Text(
                    "Add Product",
                    style: TextStyle(
                      fontSize: 18.0,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                    backgroundColor: Colors.indigo,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

}

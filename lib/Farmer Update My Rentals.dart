
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'home.dart';

class UpdateRentalPage extends StatefulWidget {
  @override
  _UpdateRentalPageState createState() => _UpdateRentalPageState();
}

class _UpdateRentalPageState extends State<UpdateRentalPage> {
  // List to store product data
  List<Map<String, String>> Rental = [];

  // Controllers to manage input
  List<String> id_ = [];
  List<String> name_ = [];
  List<String> price_ = [];
  List<String> image_ = [];
  List<String> quantity_ = [];
  List<String> description_ = [];
  List<String> category_ = [];
  List<String> phone_ = [];
  List<String> place_ = [];

  @override
  void initState() {
    super.initState();
    view_data();
  }


  final nameController = TextEditingController();
  final categoryController = TextEditingController();
  final quantityController = TextEditingController();
  final descriptionController = TextEditingController();
  final priceController = TextEditingController();
  final imageController = TextEditingController();
  final phoneController = TextEditingController();
  final placeController = TextEditingController();
  void view_data() async {
    // List<String> id = [];
    // List<String> name = [];
    // List<String> price = [];
    // List<String> quantity = [];
    // List<String> description = [];
    // List<String> category = [];
    // List<String> image = [];

    try {
      final pref = await SharedPreferences.getInstance();
      String ip = pref.getString("url") ?? "";
      String url = ip+"farmer_view_one_rental_info";
      print(url);

      var data = await http.post(
          Uri.parse(url), body: {"mrid": pref.getString("mrid").toString()});
      var jsondata = json.decode(data.body);
      print("API Response: ${json.encode(jsondata)}"); // Debugging
      if (jsondata['status'] == "success") {
        var rentalData = jsondata['data']; // Adjust if needed
        setState(() {
          nameController.text = rentalData['name']?.toString() ?? '';
          priceController.text = rentalData['price']?.toString() ?? '';
          quantityController.text = rentalData['quantity']?.toString() ?? '';
          descriptionController.text = rentalData['description']?.toString() ?? '';
          categoryController.text = rentalData['category']?.toString() ?? '';
          imageController.text = rentalData['image']?.toString() ?? '';
          phoneController.text = rentalData['phone']?.toString() ?? '';
          placeController.text = rentalData['place']?.toString() ?? '';
        });
      } else {
        print("Error: ${jsondata['message']}");
      }

    } catch (e) {
      print("Error: $e");
    }
  }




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
        title: Text("Manage Rental" ,style: TextStyle(
          fontSize: 24,
          fontFamily: 'Helvetica', // Uses custom font
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),),
        backgroundColor: const Color(0xFF9ABD6A),
      ),
      body: SingleChildScrollView( // Make the entire body scrollable
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Product Name input
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: "Product Name",
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 10),

              // Product Description input
              TextField(
                controller: descriptionController,
                decoration: InputDecoration(
                  labelText: "Product Description",
                  border: OutlineInputBorder(),
                ),
                maxLines: 3, // Allow for multiple lines for description
              ),
              SizedBox(height: 10),

              // Product Price input
              TextField(
                controller: priceController,
                decoration: InputDecoration(
                  labelText: "Product Price",
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number, // Allow numeric input
              ),
              SizedBox(height: 10),

              // Product Category input
              TextField(
                controller: categoryController,
                decoration: InputDecoration(
                  labelText: "Product Category",
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 10),

              TextField(
                controller: phoneController,
                decoration: InputDecoration(
                  labelText: "phone",
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 10),
              TextField(
                controller: placeController,
                decoration: InputDecoration(
                  labelText: "place",
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 10),


              // Product Quantity input
              TextField(
                controller: quantityController,
                decoration: InputDecoration(
                  labelText: "Product Quantity",
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number, // Allow numeric input
              ),
              SizedBox(height: 20),

              // Image Picker Button
              ElevatedButton(
                onPressed: () {
                  _showPicker(context);
                },
                child: Text(_image == null ? "Pick Image" : "Change Image"),
                style: ElevatedButton.styleFrom(primary: Colors.blue),
              ),
              SizedBox(height: 20),

              // Add Product button
              ElevatedButton(
                onPressed: () async {
                  final sh = await SharedPreferences.getInstance();
                  String name = nameController.text.toString();
                  String category = categoryController.text.toString();
                  String price = priceController.text.toString();
                  String description = descriptionController.text.toString();
                  String quantity = quantityController.text.toString();
                  String place = placeController.text.toString();
                  String phone = phoneController.text.toString();

                  String url = sh.getString("url").toString();
                  // String Uid=sh.getString('key')

                  var uri = Uri.parse(url + 'farmer_update_rental');
                  var request = http.MultipartRequest('POST', uri);

                  if (_image != null) {
                    request.files.add(await http.MultipartFile.fromPath('image', _image!.path));
                  }
                  request.fields['name'] = name;
                  request.fields['category'] = category;
                  request.fields['price'] = price;
                  request.fields['description'] = description;
                  request.fields['quantity'] = quantity;
                  request.fields['place'] = place;
                  request.fields['phone'] = phone;
                  request.fields['mrid'] =sh.getString("mrid").toString();

                  var response = await request.send();

                  if (response.statusCode == 200) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Successfully Registered'), duration: Duration(seconds: 4)),
                    );
                    Navigator.push(context, MaterialPageRoute(builder: (context) => HomePage()));
                  } else {
                    print('Failed to upload image');
                  }
                },
                child: Text("Add Product"),
                style: ElevatedButton.styleFrom(primary: Colors.blue),
              ),
              SizedBox(height: 20),

              // Display list of added Rental
              Text(
                "Added Rental:",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              // Display Rental list
              Container(
                height: 200, // Set a height for the list view
                child: ListView.builder(
                  itemCount: Rental.length,
                  itemBuilder: (context, index) {
                    return Card(
                      elevation: 5,
                      margin: EdgeInsets.symmetric(vertical: 5),
                      child: Padding(
                        padding: EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text("Name: ${Rental[index]['name']}", style: TextStyle(fontSize: 16)),
                            SizedBox(height: 5),
                            Text("Description: ${Rental[index]['description']}", style: TextStyle(fontSize: 14)),
                            SizedBox(height: 5),
                            Text("Price: \$${Rental[index]['price']}", style: TextStyle(fontSize: 14)),
                            SizedBox(height: 5),
                            Text("Category: ${Rental[index]['category']}", style: TextStyle(fontSize: 14)),
                            SizedBox(height: 5),
                            Text("Quantity: ${Rental[index]['quantity']}", style: TextStyle(fontSize: 14)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

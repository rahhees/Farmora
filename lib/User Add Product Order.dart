import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:untitled_farmer/Farmer%20Machinery%20Order%20Payment.dart';

import 'User Product Order Payment.dart';

class AddProductOrderPage extends StatefulWidget {
  @override
  _AddProductOrderPageState createState() => _AddProductOrderPageState();
}

class _AddProductOrderPageState extends State<AddProductOrderPage> {
  final shipping_addressController = TextEditingController();
  final amountController = TextEditingController();
  final typeController = TextEditingController();
  String amount = "0.0"; // Initialize amount with default value

  @override
  void initState() {
    super.initState();
    _initializeData();
    // shipping_addres();// Call the async method
  }

  // Create a separate async function to handle your async task
  Future<void> _initializeData() async {
    final sh = await SharedPreferences.getInstance();
    setState(() {
      amount = sh.getString("amount").toString();
    });
    Fluttertoast.showToast(msg: amount);
  }

  List<String> id_ = <String>[];
  List<String> shipping_address_ = <String>[];
  List<String> amount_ = <String>[];

  // Method to send shipping address
  void shipping_addres() async {
    try {
      final sh = await SharedPreferences.getInstance();

      String url = sh.getString("url").toString();
      print(url);

      var data = await http.post(Uri.parse(url + "Add_product_order"),
          headers: {
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            // "shipping_address": shipping_addressController.text,
            "uid": sh.getString("uid").toString(),
            "prid":sh.getString("prid").toString(),
            "quantity":sh.getString("quantity").toString(),
          }));

      var jasondata = jsonDecode(data.body);

      String status = jasondata['status'].toString();


      if (status == "success") {
        String oid = jasondata['oid'].toString();

        final sh = await SharedPreferences.getInstance();
        sh.setString("oid",oid);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Success"), duration: Duration(seconds: 4)),
        );
        Navigator.push(context, MaterialPageRoute(builder: (context) => UserProductOrderPayment()));
      } else {
        showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: Text(''),
              content: Text('There is some issue with Ordering.'),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text('OK'),
                ),
              ],
            );
          },
        );
      }
    } catch (e) {
      print(e);
    }

    // Clear the input fields
    shipping_addressController.clear();
    typeController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Add Product Order',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF9ABD6A), // Dark blue app bar
        centerTitle: true,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue[50]!, Colors.white], // Light blue to white gradient
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  // Shipping Address input field
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Shipping Address',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue[800],
                            ),
                          ),
                          SizedBox(height: 10),
                          TextFormField(
                            controller: shipping_addressController,
                            decoration: InputDecoration(
                              hintText: 'Enter your shipping address',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              filled: true,
                              fillColor: Colors.grey[100],
                            ),
                            maxLines: 3,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your address';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 20), // Adds space between the fields

                  // Display Amount Text
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Total Amount',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue[800],
                            ),
                          ),
                          SizedBox(height: 10),
                          Text(
                            '\₹${amount}', // Display the amount with 2 decimal places
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue[800],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 20), // Adds space between the fields

                  // Submit Button to go to Payment Page
                  Center(
                    child: ElevatedButton(
                      onPressed: () async {
                        String Farmer_shipping_address = shipping_addressController.text.toString();
                        final sh = await SharedPreferences.getInstance();
                        sh.setString("address", Farmer_shipping_address);
                        sh.setString("amount", amount);
                        shipping_addres();
                        // Navigator.push(
                        //   context,
                        //   MaterialPageRoute(
                        //       builder: (context) => FarmerProductOrderPayment()),
                        // );
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        child: Text(
                          'Proceed to Payment',
                          style: TextStyle(fontSize: 18, color: Colors.white),
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        primary: Colors.blue[800], // Dark blue button
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: EdgeInsets.symmetric(vertical: 15),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
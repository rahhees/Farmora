import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'Farmer Machinery Payment.dart';
import 'User Cart Payment.dart';
import 'User Product Order Payment.dart';

class usershipping_addressPage extends StatefulWidget {
  @override
  _usershipping_addressPageState createState() => _usershipping_addressPageState();
}

class _usershipping_addressPageState extends State<usershipping_addressPage> {
  final shipping_addressController = TextEditingController();
  final typeController = TextEditingController();

  // Method to send shipping address
  void shipping_addres(String description) async {
    try {
      final sh = await SharedPreferences.getInstance();
      String url = sh.getString("url").toString();
      print(url);

      var data = await http.post(Uri.parse(url + ""),
          headers: {
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            "shipping_address": description,
            "uid": sh.getString("uid").toString(),
          }));

      var jasondata = jsonDecode(data.body);
      String status = jasondata['status'].toString();

      if (status == "success") {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Success"), duration: Duration(seconds: 4)),
        );
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => usershipping_addressPage()),
        );
      } else {
        // Show an error message
        showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: Text(''),
              content: Text('Error'),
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
          'Shipping Address Form',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF9ABD6A),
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
                  // Shipping Address input field (Card with rounded corners)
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

                  SizedBox(height: 20), // Space between fields

                  // Submit Button (Go to Payment page)
                  Center(
                    child: ElevatedButton(
                      onPressed: () async {
                        String user_shipping_address =
                        shipping_addressController.text.toString();
                        final sh = await SharedPreferences.getInstance();
                        sh.setString("address", user_shipping_address);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => UserPaymentScreenPage()),
                        );
                      },
                      child: Padding(
                        padding:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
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

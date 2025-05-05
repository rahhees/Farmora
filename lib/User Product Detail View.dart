import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:untitled_farmer/User%20Add%20Product%20Order.dart';
import 'package:untitled_farmer/User%20View%20Farmer.dart';

import 'Farmer Add Machinery Order.dart';





class UserViewProduct extends StatefulWidget {
  const UserViewProduct({super.key});

  @override
  State<UserViewProduct> createState() => _UserViewProductState();
}

class _UserViewProductState extends State<UserViewProduct> {
  List<Map<String, dynamic>> products = [];
  String baseUrl = '';
  int userId = 1;

  // For example, set a default userId, replace this with the logged-in userId

  @override
  void initState() {
    super.initState();
    fetchProducts();
  }

  Future<void> fetchProducts() async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String urls = sh.getString('url').toString();
      String url = urls+'user_view_product_detail'; // Make sure this matches the server endpoint
      print(url);
      baseUrl = sh.getString('imurl') ?? '';
      String prid = sh.getString('prid') ?? '';
      print(prid);

      var response = await http.post(Uri.parse(url), body: {
        'prid': prid,
      });

      var jsondata = json.decode(response.body);
      print("===========================");
      print(response.body);
      if (jsondata['status'] == 'ok' && jsondata['data'] is List) {
        setState(() {
          products = List<Map<String, dynamic>>.from(jsondata['data']);
        });
      } else {
        print('Failed to fetch products');
      }
    } catch (e) {
      print('Error: $e');
    }
  }


  Future<void> addToCart(String productId, int quantity) async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String urls = sh.getString('url').toString();
      String uid = sh.getString('uid').toString();
      String url = urls+"user_add_product_cart"; // Make sure this matches the server endpoint

      var response = await http.post(Uri.parse(url), body: {
        'uid': uid, // Send the userId
        'prid': productId.toString(),
        'quantity': quantity.toString(),
      });

      var jsondata = json.decode(response.body);

      if (jsondata['status'] == 'ok') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(jsondata['message'])),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Successfully to add to cart')),
        );
      }
    } catch (e) {
      print('Error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('An error occurred')),
      );
    }
  }


  // Method to show a dialog for selecting quantity and add to cart or send request
  void showQuantityDialog(String productId, String action, int availableQuantity) {
    showDialog(
      context: context,
      builder: (context) {
        int selectedQuantity = 1; // Default quantity
        String errorMessage = '';

        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Select Quantity'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      const Text('Quantity:'),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 50,
                        child: TextField(
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(hintText: '1'),
                          onChanged: (value) {
                            try {
                              int parsedValue = int.parse(value);
                              if (parsedValue > 0) {
                                setState(() {
                                  selectedQuantity = parsedValue;
                                  if (parsedValue > availableQuantity) {
                                    errorMessage = 'Max available: $availableQuantity';
                                  } else {
                                    errorMessage = ''; // Clear error if valid
                                  }
                                });
                              } else {
                                setState(() {
                                  errorMessage = 'Enter a valid number';
                                });
                              }
                            } catch (e) {
                              setState(() {
                                errorMessage = 'Enter a valid number';
                              });
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  if (errorMessage.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        errorMessage,
                        style: const TextStyle(color: Colors.red, fontSize: 12),
                      ),
                    ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: errorMessage.isNotEmpty
                      ? null // Disable button if there's an error
                      : () {
                    if (action == 'addToCart') {
                      addToCart(productId, selectedQuantity);
                    }
                    Navigator.of(context).pop();
                  },
                  child: Text(action == 'addToCart' ? 'Add to Cart' : 'Confirm'),
                ),
              ],
            );
          },
        );
      },
    );
  }



  void showQuantityDialogg(String productId,int amount) {  //FOR OREDER BUTTON
    String action = "ORDER";
    int selectedQuantity = 1; // Default quantity
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Select Quantity'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Slider or input to select quantity
              Row(
                children: [
                  const Text('Quantity:'),
                  SizedBox(
                    width: 50,
                    child: TextField(
                      keyboardType: TextInputType.number,
                      onChanged: (value) {
                        if (value.isNotEmpty) {
                          selectedQuantity = int.parse(value);
                        }
                      },
                      decoration: const InputDecoration(hintText: '1'),
                    ),
                  ),
                ],
              ),
            ],
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                if (action == 'ORDER') {
                  SharedPreferences sh = await SharedPreferences.getInstance();
                  sh.setString('prid',productId.toString());
                  var total_amount=amount*selectedQuantity;
                  sh.setString('amount',total_amount.toString());
                  sh.setString('quantity',selectedQuantity.toString());

                  Navigator.push(context,
                      MaterialPageRoute(builder: (context) => AddProductOrderPage()));
                }

              },
              child: Text(action == 'ORDER' ? 'ORDER' : 'ORDER'),
            ),
          ],
        );
      },
    );
  }




  // Method to show a dialog for selecting quantity and add to cart or send request

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF7E3), // Light theme background
      appBar: AppBar(
        title: const Text(
          'Machineries',
          style: TextStyle(
            fontSize: 24,
            fontFamily: 'Helvetica', // Uses custom font
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF9ABD6A),
        elevation: 1,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: products.isEmpty
          ? const Center(
        child: Text(
          "No Products Found for this shop",
          style: TextStyle(color: Colors.black),
        ),
      )
          : PageView.builder(
        itemCount: products.length,
        itemBuilder: (context, index) {
          var product = products[index];
          return Column(
            children: [
              const SizedBox(height: 10), // Space below AppBar

              // Image Section
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8, spreadRadius: 1)],
                  ),
                  child: Image.network(
                    '$baseUrl${product['image']}',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: Colors.grey[300],
                      child: const Icon(Icons.broken_image, size: 80, color: Colors.grey),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20), // Space

              // Product Details
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  decoration: BoxDecoration(
                    color: Colors.grey[100], // Light contrast
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(24.0)),
                    boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5, spreadRadius: 1)],
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product['category'],
                          style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Price: \₹${product['price']}',
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.teal),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Description:',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          product['description'],
                          style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Available Quantity: ${product['quantity']}',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey[700]),
                        ),
                        const SizedBox(height: 20),
                        // View Seller Button
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed: () async {
                                SharedPreferences sh = await SharedPreferences.getInstance();
                                sh.setString('prid', product['_id']);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => UserViewFarmerPage()),
                                );
                            },
                            icon: const Icon(Icons.store, color: Colors.teal),
                            label: const Text(
                              'View Seller',
                              style: TextStyle(fontSize: 16, color: Colors.teal),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),

              // Fixed Bottom Buttons
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8, spreadRadius: 2)],
                ),
                child: Row(
                  children: [
                    // Add to Cart Button
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          showQuantityDialog(product['_id'], 'addToCart', product['quantity']);
                        },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14.0),
                          backgroundColor: Colors.teal[600],
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                        ),
                        child: const Text(
                          'Add to Cart',
                          style: TextStyle(fontSize: 16, color: Colors.white),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Order Button
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          showQuantityDialogg(product['_id'], product['price']);
                        },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14.0),
                          backgroundColor: Colors.orange[700],
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                        ),
                        child: const Text(
                          'Order Now',
                          style: TextStyle(fontSize: 16, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }


}

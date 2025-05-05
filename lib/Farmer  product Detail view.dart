import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'Farmer Update Product.dart';
import 'Farmer View Product.dart';




class ViewProduct extends StatefulWidget {
  const ViewProduct({super.key});

  @override
  State<ViewProduct> createState() => _ViewProductState();
}

class _ViewProductState extends State<ViewProduct> {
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
      String url = urls+'app_view_product_detail'; // Make sure this matches the server endpoint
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


  Future<bool> _showDeleteConfirmation(BuildContext context) async {
    return await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.delete, color: Colors.red),
              SizedBox(width: 8),
              Text('Delete Product'),
            ],
          ),
          content: Text('Are you sure you want to delete this product?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    ) ?? false;
  }



  // Method to show a dialog for selecting quantity and add to cart or send request

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF7E3), // Light background
      appBar: AppBar(
        title: const Text(
          'My Products',
          style: TextStyle(
            fontSize: 24,
            fontFamily: 'Helvetica', // Uses custom font
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF9ABD6A), // Updated color
        elevation: 1,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: products.isEmpty
          ? const Center(
        child: Text(
          "No Products Found",
          style: TextStyle(color: Colors.black),
        ),
      )
          : PageView.builder(
        itemCount: products.length,
        itemBuilder: (context, index) {
          var product = products[index];
          return Column(
            children: [
              const SizedBox(height: 10),
              // Image Section
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black12,
                          blurRadius: 8,
                          spreadRadius: 1)
                    ],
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

              const SizedBox(height: 20),

              // Product Details
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(24.0)),
                    boxShadow: [
                      BoxShadow(color: Colors.black12, blurRadius: 5, spreadRadius: 1)
                    ],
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
                          'Price: ₹${product['price']}',
                          style: const TextStyle(
                              fontSize: 22, fontWeight: FontWeight.bold, color: Colors.teal),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Description:',
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          product['description'],
                          style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Available Quantity: ${product['quantity']}',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey[700]),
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
                    // Edit Button
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => UpdateProductsPage()),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14.0),
                          backgroundColor: Colors.blue,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                        ),
                        child: const Text(
                          'Edit',
                          style: TextStyle(fontSize: 16, color: Colors.white),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Delete Button
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          bool confirm = await _showDeleteConfirmation(context);
                          if (confirm) {
                            final sh = await SharedPreferences.getInstance();
                            String url = sh.getString("url").toString();
                            try {
                              var data = await http.post(
                                Uri.parse(url + "Farmer_delete_product"),
                                headers: {'Content-Type': 'application/json'},
                                body: jsonEncode({'prid': sh.getString('prid')}),
                              );
                              var jsonData = jsonDecode(data.body);
                              String status = jsonData['status'].toString();

                              if (status == "ok") {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text("Product deleted successfully"),
                                    duration: Duration(seconds: 2),
                                  ),
                                );
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(builder: (context) => ProductPage()),
                                );
                              }
                            } catch (e) {
                              print(e);
                            }
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14.0),
                          backgroundColor: Colors.red,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                        ),
                        child: const Text(
                          'Delete',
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

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:untitled_farmer/User%20Profile.dart';

import 'Farmer  product Detail view.dart';
import 'User Product Cart.dart';
import 'User Product Detail View.dart';
import 'User View Product Order.dart';


class UserHomePage extends StatefulWidget {
  @override
  _UserHomePageState createState() => _UserHomePageState();
}

class _UserHomePageState extends State<UserHomePage> {
  List<Map<String, String>> products = [];
  int _selectedIndex = 0; // Track selected tab index

  @override
  void initState() {
    super.initState();


    fetchProducts();
  }

  Future<void> fetchProducts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String ip = prefs.getString("url") ?? "";
      String url = ip + "user_view_product";

      print("Fetching products from: $url");

      var response = await http.post(Uri.parse(url));
      print("Response Code: ${response.statusCode}");
      print("Response Body: ${response.body}");

      var jsonData = json.decode(response.body);

      if (jsonData['status'] == "success") {
        setState(() {
          products = List<Map<String, String>>.from(jsonData["data"].map((item) => {
            "id": item['_id'].toString(),
            "name": item['name'].toString(),
            "price": item['price'].toString(),
            "image": prefs.getString("imurl").toString() + item['image'].toString(),
          }));
        });
      } else {
        print("Server Response Error: ${jsonData['status']}");
      }
    } catch (e) {
      print("Error fetching products: $e");
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });

    // Handle navigation based on index
    switch (index) {
      case 0:
      // Already on home, do nothing
        break;
      case 1:
      // Navigate to Orders page (replace with your actual page)
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProductOrderPage(),
          ),
        );
        break;
      case 2:
      // Navigate to Profile page (replace with your actual page)
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => UserprofilePage(),
        ),
      );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF7E3),
      appBar: AppBar(
        title: const Text('FARMORA',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            )),
        backgroundColor: const Color(0xFF9ABD6A),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (context)=>  UserCartPage()));
              // Navigate to Cart Page
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: products.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10.0,
            mainAxisSpacing: 10.0,
            childAspectRatio: 0.75,
          ),
          itemCount: products.length,
          itemBuilder: (context, index) {
            return Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(12.0)),
                    child: Image.network(
                      products[index]["image"]!,
                      height: 120.0,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(Icons.broken_image, size: 100, color: Colors.grey);
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          products[index]["name"]!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          "₹${products[index]["price"]}",
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.green),
                        ),
                        const SizedBox(height: 10),
                        ElevatedButton(
                          onPressed: () async {
                            SharedPreferences sh = await SharedPreferences.getInstance();
                             sh.setString('prid',products[index]["id"].toString());
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => UserViewProduct(),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                          child: const Text("View More"),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_bag),
            label: 'Orders',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

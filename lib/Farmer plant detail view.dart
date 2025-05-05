import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';




class ViewPlant extends StatefulWidget {
  const ViewPlant({super.key});

  @override
  State<ViewPlant> createState() => _ViewPlantState();
}

class _ViewPlantState extends State<ViewPlant> {
  List<Map<String, dynamic>> products = [];
  String baseUrl = '';
  int userId = 1; // For example, set a default userId, replace this with the logged-in userId

  @override
  void initState() {
    super.initState();
    fetchProducts();
  }

  Future<void> fetchProducts() async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String urls = sh.getString('url').toString();
      String url = urls+'app_view_plant_detail'; // Make sure this matches the server endpoint
      print(url);
      baseUrl = sh.getString('imurl') ?? '';
      String plid = sh.getString('plid') ?? '';
      print(plid);

      var response = await http.post(Uri.parse(url), body: {
        'plid': plid,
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
      String fid = sh.getString('fid').toString();
      String url = urls+"Add_plant_cart"; // Make sure this matches the server endpoint

      var response = await http.post(Uri.parse(url), body: {
        'fid': fid, // Send the userId
        'plid': productId.toString(),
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


  void showQuantityDialogg(String productId, int amount, int availableQuantity) {
    int selectedQuantity = 1; // Default quantity
    showDialog(
      context: context,
      builder: (context) {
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
                      onChanged: (value) {
                        if (value.isNotEmpty) {
                          int enteredValue = int.tryParse(value) ?? 1;
                          selectedQuantity = enteredValue > 0 ? enteredValue : 1;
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
                if (selectedQuantity <= 0) {
                  Fluttertoast.showToast(
                    msg: "Please enter a valid quantity!",
                    toastLength: Toast.LENGTH_SHORT,
                    gravity: ToastGravity.BOTTOM,
                    backgroundColor: Colors.red,
                    textColor: Colors.white,
                  );
                  return;
                }

                // **Check if the selected quantity is greater than available stock**
                if (selectedQuantity > availableQuantity) {
                  Fluttertoast.showToast(
                    msg: "Selected quantity exceeds available stock!",
                    toastLength: Toast.LENGTH_SHORT,
                    gravity: ToastGravity.BOTTOM,
                    backgroundColor: Colors.red,
                    textColor: Colors.white,
                  );
                  return;
                }

                // Proceed with order confirmation
                bool confirmOrder = await showDialog(
                  context: context,
                  builder: (context) {
                    return AlertDialog(
                      title: const Text('Confirm Order'),
                      content: Text(
                        'Are you sure you want to order $selectedQuantity item(s)?',
                        textAlign: TextAlign.center,
                      ),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.of(context).pop(false);
                          },
                          child: const Text('Cancel'),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.of(context).pop(true);
                          },
                          child: const Text('Yes, Order'),
                        ),
                      ],
                    );
                  },
                );

                if (confirmOrder) {
                  SharedPreferences sh = await SharedPreferences.getInstance();
                  sh.setString('plid', productId.toString());
                  var totalAmount = amount * selectedQuantity;
                  sh.setString('amount', totalAmount.toString());
                  String fid = sh.getString('fid').toString();

                  Fluttertoast.showToast(
                    msg: "Proceeding to order...",
                    toastLength: Toast.LENGTH_SHORT,
                    gravity: ToastGravity.BOTTOM,
                    backgroundColor: Colors.green,
                    textColor: Colors.white,
                    fontSize: 16.0,
                  );

                  String url = sh.getString("url").toString();
                  var data = await http.post(Uri.parse(url + "Add_plant_order"),
                      headers: {'Content-Type': 'application/json'},
                      body: jsonEncode({
                        "quantity": selectedQuantity,
                        'fid': fid,
                        'plid': productId.toString(),
                      })
                  );

                  var jsonData = jsonDecode(data.body);
                  String status = jsonData['status'].toString();

                  if (status == "success") {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Order placed successfully!"),
                        duration: Duration(seconds: 4),
                      ),
                    );
                  } else {
                    showDialog(
                      context: context,
                      builder: (context) {
                        return AlertDialog(
                          title: Text('Order Failed'),
                          content: Text('There was an issue placing your order.'),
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
                  Navigator.of(context).pop();
                }
              },
              child: const Text('ORDER'),
            ),
          ],
        );
      },
    );
  }




  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF7E3), // Light background
      appBar: AppBar(
        title: const Text(
            'Products',style: TextStyle(
        fontSize: 24,
        fontFamily: 'Helvetica', // Uses custom font
        fontWeight: FontWeight.bold,
          color: Colors.white,
        ),),
        backgroundColor: const Color(0xFF9ABD6A), // Updated color
        elevation: 0,
      ),
      body: products.isEmpty
          ? const Center(child: Text("No Products Found for this shop"))
          : PageView.builder(
        itemCount: products.length,
        itemBuilder: (context, index) {
          var product = products[index];
          return Column(
            children: [
              const SizedBox(height: 10), // 🔹 Added spacing below AppBar

              // 🔹 Full-Width Image
              Expanded(
                flex: 5,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    width: double.infinity,
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(color: Colors.black26,
                            blurRadius: 10,
                            spreadRadius: 1),
                      ],
                    ),
                    child: Image.network(
                      '$baseUrl${product['image']}',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          Container(
                            color: Colors.grey[300],
                            child: const Icon(Icons.broken_image, size: 80,
                                color: Colors.grey),
                          ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20), // 🔹 Added spacing

              // 🔹 Product Details
              Expanded(
                flex: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(24.0)),
                  ),
                  child: SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 350), // Set a minimum height
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product['name'],
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Category: ${product['category']}',
                            style: TextStyle(fontSize: 16, color: Colors.grey[800]),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Price: \₹${product['price']}',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Description:',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            product['description'],
                            style: TextStyle(fontSize: 16, color: Colors.grey[800]),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Available Quantity: ${product['quantity']}',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[800],
                            ),
                          ),
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),
                ),
              ),


              // 🔹 Fixed Bottom Buttons
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black12, blurRadius: 10, spreadRadius: 2),
                  ],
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
                          backgroundColor: Colors.blueAccent,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.0)),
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
                          showQuantityDialogg(product['_id'], product['price'], product['quantity']);
                        },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14.0),
                          backgroundColor: Colors.orangeAccent,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.0)),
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
  }}
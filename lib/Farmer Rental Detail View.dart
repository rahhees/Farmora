import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:untitled_farmer/Rental%20View%20Farmer%20Details.dart';





class Viewrentaldetail extends StatefulWidget {
  const Viewrentaldetail({super.key});

  @override
  State<Viewrentaldetail> createState() => _ViewrentaldetailState();
}

class _ViewrentaldetailState extends State<Viewrentaldetail> {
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
      String url = urls+'farmer_my_rental_detail_view'; // Make sure this matches the server endpoint
      print(url);
      baseUrl = sh.getString('imurl') ?? '';
      String mrid = sh.getString('mrid') ?? ''; //myrental
      print(mrid);

      var response = await http.post(Uri.parse(url), body: {
        'mrid': mrid,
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
  Future<void> RentalOrder(String rentalId, int quantity, DateTime fromDate,DateTime toDate) async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String urls = sh.getString('url').toString();
      String fid = sh.getString('fid').toString();
      String url = urls+"farmer_add_rental_Order"; // Make sure this matches the server endpoint

      var response = await http.post(Uri.parse(url), body: {
        'fid': fid, // Send the userId
        'rentalid': rentalId.toString(),
        'quantity': quantity.toString(),
        'fromdate':fromDate.toString(),
        'todate':toDate.toString(),
      });

      var jsondata = json.decode(response.body);

      if (jsondata['status'] == 'ok') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(jsondata['message'])),
        );

      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('not added')),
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
  void showQuantityDialog(String productId, String priceStr) {
    int selectedQuantity = 1; // Default quantity
    DateTime? fromDate;
    DateTime? toDate;
    int daysSelected = 0; // Number of days selected
    double price = double.tryParse(priceStr) ?? 0.0;
    double totalAmount = 0.0; // To hold the calculated amount

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            void updateTotalAmount() {
              if (fromDate != null && toDate != null && selectedQuantity > 0) {
                daysSelected = toDate!.difference(fromDate!).inDays + 1;
                totalAmount = daysSelected * selectedQuantity * price;
              } else {
                totalAmount = 0;
              }
              setState(() {});
            }

            return AlertDialog(
              title: const Text('Select Quantity & Dates'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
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
                              updateTotalAmount();
                            }
                          },
                          decoration: const InputDecoration(hintText: '1'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  /// **From Date Picker**
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(fromDate == null
                          ? 'From Date'
                          : 'From: ${fromDate!.toLocal()}'.split(' ')[0]),
                      TextButton(
                        onPressed: () async {
                          final DateTime? picked = await showDatePicker(
                            context: context,
                            initialDate: fromDate ?? DateTime.now(),
                            firstDate: DateTime.now(),
                            lastDate: DateTime(2100),
                          );
                          if (picked != null) {
                            fromDate = picked;
                            if (toDate != null && toDate!.isBefore(fromDate!)) {
                              toDate = fromDate;
                            }
                            updateTotalAmount();
                          }
                        },
                        child: const Text('Select'),
                      ),
                    ],
                  ),

                  /// **To Date Picker**
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(toDate == null
                          ? 'To Date'
                          : 'To: ${toDate!.toLocal()}'.split(' ')[0]),
                      TextButton(
                        onPressed: () async {
                          final DateTime? picked = await showDatePicker(
                            context: context,
                            initialDate: toDate ?? (fromDate ?? DateTime.now()),
                            firstDate: fromDate ?? DateTime.now(),
                            lastDate: DateTime(2100),
                          );
                          if (picked != null) {
                            toDate = picked;
                            updateTotalAmount();
                          }
                        },
                        child: const Text('Select'),
                      ),
                    ],
                  ),

                  /// **Total Amount Display**
                  const SizedBox(height: 10),
                  Text(
                    daysSelected > 0
                        ? 'Total Days: $daysSelected'
                        : 'Please select valid dates',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: daysSelected > 0 ? Colors.green : Colors.red,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    totalAmount > 0
                        ? 'Total Amount: ₹${totalAmount.toStringAsFixed(2)}'
                        : 'Total Amount: ₹0.00',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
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
                  onPressed: () {
                    if (fromDate == null || toDate == null || daysSelected <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please select valid dates')),
                      );
                      return;
                    }
                    RentalOrder(productId, selectedQuantity, fromDate!, toDate!);
                    Navigator.of(context).pop();
                  },
                  child: const Text('Proceed to Order'),
                ),
              ],
            );
          },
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
          'RENTALS',
          style: TextStyle(
            fontSize: 24,
            fontFamily: 'Helvetica',
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF9ABD6A),
        centerTitle: true,
        elevation: 1,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: products.isEmpty
          ? const Center(child: Text("No Products Found for this shop", style: TextStyle(color: Colors.black)))
          : PageView.builder(
        itemCount: products.length,
        itemBuilder: (context, index) {
          var product = products[index];
          return Column(
            children: [
              const SizedBox(height: 10),
// Image Section with Limited Height
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  width: double.infinity,
                  height: MediaQuery.of(context).size.height * 0.3, // Adjust height
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 8,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: Image.network(
                    '$baseUrl${product['image']}',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: Colors.grey[300],
                      child: const Icon(
                        Icons.broken_image,
                        size: 50,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 10),
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(24.0)),
                    boxShadow: [
                      BoxShadow(color: Colors.black12, blurRadius: 5, spreadRadius: 1),
                    ],
                  ),
                  child: SingleChildScrollView(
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
                        Text('Category: ${product['category']}', style: TextStyle(fontSize: 16, color: Colors.grey[600])),
                        const SizedBox(height: 8),
                        Text('Place: ${product['place']}', style: TextStyle(fontSize: 16, color: Colors.grey[600])),
                        const SizedBox(height: 8),
                        Text('Rent/Day: ₹${product['price']}',
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.teal)),
                        const SizedBox(height: 12),
                        Text('Description:',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black)),
                        const SizedBox(height: 6),
                        Text(product['description'], style: TextStyle(fontSize: 16, color: Colors.grey[700])),
                        const SizedBox(height: 12),
                        Text(
                          'Available Quantity: ${product['quantity']}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[700] ?? Colors.black, // Use black if grey[700] is null
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text('Phone: ${product['phone']}',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black)),
                      ],
                    ),
                  ),
                ),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8, spreadRadius: 2)],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          SharedPreferences sh = await SharedPreferences.getInstance();
                          sh.setString('mrid', product['_id']);
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => RentalFarmerPage()),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14.0),
                          backgroundColor: Colors.blue,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                        ),
                        child: const Text('View Farmer Details', style: TextStyle(fontSize: 16)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          showQuantityDialog(product['_id'], product['price'].toString());
                        },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14.0),
                          backgroundColor: Colors.orange,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                        ),
                        child: const Text('Order Now', style: TextStyle(fontSize: 16)),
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
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:untitled_farmer/Farmer%20View%20Product%20Order%20Details%20Page.dart';

import 'User View Product Order Details.dart';

class FarmerViewProductOrderPage extends StatefulWidget {
  const FarmerViewProductOrderPage({super.key});

  @override
  State<FarmerViewProductOrderPage> createState() => _FarmerViewProductOrderPageState();
}

class _FarmerViewProductOrderPageState extends State<FarmerViewProductOrderPage> {
  List<String> id_ = [];
  List<String> amount_ = [];
  List<String> status_ = [];
  List<String> date_ = [];
  List<String> payment_status_ = [];
  List<String> shipping_address_ = [];

  @override
  void initState() {
    super.initState();
    view_data();
  }

  void view_data() async {
    List<String> id = [];
    List<String> amount = [];
    List<String> status = [];
    List<String> date = [];
    List<String> payment_status = [];
    List<String> shipping_address = [];

    try {
      final pref = await SharedPreferences.getInstance();
      String ip = pref.getString("url") ?? "";
      String url = ip+"farmer_view_product_order";
      print(url);

      var data = await http.post(Uri.parse(url), body: {"fid": pref.getString("fid")});
      var jsondata = json.decode(data.body);

      if (jsondata['status'] == "success") {
        var arr = jsondata["data"];
        for (int i = 0; i < arr.length; i++) {
          id.add(arr[i]['PRODUCT_ORDER_id']['_id'].toString());
          amount.add(arr[i]['PRODUCT_ORDER_id']['amount'].toString());
          status.add(arr[i]['PRODUCT_ORDER_id']['status'].toString());
          date.add(arr[i]['PRODUCT_ORDER_id']['date'].toString());
          payment_status.add(arr[i]['PRODUCT_ORDER_id']['payment_status'].toString());
          shipping_address.add(arr[i]['PRODUCT_ORDER_id']['shipping_address'].toString());
        }
        setState(() {
          id_ = id;
          amount_ = amount;
          status_ = status;
          date_ = date;
          payment_status_ = payment_status;
          shipping_address_ = shipping_address;
        });
      } else {
        print("Error: ${jsondata['message']}");
      }
    } catch (e) {
      print("Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF7E3), // Light background

      appBar: AppBar(
        title: const Text("Order List" ,style: TextStyle(
          fontSize: 24,
          fontFamily: 'Helvetica', // Uses custom font
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),),
        backgroundColor: const Color(0xFF9ABD6A),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: ListView.builder(
          itemCount: id_.length,
          itemBuilder: (BuildContext context, int index) {
            bool isUncompleted = status_[index] == "Uncompleted";

            return Card(
              margin: const EdgeInsets.symmetric(vertical: 8.0),
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.0),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        // Icon that changes based on order status
                        Container(
                          padding: const EdgeInsets.all(8.0),
                          decoration: BoxDecoration(
                            color: isUncompleted ? Colors.red : Colors.blue,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isUncompleted ? Icons.cancel : Icons.shopping_cart,
                            color: Colors.white,
                            size: 30.0,
                          ),
                        ),
                        const SizedBox(width: 12.0),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Order ID: ${id_[index]}",
                                style: const TextStyle(
                                  fontSize: 14.0,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4.0),
                              Text(
                                "Amount: \₹${amount_[index]}",
                                style: const TextStyle(
                                  fontSize: 14.0,
                                  color: Colors.green,
                                ),
                              ),
                              const SizedBox(height: 4.0),
                              Text(
                                "Date: ${date_[index]}",
                                style: const TextStyle(fontSize: 12.0),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12.0),
                    Text(
                      "Status: ${status_[index]}",
                      style: TextStyle(
                        fontSize: 14.0,
                        fontWeight: FontWeight.w500,
                        color: isUncompleted ? Colors.red : Colors.black,
                      ),
                    ),
                    const SizedBox(height: 4.0),
                    Text(
                      "Payment: ${payment_status_[index]}",
                      style: const TextStyle(fontSize: 14.0),
                    ),
                    const SizedBox(height: 4.0),
                    Text(
                      "Shipping Address: ${shipping_address_[index]}",
                      style: const TextStyle(fontSize: 14.0),
                    ),
                    const SizedBox(height: 12.0),
                    ElevatedButton(
                      onPressed: () async {
                        SharedPreferences sh = await SharedPreferences.getInstance();
                        sh.setString('poid', id_[index]);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => FarmerViewProductOrderDetailsPage(),
                          ),
                        );
                      },
                      child: const Text("View More"),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

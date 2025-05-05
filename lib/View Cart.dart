import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

import 'Famer order Address.dart';

class MachineryCartPage extends StatefulWidget {
  const MachineryCartPage({super.key});

  @override
  State<MachineryCartPage> createState() => _MachineryCartPageState();
}

class _MachineryCartPageState extends State<MachineryCartPage> {
  List<String> id_ = [];
  List<String> mname_ = [];
  List<String> quantity_ = [];
  List<String> date_ = [];
  List<String> total_amount_ = [];
  List<String> image_ = [];

  double totalAmount = 0.0;

  @override
  void initState() {
    super.initState();
    view_data();
  }

  void view_data() async {
    Fluttertoast.showToast(
      msg: "Loading cart data...",
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: Colors.black,
      textColor: Colors.white,
      fontSize: 16.0,
    );
    List<String> id = [];
    List<String> mname = [];
    List<String> quantity = [];
    List<String> date = [];
    List<String> total_amount = [];
    List<String> image = [];

    try {
      final pref = await SharedPreferences.getInstance();
      String ip = pref.getString("url") ?? "";
      String url = ip+"app_view_Machinery_cart";
      print(url);

      var data = await http.post(Uri.parse(url), body: {"fid": pref.getString("fid").toString()});
      var jsondata = json.decode(data.body);
      pref.setString("omid", jsondata['oid']); //ordermachinerid


      if (jsondata['status'] == "success") {
        var arr = jsondata["data"];
        for (int i = 0; i < arr.length; i++) {
          id.add(arr[i]['_id'].toString());
          mname.add(arr[i]['mname'].toString());
          quantity.add(arr[i]['quantity'].toString());
          total_amount.add(arr[i]['total_amount'].toString());
          date.add(arr[i]['date'].toString());
          image.add(pref.getString("imurl").toString() + arr[i]['image'].toString());
        }
        setState(() {
          id_ = id;
          mname_ = mname;
          quantity_ = quantity;
          date_ = date;
          total_amount_ = total_amount;
          image_ = image;

          // Calculate the total amount
          totalAmount = total_amount.fold(
              0.0, (sum, amount) => sum + double.parse(amount) ?? 0.0);
        });
      } else {
        print("Error: ${jsondata['message']}");
      }
    } catch (e) {
      print("Error: $e");
    }
  }

  Future<void> handleBuyNow() async {
    Fluttertoast.showToast(
      msg: "Proceeding to buy...",
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: Colors.green,
      textColor: Colors.white,
      fontSize: 16.0,
    );
    // Handle buy now logic here

    final pref = await SharedPreferences.getInstance();
    // String amt = pref.getString("url") ?? "";

    pref.setString("amt", totalAmount.toString());


    Navigator.push(context, MaterialPageRoute(builder: (context)=>  shipping_addressPage()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF7E3), // Light background
      appBar: AppBar(
        title: const Text("Machinery Cart",style: TextStyle(
          fontSize: 24,
          fontFamily: 'Helvetica', // Uses custom font
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),),
        centerTitle: true,
        backgroundColor: const Color(0xFF9ABD6A),
      ),
      body: Column(
        children: [
          // Display Total Amount and Buy Now Button
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Total Amount: \₹${totalAmount.toStringAsFixed(2)}",
                  style: const TextStyle(
                    fontSize: 18.0,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
                ElevatedButton(
                  onPressed: handleBuyNow,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  ),
                  child: const Text(
                    "Buy Now",
                    style: TextStyle(fontSize: 16.0),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: ListView.builder(
                itemCount: mname_.length,
                itemBuilder: (BuildContext context, int index) {
                  return Card(
                    elevation: 6,
                    margin: const EdgeInsets.symmetric(vertical: 8.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.0),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Placeholder for machinery image
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12.0),
                            child: Image.network(
                              image_[index],
                              height: 150.0, // Keep this static or adjust if needed
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return const Icon(
                                  Icons.broken_image,
                                  size: 120,
                                  color: Colors.grey,
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 12.0),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  mname_[index],
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 18.0,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4.0),
                                Text(
                                  "Quantity: ${quantity_[index]}",
                                  style: const TextStyle(
                                      fontSize: 14.0,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black54),
                                ),
                                Text(
                                  "Date: ${date_[index]}",
                                  style: const TextStyle(
                                      fontSize: 14.0,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black54),
                                ),
                                Text(
                                  "Amount: \₹${total_amount_[index]}",
                                  style: const TextStyle(
                                      fontSize: 14.0,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green),
                                ),
                              ],
                            ),
                          ),
                          Align(
                            alignment: Alignment.topRight,
                            child: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () async {
                                final sh =
                                await SharedPreferences.getInstance();
                                String url = sh.getString("url").toString();
                                print(url);
                                try {
                                  print("started");
                                  var data = await http.post(
                                      Uri.parse(url + "farmer_delete_machinery_cart"),
                                      headers: {
                                        'Content-Type': 'application/json',
                                      },
                                      body: jsonEncode({
                                        'omid': id_[index]
                                      }));
                                  var jasondata = jsonDecode(data.body);

                                  String status =
                                  jasondata['status'].toString();
                                  print("------------------" + status);

                                  if (status == "ok") {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text("DELETED SUCCESSFULLY"),
                                        duration: Duration(seconds: 4),
                                      ),
                                    );

                                    Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (context) =>
                                                MachineryCartPage()));

                                    // else
                                  } else {
                                    // Show an error message for invalid username or password
                                    showDialog(
                                      context: context,
                                      builder: (context) {
                                        return AlertDialog(
                                          title: const Text('NOT DELETED'),
                                          content: const Text(
                                              'Deletion Failed. Please try again.'),
                                          actions: [
                                            TextButton(
                                              onPressed: () {
                                                Navigator.of(context).pop();
                                              },
                                              child: const Text('OK'),
                                            ),
                                          ],
                                        );
                                      },
                                    );
                                  }
                                } catch (e) {
                                  print(e);
                                }
                              },
                              // Handle delete action
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

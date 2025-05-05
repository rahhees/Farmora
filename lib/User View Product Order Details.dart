import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class ProductOrderDetailsPage extends StatefulWidget {
  const ProductOrderDetailsPage({super.key});

  @override
  State<ProductOrderDetailsPage> createState() => _ProductOrderDetailsPageState();
}

class _ProductOrderDetailsPageState extends State<ProductOrderDetailsPage> {
  List<String> id_ = [];
  List<String> name_ = [];
  List<String> total_amount_ = [];
  List<String> date_ = [];
  List<String> image_ = [];

  @override
  void initState() {
    super.initState();
    view_data();
  }

  void view_data() async {
    List<String> id = [];
    List<String> total_amount = [];
    List<String> name = [];
    List<String> date = [];
    List<String> image = [];

    try {
      final pref = await SharedPreferences.getInstance();
      String ip = pref.getString("url") ?? "";
      String url = ip + "user_view_product_order_details";
      print(url);


      var data = await http.post(
          Uri.parse(url), body: {"poid": pref.getString("poid").toString()});
      var jsondata = json.decode(data.body);

      if (jsondata['status'] == "success") {
        var arr = jsondata["data"];
        for (int i = 0; i < arr.length; i++) {
          id.add(arr[i]['_id'].toString());

          total_amount.add(arr[i]['total_amount'].toString());
          date.add(arr[i]['date'].toString());
          name.add(arr[i]['PRODUCT_id']['name'].toString());
          image.add(pref.getString("imurl").toString() + arr[i]['PRODUCT_id']['image'].toString());
        }

        setState(() {
          id_ = id;
          name_=name;
          total_amount_ = total_amount;
          date_ = date;
          image_ = image;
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
      backgroundColor: const Color(0xFFFDF7E3),
      appBar: AppBar(
        title: const Text("Order Details List",style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        )),
        centerTitle: true,
        backgroundColor: const Color(0xFF9ABD6A),
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: ListView.builder(
          itemCount: id_.length,
          itemBuilder: (BuildContext context, int index) {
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
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8.0),
                          child: Image.network(
                            image_[index],
                            height: 80.0,
                            width: 80.0,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(
                                Icons.broken_image,
                                size: 80,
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
                                "Order ID: ${id_[index]}",
                                style: const TextStyle(
                                  fontSize: 14.0,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4.0),
                              Text(
                                "Name: ${name_[index]}",
                                style: const TextStyle(fontSize: 12.0),
                              ),
                              const SizedBox(height: 4.0),
                              Text(
                                "Amount: \₹${total_amount_[index]}",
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
                    // Row(
                    //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    //   children: [
                    //     ElevatedButton(
                    //       onPressed: () async {
                    //         final sh = await SharedPreferences.getInstance();
                    //         String url = sh.getString("url").toString();
                    //
                    //         try {
                    //           var data = await http.post(Uri.parse(url + "Farmer_delete_product"),
                    //               headers: {
                    //                 'Content-Type': 'application/json',
                    //               },
                    //               body: jsonEncode({
                    //                 'moid': id_[index],
                    //               }));
                    //
                    //           var jsondata = jsonDecode(data.body);
                    //           if (jsondata['status'] == "ok") {
                    //             ScaffoldMessenger.of(context).showSnackBar(
                    //               const SnackBar(
                    //                 content: Text("Order deleted successfully."),
                    //                 duration: Duration(seconds: 2),
                    //               ),
                    //             );
                    //
                    //             setState(() {
                    //               id_.removeAt(index);
                    //               total_amount_.removeAt(index);
                    //               name_.removeAt(index);
                    //               date_.removeAt(index);
                    //               image_.removeAt(index);
                    //             });
                    //           } else {
                    //             ScaffoldMessenger.of(context).showSnackBar(
                    //               const SnackBar(
                    //                 content: Text("Failed to delete order."),
                    //                 duration: Duration(seconds: 2),
                    //               ),
                    //             );
                    //           }
                    //         } catch (e) {
                    //           print(e);
                    //         }
                    //       },
                    //       style: ElevatedButton.styleFrom(
                    //         backgroundColor: Colors.red,
                    //       ),
                    //       child: const Text("Delete"),
                    //     ),
                    //   ],
                    // ),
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

class ViewProduct extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Product Details"),
      ),
      body: const Center(
        child: Text("Product details go here."),
      ),
    );
  }
}

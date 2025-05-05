import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

import 'Farmer add rentals.dart';
import 'Farmer my Rental detail view.dart';

class ViewMyRentalsPage extends StatefulWidget {
  const ViewMyRentalsPage({super.key});

  @override
  State<ViewMyRentalsPage> createState() => _ViewMyRentalsPageState();
}

class _ViewMyRentalsPageState extends State<ViewMyRentalsPage> {
  List<String> id_ = [];
  List<String> name_ = [];
  List<String> category_ = [];
  List<String> price_ = [];
  List<String> description_ = [];
  List<String> quantity_ = [];
  List<String> place_ = [];
  List<String> phone_ = [];
  List<String> image_ = [];

  @override
  void initState() {
    super.initState();
    view_data();
  }

  void view_data() async {
    List<String> id = [];
    List<String> name = [];
    List<String> category = [];
    List<String> price = [];
    List<String> description = [];
    List<String> quantity = [];
    List<String> place = [];
    List<String> phone = [];
    List<String> image = [];

    try {
      final pref = await SharedPreferences.getInstance();
      String ip = pref.getString("url") ?? "";
      String url = ip + "farmer_view_my_rentals";

      print(url);

      var data = await http.post(Uri.parse(url), body: {
        "fid": pref.getString("fid").toString(),
      });
      var jsondata = json.decode(data.body);

      if (jsondata['status'] == "ok") {
        var arr = jsondata["data"];

        for (int i = 0; i < arr.length; i++) {
          id.add(arr[i]['_id'].toString());
          name.add(arr[i]['name'].toString());
          price.add(arr[i]['price'].toString());
          place.add(arr[i]['place'].toString());
          image.add(pref.getString("imurl").toString() + arr[i]['image'].toString());
        }
        setState(() {
          id_ = id;
          name_ = name;
          category_ = category;
          description_ = description;
          price_ = price;
          quantity_ = quantity;
          place_ = place;
          phone_ = phone;
          image_ = image;
        });
      } else {
        print("Error: ${jsondata['message']}");
      }
    } catch (e) {
      print("Error: $e");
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
              Text('Delete Rental'),
            ],
          ),
          content: Text('Are you sure you want to delete this Rental?'),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF7E3), // Light background

      appBar: AppBar(
        title: const Text("MY RENTALS" ,style: TextStyle(
          fontSize: 24,
          fontFamily: 'Helvetica', // Uses custom font
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),),
        backgroundColor: const Color(0xFF9ABD6A),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.add), // "+" icon
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => AddRentalsPage()));
              print('Add button pressed');
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, // Two cards per row
            crossAxisSpacing: 8.0,
            mainAxisSpacing: 8.0,
            childAspectRatio: 0.75, // Adjust for taller cards
          ),
          itemCount: name_.length,
          itemBuilder: (BuildContext context, int index) {
            return Card(
              elevation: 6,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.0),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(16.0),
                    ),
                    child: Image.network(
                      image_[index],
                      height: 120.0,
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
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Name Text
                        Text(
                          name_[index],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16.0,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 4.0),
                        // Place with Location Icon
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on,
                              size: 16.0,
                              color: Colors.red, // Optional: Set color for the icon
                            ),
                            const SizedBox(width: 4.0),
                            Expanded(
                              child: Text(
                                place_[index],
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14.0,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4.0),
                        // Price Text
                        Text(
                          "\₹${price_[index]}",
                          style: const TextStyle(
                            fontSize: 16.0,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                        const SizedBox(height: 8.0),
                      ],
                    ),
                  ),
                  // Buttons Row
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // View More Button
                        SizedBox(
                          height: 30.0,
                          child: ElevatedButton(
                            onPressed: () async {
                              SharedPreferences sh = await SharedPreferences.getInstance();
                              sh.setString('mrid', id_[index]);

                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => Viewmyrentaldetail(),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              padding: const EdgeInsets.symmetric(horizontal: 14.0),
                            ),
                            child: const Text(
                              "View More",
                              style: TextStyle(fontSize: 14.0),
                            ),
                          ),
                        ),
                        // Delete Button
                        SizedBox(
                          height: 30.0,
                          child: ElevatedButton(
                            onPressed: () async {
                              bool confirm = await _showDeleteConfirmation(context);
                              if (confirm) {
                                final sh = await SharedPreferences.getInstance();
                                String url = sh.getString("url").toString();
                                try {
                                  var data = await http.post(
                                    Uri.parse(url + "Farmer_delete_rental"),
                                    headers: {
                                      'Content-Type': 'application/json',
                                    },
                                    body: jsonEncode({
                                      'mrid': sh.getString("mrid"),
                                    }),
                                  );
                                  var jasondata = jsonDecode(data.body);
                                  String status = jasondata['status'].toString();

                                  if (status == "ok") {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text("Product deleted successfully"),
                                        duration: Duration(seconds: 2),
                                      ),
                                    );
                                    Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(builder: (context) => ViewMyRentalsPage()),
                                    );
                                  }
                                } catch (e) {
                                  print(e);
                                }
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              padding: EdgeInsets.symmetric(horizontal: 8),
                              minimumSize: Size(0, 35),
                            ),
                            child: Text("Delete", style: TextStyle(color: Colors.white)),
                          ),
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
    );
  }
}
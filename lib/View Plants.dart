import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;


import 'Farmer plant detail view.dart';
import 'Farmer view plant cart.dart';

class PlantPage extends StatefulWidget {
  const PlantPage({super.key});

  @override
  State<PlantPage> createState() => _PlantPageState();
}

class _PlantPageState extends State<PlantPage> {
  List<String> id_ = [];
  List<String> name_ = [];
  List<String> quantity_ = [];
  List<String> image_ = [];

  @override
  void initState() {
    super.initState();
    view_data();
  }

  void view_data() async {
    List<String> id = [];
    List<String> name = [];
    List<String> quantity = [];
    List<String> image = [];

    try {
      final pref = await SharedPreferences.getInstance();
      String ip = pref.getString("url") ?? "";
      String url = ip+"app_view_plant";
      print(url);

      var data = await http.post(Uri.parse(url),body: {"place":pref.getString("far_place")});
      var jsondata = json.decode(data.body);

      if (jsondata['status'] == "success") {
        var arr = jsondata["data"];
        for (int i = 0; i < arr.length; i++) {
          id.add(arr[i]['_id'].toString());
          name.add(arr[i]['name'].toString());
          quantity.add(arr[i]['quantity'].toString());
          image.add(pref.getString("imurl").toString()+arr[i]['image'].toString());
        }
        setState(() {
          id_ = id;
          name_ = name;
          quantity_ = quantity;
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
      backgroundColor: const Color(0xFFFDF7E3), // Light background
      appBar: AppBar(
        title: const Text("PLANTS",style: TextStyle(
          fontSize: 24,
          fontFamily: 'Helvetica', // Uses custom font
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),),
        centerTitle: true,
          backgroundColor: const Color(0xFF9ABD6A),  // Updated color
          actions: [
      IconButton(
      icon: Icon(Icons.shopping_cart), // "+" icon
      onPressed: () {
        Navigator.push(context, MaterialPageRoute(builder: (context)=> PlantCartPage()));
        // For example, navigate to another page or show a dialog
        print('Add button pressed');
      },
    ),
      ]),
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
                  Expanded( // This ensures the content expands or contracts as needed
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            name_[index],
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16.0,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 8.0),
                          Align(
                            alignment: Alignment.bottomCenter,
                            child: ElevatedButton(
                              onPressed: () async {
                                SharedPreferences sh = await SharedPreferences.getInstance();
                                sh.setString('plid', id_[index]);

                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ViewPlant(),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                              ),
                              child: const Text("View More"),
                            ),
                          ),
                        ],
                      ),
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
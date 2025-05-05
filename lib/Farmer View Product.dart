import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'Farmer  product Detail view.dart';
import 'Farmer Add Product.dart';

class ProductPage extends StatefulWidget {
  const ProductPage({super.key});

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  List<String> id_ = [];
  List<String> name_ = [];
  List<String> price_ = [];
  List<String> image_ = [];

  @override
  void initState() {
    super.initState();
    view_data();
  }

  void view_data() async {
    List<String> id = [];
    List<String> name = [];
    List<String> price = [];
    List<String> image = [];

    try {
      final pref = await SharedPreferences.getInstance();
      String ip = pref.getString("url") ?? "";
      String url = ip + "app_view_product";
      print(url);

      var data = await http.post(Uri.parse(url), body: {"fid": pref.getString("fid")});
      var jsondata = json.decode(data.body);

      if (jsondata['status'] == "success") {
        var arr = jsondata["data"];
        for (int i = 0; i < arr.length; i++) {
          id.add(arr[i]['_id'].toString());
          name.add(arr[i]['name'].toString());
          price.add(arr[i]['price'].toString());
          image.add(pref.getString("imurl").toString() + arr[i]['image'].toString());
        }
        setState(() {
          id_ = id;
          name_ = name;
          price_ = price;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF7E3), // Light background

      appBar: AppBar(
        title: const Text("Product",style: TextStyle(
          fontSize: 24,
          fontFamily: 'Helvetica', // Uses custom font
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),),
        backgroundColor: const Color(0xFF9ABD6A),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.add),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => AddProductsPage()));
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 8.0,
            mainAxisSpacing: 8.0,
            childAspectRatio: 0.8,
          ),
          itemCount: name_.length,
          itemBuilder: (BuildContext context, int index) {
            return Card(
              child: Column(
                children: [
                  Expanded(
                    flex: 3,
                    child: ClipRRect(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(4)),
                      child: Image.network(
                        image_[index],
                        fit: BoxFit.cover,
                        width: double.infinity,
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(
                            Icons.broken_image,
                            size: 50,
                            color: Colors.grey,
                          );
                        },
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name_[index],
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              SizedBox(height: 4),
                              Text(
                                "\₹${price_[index]}",
                                style: TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () async {
                                    SharedPreferences sh = await SharedPreferences.getInstance();
                                    sh.setString('prid', id_[index]);
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => ViewProduct(),
                                      ),
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blue,
                                    padding: EdgeInsets.symmetric(horizontal: 8),
                                    minimumSize: Size(0, 35),
                                  ),
                                  child: Text("View", style: TextStyle(color: Colors.white)),
                                ),
                              ),
                              SizedBox(width: 8),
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
                                          headers: {
                                            'Content-Type': 'application/json',
                                          },
                                          body: jsonEncode({
                                            'prid': id_[index],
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
                                            MaterialPageRoute(builder: (context) => ProductPage()),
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
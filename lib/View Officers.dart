
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'Sent Doubt.dart';

class OfficerPage extends StatefulWidget {
  const OfficerPage({super.key});

  @override
  State<OfficerPage> createState() => _OfficerPageState();
}

class _OfficerPageState extends State<OfficerPage> {
  List<String> id_ = [];
  List<String> name_ = [];
  List<String> place_ = [];
  List<String> position_ = [];
  List<String> phone_ = [];
  List<String> image_ = [];

  @override
  void initState() {
    super.initState();
    viewData();
  }

  void viewData() async {
    try {
      final pref = await SharedPreferences.getInstance();
      String url = pref.getString("url").toString() + "app_view_officer";
      var data = await http.post(Uri.parse(url),body: {"place":pref.getString("far_place")});
      var jsonData = json.decode(data.body);
      if (jsonData['status'] == 'success') {
        var arr = jsonData["data"];
        setState(() {
          for (var officer in arr) {
            id_.add(officer['_id'].toString());
            name_.add(officer['name'].toString());
            position_.add(officer['position'].toString());
            place_.add(officer['place'].toString());
            phone_.add(officer['phone'].toString());
            image_.add(pref.getString("imurl").toString() + officer['image'].toString());
          }
        });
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
        title: const Text("Officer Profile",style: TextStyle(
          fontSize: 24,
          fontFamily: 'Helvetica', // Uses custom font
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),),
        centerTitle: true,
        backgroundColor: const Color(0xFF9ABD6A),
      ),
      body: id_.isEmpty
          ? Center(
        child: CircularProgressIndicator(color: Colors.white),
      )
          : ListView.builder(
        itemCount: id_.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: Card(
              color: Colors.blueGrey[800],
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
              elevation: 6,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 60,
                      backgroundImage: NetworkImage(image_[index]),
                      onBackgroundImageError: (_, __) => const Text("Image not available"),
                    ),
                    SizedBox(height: 16.0),
                    Text(
                      name_[index],
                      style: TextStyle(fontSize: 22.0, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    SizedBox(height: 8.0),
                    Text(
                      position_[index],
                      style: TextStyle(fontSize: 18.0, color: Colors.amberAccent),
                    ),
                    SizedBox(height: 12.0),
                    Divider(color: Colors.white30, thickness: 1),
                    SizedBox(height: 12.0),
                    InfoRow(icon: Icons.phone, text: phone_[index]),
                    SizedBox(height: 10.0),
                    InfoRow(icon: Icons.location_on, text: place_[index]),
                    SizedBox(height: 20.0),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          final sh = await SharedPreferences.getInstance();
                          sh.setString("officerid", id_[index]);
                          Fluttertoast.showToast(msg: "Selected Officer: ${name_[index]}");
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => SentDoubtPage()),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.amber,
                          padding: EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: Text("Ask a Doubt", style: TextStyle(fontSize: 18, color: Colors.black)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: Colors.amberAccent),
        SizedBox(width: 8.0),
        Text(
          text,
          style: TextStyle(fontSize: 16.0, color: Colors.white),
        ),
      ],
    );
  }
}


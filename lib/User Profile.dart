import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

import 'User Add System Feedback.dart';
import 'User Profile Update.dart';
import 'login.dart';

class UserprofilePage extends StatefulWidget {
  const UserprofilePage({super.key});

  @override
  State<UserprofilePage> createState() => _UserprofilePageState();
}

class _UserprofilePageState extends State<UserprofilePage> {
  List<Map<String, String>> users = [];

  @override
  void initState() {
    super.initState();
    viewData();
  }

  void viewData() async {
    try {
      final pref = await SharedPreferences.getInstance();
      String url = pref.getString("url").toString() + "View_user_profile";
      var data = await http.post(Uri.parse(url), body: {"lid": pref.getString("lid")});
      var jsonData = json.decode(data.body);

      if (jsonData['status'] == 'success') {
        var arr = jsonData["data"];
        setState(() {
          users = arr.map<Map<String, String>>((user) {
            return {
              "id": user['_id'].toString(),
              "name": user['name'].toString(),
              "gender": user['gender'].toString(),
              "post": user['post'].toString(),
              "pin": user['pin'].toString(),
              "place": user['place'].toString(),
              "phone": user['phone'].toString(),
              "image": pref.getString("imurl").toString() + user['image'].toString(),
            };
          }).toList();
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
        title: const Text("PROFILE",style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        )),
        centerTitle: true,
        backgroundColor: const Color(0xFF9ABD6A),
      ),
      body: users.isEmpty
          ? const Center(
        child: CircularProgressIndicator(color: Colors.white),
      )
          : SingleChildScrollView(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 100.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Profile Image
                CircleAvatar(
                  radius: 80,
                  backgroundImage: NetworkImage(users[0]['image']!),
                  onBackgroundImageError: (_, __) => const Icon(Icons.person, size: 80, color: Colors.white),
                ),
                const SizedBox(height: 20.0),

                // user Name
                Text(
                  users[0]['name']!,
                  style: const TextStyle(fontSize: 24.0, fontWeight: FontWeight.bold, color: Colors.grey),
                ),
                const SizedBox(height: 10.0),

                // All user Details
                _buildInfoCard(users[0]),
                const SizedBox(height: 20.0),

                // Buttons
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Column(
                    children: [
                      // Row for Update Account & Log Out buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                Fluttertoast.showToast(msg: "Update Account Clicked");
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => UserUpdateProfile(),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                                padding: const EdgeInsets.symmetric(vertical: 15),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              icon: const Icon(Icons.edit, color: Colors.white),
                              label: const Text("Update Account", style: TextStyle(fontSize: 16, color: Colors.white)),
                            ),
                          ),
                          const SizedBox(width: 15), // Increased spacing between buttons
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => Login(),
                                    ));
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.redAccent,
                                padding: const EdgeInsets.symmetric(vertical: 15),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              icon: const Icon(Icons.logout, color: Colors.white),
                              label: const Text("Log Out", style: TextStyle(fontSize: 16, color: Colors.white)),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20), // Increased spacing between buttons and Rate Us button

                      // Rate Us Button with Padding & Shadow Effect
                      Container(
                        width: double.infinity, // Full width
                        margin: const EdgeInsets.symmetric(horizontal: 10), // Add margin for better alignment
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Fluttertoast.showToast(msg: "Navigating to Rate Us Page");
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => UserSystemFeedbackPage(), // Replace with your actual rating page
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            padding: const EdgeInsets.symmetric(vertical: 18), // Increased button padding
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), // Softer rounded corners
                            elevation: 6, // Adds shadow effect
                          ),
                          icon: const Icon(Icons.star, color: Colors.white, size: 24),
                          label: const Text("Rate Us", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                        ),
                      ),
                    ],
                  ),
                ),


              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard(Map<String, String> user) {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
      elevation: 6,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            InfoRow(icon: Icons.male, label: "Gender", value: user['gender']!),
            const SizedBox(height: 10),
            InfoRow(icon: Icons.phone, label: "Phone", value: user['phone']!),
            const SizedBox(height: 10),
            InfoRow(icon: Icons.location_on, label: "Place", value: user['place']!),
            const SizedBox(height: 10),
            InfoRow(icon: Icons.home, label: "Post", value: user['post']!),
            const SizedBox(height: 10),
            InfoRow(icon: Icons.pin_drop, label: "PIN", value: user['pin']!),
          ],
        ),
      ),
    );
  }
}

class InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const InfoRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: Colors.green),
        const SizedBox(width: 10.0),
        Expanded(
          child: Text(
            "$label: $value",
            style: const TextStyle(fontSize: 16.0, color: Colors.black54),
          ),
        ),
      ],
    );
  }
}
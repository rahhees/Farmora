import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:untitled_farmer/Farmer%20Update%20Profile.dart';
import 'Farmer Home Cart Page.dart';
import 'System%20Feedback.dart';
import 'home.dart';
import 'login.dart';

class FarmerPage extends StatefulWidget {
  const FarmerPage({super.key});

  @override
  State<FarmerPage> createState() => _FarmerPageState();
}

class _FarmerPageState extends State<FarmerPage> {
  List<Map<String, String>> farmers = [];
  int _selectedIndex = 2; // Default to Profile Tab

  @override
  void initState() {
    super.initState();
    viewData();
  }

  void viewData() async {
    try {
      final pref = await SharedPreferences.getInstance();
      String url = pref.getString("url").toString() + "View_farmer_profile";
      var data = await http.post(Uri.parse(url), body: {"lid": pref.getString("lid")});
      var jsonData = json.decode(data.body);

      if (jsonData['status'] == 'success') {
        var arr = jsonData["data"];
        setState(() {
          farmers = arr.map<Map<String, String>>((farmer) {
            return {
              "id": farmer['_id'].toString(),
              "name": farmer['name'].toString(),
              "adharno": farmer['adharno'].toString(),
              "gender": farmer['gender'].toString(),
              "post": farmer['post'].toString(),
              "pin": farmer['pin'].toString(),
              "place": farmer['place'].toString(),
              "phone": farmer['phone'].toString(),
              "image": pref.getString("imurl").toString() + farmer['image'].toString(),
            };
          }).toList();
        });
      }
    } catch (e) {
      print("Error: $e");
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });

    // Handle navigation based on index
    switch (index) {
      case 0:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => HomePage(),
          ),
        );
        break;
      case 1:
      // Navigate to Orders page (replace with your actual page)
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => HomeCartPage(),
          ),
        );
        break;
      case 2:
      // Navigate to Profile page (replace with your actual page
        break;
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF7E3), // Light background
      appBar: AppBar(
        title: const Text(
          "Farmer Profile",
          style: TextStyle(
            fontSize: 24,
            fontFamily: 'Helvetica',
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF9ABD6A),
      ),
      body: farmers.isEmpty
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : SingleChildScrollView(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20.0),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 80,
                  backgroundImage: NetworkImage(farmers[0]['image']!),
                  onBackgroundImageError: (_, __) =>
                  const Icon(Icons.person, size: 80, color: Colors.white),
                ),
                const SizedBox(height: 20.0),
                Text(
                  farmers[0]['name']!,
                  style: const TextStyle(fontSize: 24.0, fontWeight: FontWeight.bold, color: Colors.grey),
                ),
                const SizedBox(height: 10.0),
                _buildInfoCard(farmers[0]),
                const SizedBox(height: 20.0),
                _buildButtons(context),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_bag), label: 'Products'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _buildInfoCard(Map<String, String> farmer) {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
      elevation: 6,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            InfoRow(icon: Icons.credit_card, label: "Aadhar", value: farmer['adharno']!),
            const SizedBox(height: 10),
            InfoRow(icon: Icons.male, label: "Gender", value: farmer['gender']!),
            const SizedBox(height: 10),
            InfoRow(icon: Icons.phone, label: "Phone", value: farmer['phone']!),
            const SizedBox(height: 10),
            InfoRow(icon: Icons.location_on, label: "Place", value: farmer['place']!),
            const SizedBox(height: 10),
            InfoRow(icon: Icons.home, label: "Post", value: farmer['post']!),
            const SizedBox(height: 10),
            InfoRow(icon: Icons.pin_drop, label: "PIN", value: farmer['pin']!),
          ],
        ),
      ),
    );
  }

  Widget _buildButtons(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    Fluttertoast.showToast(msg: "Update Account Clicked");
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => FarmerUpdateProfile()),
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
              const SizedBox(width: 15),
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
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity, // Makes the button take full width of the parent
            child: ElevatedButton.icon(
              onPressed: () {
                Fluttertoast.showToast(msg: "Navigating to Rate Us Page");
                Navigator.push(context, MaterialPageRoute(builder: (context) => SystemFeedbackPage()));
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                padding: const EdgeInsets.symmetric(vertical: 18),
              ),
              icon: const Icon(Icons.star, color: Colors.white, size: 24),
              label: const Text(
                "Rate Us",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
          )

        ],
      ),
    );
  }
}



class InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const InfoRow({super.key, required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: Colors.green),
        const SizedBox(width: 10),
        Text("$label: ", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        Expanded(child: Text(value, style: const TextStyle(fontSize: 16, color: Colors.black54))),
      ],
    );
  }
}

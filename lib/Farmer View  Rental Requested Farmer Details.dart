import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class RentalRequestedFarmerPage extends StatefulWidget {
  const RentalRequestedFarmerPage({super.key});

  @override
  State<RentalRequestedFarmerPage> createState() => _RentalRequestedFarmerPageState();
}

class _RentalRequestedFarmerPageState extends State<RentalRequestedFarmerPage> {
  List<Map<String, String>> farmers = [];

  @override
  void initState() {
    super.initState();
    viewData();
  }

  void viewData() async {
    try {
      final pref = await SharedPreferences.getInstance();
      String url = pref.getString("url").toString() + "View_rental_requested_farmer_profile";
      var response = await http.post(Uri.parse(url), body: {"mrid": pref.getString("mrid")});
      var jsonData = json.decode(response.body);

      if (jsonData['status'] == 'success') {
        var farmer = jsonData["data"];

        if (farmer == null) {
          print("Error: No farmer data found.");
          return;
        }

        var farmerDetails = farmer['FARMER_id']; // Extract farmer details

        if (farmerDetails == null) {
          print("FARMER_id is null for: ${farmer['_id']}");
          return;
        }

        Map<String, String> farmerData = {
          "id": farmerDetails['_id'].toString(),
          "name": farmerDetails['name'] ?? "N/A",
          "gender": farmerDetails['gender'] ?? "N/A",
          "post": farmerDetails['post'] ?? "N/A",
          "pin": farmerDetails['pin'].toString(),
          "email": farmerDetails['email'] ?? "N/A",
          "place": farmerDetails['place'] ?? "N/A",
          "phone": farmerDetails['phone'].toString(),
          "image": pref.getString("imurl").toString() + (farmerDetails['image'] ?? ""),
        };

        print("Farmer Data: $farmerData");

        // ✅ Update state with farmer data
        setState(() {
          farmers = [farmerData];
        });
      } else {
        print("Error: ${jsonData['message']}");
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
        title: const Text("Farmer Profile",style: TextStyle(
          fontSize: 24,
          fontFamily: 'Helvetica', // Uses custom font
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),),
        centerTitle: true,
        backgroundColor: const Color(0xFF9ABD6A), // Updated color
      ),
      body: farmers.isEmpty
          ? const Center(
        child: CircularProgressIndicator(color: Colors.white),
      )
          : SingleChildScrollView(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Profile Image
                CircleAvatar(
                  radius: 80,
                  backgroundImage: NetworkImage(farmers[0]['image']!),
                  onBackgroundImageError: (_, __) =>
                  const Icon(Icons.person, size: 80, color: Colors.white),
                ),
                const SizedBox(height: 20.0),

                // Farmer Name
                Text(
                  farmers[0]['name']!,
                  style: const TextStyle(
                      fontSize: 24.0, fontWeight: FontWeight.bold, color: Colors.grey),
                ),
                const SizedBox(height: 10.0),

                // All Farmer Details
                _buildInfoCard(farmers[0]),
              ],
            ),
          ),
        ),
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
            InfoRow(icon: Icons.male, label: "Gender", value: farmer['gender']!),
            const SizedBox(height: 10),
            InfoRow(icon: Icons.phone, label: "Phone", value: farmer['phone']!),
            const SizedBox(height: 10),
            InfoRow(icon: Icons.email, label: "Email", value: farmer['email']!),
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
        Icon(icon, color: Colors.amberAccent),
        const SizedBox(width: 10.0),
        Expanded(
          child: Text(
            "$label: $value",
            style: const TextStyle(fontSize: 16.0, color: Colors.black),
          ),
        ),
      ],
    );
  }
}

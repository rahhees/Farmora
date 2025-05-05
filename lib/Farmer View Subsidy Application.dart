import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:untitled_farmer/Farmer%20View%20Subsidy%20application%20Detail.dart';

class ViewSubsidyApplicationPage extends StatefulWidget {
  const ViewSubsidyApplicationPage({super.key});

  @override
  State<ViewSubsidyApplicationPage> createState() => _ViewSubsidyApplicationPageState();
}

class _ViewSubsidyApplicationPageState extends State<ViewSubsidyApplicationPage> {
  List<Map<String, String>> applications = [];

  @override
  void initState() {
    super.initState();
    viewData();
  }

  Future<void> viewData() async {
    try {
      final pref = await SharedPreferences.getInstance();
      String ip = pref.getString("url") ?? "";
      String url = ip+"farmer_view_subsidy_application";

      var response = await http.post(Uri.parse(url));

      if (response.statusCode == 200) {
        var jsonData = json.decode(response.body);

        if (jsonData['status'] == "success") {
          setState(() {
            applications = List<Map<String, String>>.from(
              jsonData["data"].map((item) => {
                "id": item['_id']?.toString() ?? "-", // Ensure id is not null
                "name": item['name']?.toString() ?? "Unknown",
                "phone": item['phone']?.toString() ?? "N/A",
                "email": item['email']?.toString() ?? "N/A",
                "place": item['place']?.toString() ?? "N/A",
                "applicationstatus": item['applicationstatus']?.toString() ?? "Pending",
                "accname": item['accname']?.toString() ?? "N/A",
                "accountno": item['accountno']?.toString() ?? "N/A",
                "ifsccode": item['ifsccode']?.toString() ?? "N/A",
                "bankname": item['bankname']?.toString() ?? "N/A",
                "subsidyAmount": item['subsidyamount']?.toString() ?? "0",
                "image": "${pref.getString("imurl") ?? ''}${item['image']?.toString() ?? ''}",
              }),
            );
          });
        } else {
          Fluttertoast.showToast(msg: "Failed to fetch data");
        }
      } else {
        Fluttertoast.showToast(msg: "Server Error: ${response.statusCode}");
      }
    } catch (e) {
      print("Error fetching data: $e");
      Fluttertoast.showToast(msg: "Error fetching data");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF7E3), // Light background

      appBar: AppBar(
        title: const Text("Subsidy Applications",style: TextStyle(
          fontSize: 24,
          fontFamily: 'Helvetica', // Uses custom font
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),),
        centerTitle: true,
        backgroundColor: const Color(0xFF9ABD6A),
      ),
      body: applications.isEmpty
          ? const Center(
        child: Text(
          "No Subsidy Application Found",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black54),
        ),
      )
          : ListView.builder(
        itemCount: applications.length,
        itemBuilder: (context, index) {
          var app = applications[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 4,
            child: ListTile(
              contentPadding: const EdgeInsets.all(12),
              leading: CircleAvatar(
                backgroundImage: app["image"]!.isNotEmpty
                    ? NetworkImage(app["image"]!)
                    : const AssetImage("assets/placeholder.png") as ImageProvider,
                radius: 30,
              ),
              title: Text(
                app["name"]!,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Phone: ${app["phone"]}"),
                  Text("Place: ${app["place"]}"),
                  Text("Account: ${app["accname"]} - ${app["accountno"]}"),
                  Text("IFSC: ${app["ifsccode"]}"),
                  Text("Bank: ${app["bankname"]}"),
                  Text("Status: ${app["applicationstatus"]}",
                      style: TextStyle(
                          color: app["applicationstatus"] == "Approved"
                              ? Colors.green
                              : Colors.red,
                          fontWeight: FontWeight.bold)),
                  Text("Subsidy: ₹${app["subsidyAmount"]}"),
                ],
              ),
              trailing: IconButton(
                icon: const Icon(Icons.visibility, color: Colors.blue),
                onPressed: () async {
                  SharedPreferences sh = await SharedPreferences.getInstance();
                  String? selectedId = applications[index]["id"];

                  if (selectedId == null || selectedId.isEmpty || selectedId == "-") {
                    Fluttertoast.showToast(msg: "Error: Invalid ID");
                    return;
                  }

                  await sh.setString('sid', selectedId);

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ViewSubsidyApplicationDetailPage(),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),

    );
  }
}

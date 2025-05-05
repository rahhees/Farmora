import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:untitled_farmer/Farmer%20View%20%20Rental%20Requested%20Farmer%20Details.dart';
import 'Farmer View Machinery Order Detail.dart';

class ViewRentRequestPage extends StatefulWidget {
  const ViewRentRequestPage({super.key});

  @override
  State<ViewRentRequestPage> createState() => _ViewRentRequestPageState();
}

class _ViewRentRequestPageState extends State<ViewRentRequestPage> {
  List<String> id_ = [];
  List<String> amount_ = [];
  List<String> status_ = [];
  List<String> from_date_ = [];
  List<String> to_date_ = [];
  List<String> name_ = [];
  List<String> image_ = [];

  @override
  void initState() {
    super.initState();
    view_data();
  }

  void view_data() async {
    List<String> id = [];
    List<String> amount = [];
    List<String> status = [];
    List<String> from_date = [];
    List<String> to_date = [];
    List<String> name = [];
    List<String> image = [];

    try {
      final pref = await SharedPreferences.getInstance();
      String ip = pref.getString("url") ?? "";
      String url = ip + "farmer_view_rent_requests";

      var data = await http.post(Uri.parse(url),body: {"fid": pref.getString("fid")});
      var jsondata = json.decode(data.body);

      if (jsondata['status'] == "success" && jsondata["data"] != null && jsondata["data"].isNotEmpty) {
        var arr = jsondata["data"];
        for (var item in arr) {
          id.add(item['_id']?.toString() ?? "");
          name.add(item['RENT_EQP_ID']?['name']?.toString() ?? "Unknown");
          image.add(pref.getString("imurl").toString() + (item['RENT_EQP_ID']?['image']?.toString() ?? ""));
          amount.add(item['amount']?.toString() ?? "0");
          status.add(item['status']?.toString() ?? "Pending");
          from_date.add(item['from_date']?.toString() ?? "N/A");
          to_date.add(item['to_date']?.toString() ?? "N/A");
        }
      } else {
        print("No data found");
      }
    } catch (e) {
      print("Error: $e");
    }

    setState(() {
      id_ = id;
      amount_ = amount;
      status_ = status;
      from_date_ = from_date;
      to_date_ = to_date;
      name_ = name;
      image_ = image;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF7E3),
      appBar: AppBar(
        title: const Text(
          "Rental Orders",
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
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12.0),
                          child: Image.network(
                            image_[index],
                            height: 80.0,
                            width: 80.0,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 16.0),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name_[index],
                                style: const TextStyle(
                                  fontSize: 18.0,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4.0),
                              Text(
                                "Amount: ₹${amount_[index]}",
                                style: const TextStyle(
                                  fontSize: 16.0,
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4.0),
                              Text(
                                "From: ${from_date_[index]} - To: ${to_date_[index]}",
                                style: const TextStyle(fontSize: 14.0),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12.0),
                    Text(
                      "Status: ${status_[index]}",
                      style: const TextStyle(
                        fontSize: 14.0,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 12.0),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        ElevatedButton(
                          onPressed: () async {
                            await handleRentalAction(context, id_[index], "Farmer_approve_rental", "Approved Rental Booking");
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          ),
                          child: const Text("Approve"),
                        ),
                        ElevatedButton(
                          onPressed: () async {
                            await handleRentalAction(context, id_[index], "Farmer_reject_rental", "Rejected Rental Booking");
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          ),
                          child: const Text("Reject"),
                        ),
                        ElevatedButton(
                          onPressed: () async {
                            SharedPreferences sh = await SharedPreferences.getInstance();
                            sh.setString("mrid", id_[index]);
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => RentalRequestedFarmerPage()),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          ),
                          child: const Text("View Details"),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> handleRentalAction(BuildContext context, String id, String endpoint, String successMessage) async {
    Fluttertoast.showToast(msg: "Processing...");
    final sh = await SharedPreferences.getInstance();
    String url = sh.getString("url").toString();
    sh.setString("mrid", id);
    try {
      var response = await http.post(
        Uri.parse("$url$endpoint"),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'mrid': sh.getString("mrid").toString()}),
      );
      var jsonData = jsonDecode(response.body);
      if (jsonData['status'] == "success") {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(successMessage),
            duration: Duration(seconds: 4),
          ),
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => ViewRentRequestPage()),
        );
      } else {
        showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: Text('Failed'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text('OK'),
                ),
              ],
            );
          },
        );
      }
    } catch (e) {
      print(e);
    }
  }
}


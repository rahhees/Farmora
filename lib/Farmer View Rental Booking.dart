import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class RentalOrderPage extends StatefulWidget {
  const RentalOrderPage({super.key});

  @override
  State<RentalOrderPage> createState() => _RentalOrderPageState();
}

class _RentalOrderPageState extends State<RentalOrderPage> {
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
    viewData();
  }

  void viewData() async {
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
      String url = ip + "farmer_view_rent_orders";
      print("Fetching: $url");

      var data = await http.post(Uri.parse(url),body: {
        "fid": pref.getString("fid").toString(),
      });
      var jsonData = json.decode(data.body);

      if (jsonData['status'] == "success") {
        var arr = jsonData["data"];
        for (var item in arr) {
          id.add(item['_id']?.toString() ?? "");
          name.add(item['RENT_EQP_ID']?['name']?.toString() ?? "Unknown");
          image.add(pref.getString("imurl").toString() + (item['RENT_EQP_ID']?['image']?.toString() ?? ""));
          amount.add(item['amount']?.toString() ?? "0");
          status.add(item['status']?.toString() ?? "Pending");
          from_date.add(item['from_date']?.toString() ?? "N/A");
          to_date.add(item['to_date']?.toString() ?? "N/A");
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
      } else {
        print("Error: ${jsonData['message']}");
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
              const Icon(Icons.delete, color: Colors.red),
              const SizedBox(width: 8),
              const Text('Cancel Order'),
            ],
          ),
          content: const Text('Are you sure you want to cancel this order?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('No'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Yes', style: TextStyle(color: Colors.red)),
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
        title: const Text("Rental Orders",style: TextStyle(
          fontSize: 24,
          fontFamily: 'Helvetica', // Uses custom font
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),),
        backgroundColor: const Color(0xFF9ABD6A),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: id_.isEmpty
            ? const Center(child: Text("No rental orders found"))
            : ListView.builder(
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
                          borderRadius: BorderRadius.circular(30.0),
                          child: Image.network(
                            image_[index],
                            height: 60.0,
                            width: 60.0,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.error, size: 60, color: Colors.red),
                          ),
                        ),
                        const SizedBox(width: 12.0),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name_[index],
                                style: const TextStyle(
                                  fontSize: 16.0,
                                  fontWeight: FontWeight.bold,
                                ),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 2,
                              ),
                              Text("Amount: \₹${amount_[index]}", style: const TextStyle(fontSize: 14.0, color: Colors.green)),
                              Text("From: ${from_date_[index]} - To: ${to_date_[index]}", style: const TextStyle(fontSize: 12.0)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12.0),
                    Text("Status: ${status_[index]}", style: const TextStyle(fontSize: 14.0, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 12.0),
                    ElevatedButton(
                      onPressed: () async {
                        bool confirm = await _showDeleteConfirmation(context);
                        if (!confirm) return;

                        final sh = await SharedPreferences.getInstance();
                        String url = sh.getString("url").toString();
                        sh.setString("mrid", id_[index]);
                        try {
                          var data = await http.post(
                            Uri.parse(url + "Farmer_cancel_rent_request"),
                            headers: {'Content-Type': 'application/json'},
                            body: jsonEncode({'mrid': sh.getString("mrid").toString()}),
                          );
                          var jsonData = jsonDecode(data.body);
                          if (jsonData['status'] == "success") {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Cancelled Rental Booking")));
                            viewData();
                          }
                        } catch (e) {
                          print(e);
                        }
                      },
                      child: const Text("CANCEL"),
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
}

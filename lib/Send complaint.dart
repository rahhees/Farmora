import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class SentComplaintPage extends StatefulWidget {
  @override
  _SentComplaintPageState createState() => _SentComplaintPageState();
}

class _SentComplaintPageState extends State<SentComplaintPage> {
  _SentComplaintPageState() {
    view_data();
  }

  final titleController = TextEditingController();
  final descriptionController = TextEditingController();

  List<String> id_ = <String>[];
  List<String> title_ = <String>[];
  List<String> description_ = <String>[];
  List<String> reply_ = <String>[];

  void view_data() async {
    List<String> id = <String>[];
    List<String> title = <String>[];
    List<String> description = <String>[];
    List<String> reply = <String>[];

    try {
      final pref = await SharedPreferences.getInstance();
      String url = pref.getString("url").toString() + "farmer_view_complaint";
      var data = await http.post(Uri.parse(url), body: {"fid": pref.getString("fid").toString()});
      var jsondata = json.decode(data.body);
      var arr = jsondata["data"];

      for (int i = 0; i < arr.length; i++) {
        id.add(arr[i]['_id'].toString());
        title.add(arr[i]['title'].toString());
        description.add(arr[i]['description'].toString());
        reply.add(arr[i]['reply'].toString());
      }
      setState(() {
        id_ = id;
        title_ = title;
        description_ = description;
        reply_ = reply;
      });
    } catch (e) {
      print("Error: $e");
    }
  }

  void sendComplaint(String title, String description) async {
    try {
      final sh = await SharedPreferences.getInstance();
      String url = sh.getString("url").toString() + "farmer_add_complaint";

      var data = await http.post(Uri.parse(url),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            "title": title,
            "description": description,
            "fid": sh.getString("fid").toString(),
          }));

      var jsondata = jsonDecode(data.body);
      String status = jsondata['status'].toString();

      if (status == "success") {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Complaint Submitted"), duration: Duration(seconds: 4)),
        );
        view_data();
      } else {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text('Error'),
            content: Text('There was an issue sending the complaint.'),
            actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text('OK'))],
          ),
        );
      }
    } catch (e) {
      print(e);
    }
    titleController.clear();
    descriptionController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1E3A5F), Color(0xFF101820)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Text(
                    "TELL YOUR COMPLAINT",
                    style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
                SizedBox(height: 16),
                TextField(
                  controller: titleController,
                  style: TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: "Enter your complaint",
                    labelStyle: TextStyle(color: Colors.green[400]),
                    enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.grey[600]!)),
                  ),
                ),
                SizedBox(height: 10),
                TextField(
                  controller: descriptionController,
                  style: TextStyle(color: Colors.white),
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: "Enter description",
                    labelStyle: TextStyle(color: Colors.green[400]),
                    enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.grey[600]!)),
                  ),
                ),
                SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () => sendComplaint(titleController.text, descriptionController.text),
                  child: Text("Send Complaint"),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green[600]),
                ),
                SizedBox(height: 20),
                Text("Submitted Complaints:", style: TextStyle(color: Colors.green[400], fontSize: 18, fontWeight: FontWeight.bold)),
                SizedBox(height: 10),
                Expanded(
                  child: ListView.builder(
                    itemCount: id_.length,
                    itemBuilder: (context, index) => Card(
                      color: Color(0xFF2A3D55),
                      elevation: 5,
                      margin: EdgeInsets.symmetric(vertical: 5),
                      child: Padding(
                        padding: EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Title: ${title_[index]}", style: TextStyle(color: Colors.green[400], fontWeight: FontWeight.bold, fontSize: 18)),
                            SizedBox(height: 5),
                            Text("Description: ${description_[index]}", style: TextStyle(color: Colors.white70, fontSize: 16)),
                            SizedBox(height: 10),
                            Container(
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Color(0xFF1A1A1A),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                children: [
                                  Text("Reply: ", style: TextStyle(color: Colors.green[400], fontWeight: FontWeight.bold, fontSize: 16)),
                                  Expanded(child: Text(reply_[index], style: TextStyle(color: Colors.white, fontSize: 16))),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
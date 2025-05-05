import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class SentDoubtPage extends StatefulWidget {
  @override
  _SentDoubtPageState createState() => _SentDoubtPageState();
}

class _SentDoubtPageState extends State<SentDoubtPage> {
  _SentDoubtPageState() {
    view_data();
  }

  final questionController = TextEditingController();
  final descriptionController = TextEditingController();

  List<String> id_ = <String>[];
  List<String> question_ = <String>[];
  List<String> description_ = <String>[];
  List<String> reply_ = <String>[];

  void view_data() async {
    List<String> id = <String>[];
    List<String> question = <String>[];
    List<String> description = <String>[];
    List<String> reply = <String>[];

    try {
      final pref = await SharedPreferences.getInstance();
      String ip = pref.getString("url").toString();
      String url = ip + "app_view_doubt";
      var data = await http.post(Uri.parse(url), body: {
        "officerid": pref.getString("officerid").toString(),
        "fid": pref.getString("fid").toString(),
      });

      var jsondata = json.decode(data.body);
      String status = jsondata['status'];
      var arr = jsondata["data"];

      for (int i = 0; i < arr.length; i++) {
        id.add(arr[i]['_id'].toString());
        question.add(arr[i]['question'].toString());
        description.add(arr[i]['description'].toString());
        reply.add(arr[i]['reply'].toString());
      }

      setState(() {
        id_ = id;
        question_ = question;
        description_ = description;
        reply_ = reply;
      });
    } catch (e) {
      print("Error: " + e.toString());
    }
  }

  void sendDoubt(String question, String description) async {
    try {
      final sh = await SharedPreferences.getInstance();
      String url = sh.getString("url").toString();

      var data = await http.post(Uri.parse(url + "add_doubt"),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'question': question,
            "description": description,
            "officerid": sh.getString("officerid").toString(),
            "fid": sh.getString("fid").toString(),
          }));

      var jsondata = jsonDecode(data.body);
      String status = jsondata['status'].toString();

      if (status == "success") {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Doubt submitted successfully"), duration: Duration(seconds: 4)),
        );
        Navigator.push(context, MaterialPageRoute(builder: (context) => SentDoubtPage()));
      } else {
        showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: Text('Error'),
              content: Text('There is an issue submitting the doubt.'),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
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

    questionController.clear();
    descriptionController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF7E3), // Light background
      appBar: AppBar(
        title: Text("TELL YOUR DOUBT",style: TextStyle(
          fontSize: 24,
          fontFamily: 'Helvetica', // Uses custom font
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),),
        backgroundColor: const Color(0xFF9ABD6A),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              TextField(
                controller: questionController,
                decoration: InputDecoration(
                  labelText: "Enter your doubt",
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 10),
              TextField(
                controller: descriptionController,
                decoration: InputDecoration(
                  labelText: "Enter description",
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              SizedBox(height: 10),
              ElevatedButton(
                onPressed: () {
                  sendDoubt(questionController.text, descriptionController.text);
                },
                child: Text("Send Doubt"),
                style: ElevatedButton.styleFrom(primary: Colors.green),
              ),
              SizedBox(height: 20),
              Text(
                "Submitted Doubts:",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              Container(
                height: 630,
                child: ListView.builder(
                  itemCount: id_.length,
                  itemBuilder: (context, index) {
                    return Card(
                      elevation: 5,
                      margin: EdgeInsets.symmetric(vertical: 5),
                      child: Padding(
                        padding: EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Doubt: ${question_[index]}",
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                            ),
                            SizedBox(height: 5),
                            Text(
                              "Description: ${description_[index]}",
                              style: TextStyle(fontSize: 20),
                            ),
                            Text(
                              "Reply: ${reply_[index]}",
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

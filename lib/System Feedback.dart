import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class SystemFeedbackPage extends StatefulWidget {
  @override
  _SystemFeedbackPageState createState() => _SystemFeedbackPageState();
}

class _SystemFeedbackPageState extends State<SystemFeedbackPage> {
  // List to store submitted doubts
  // List<Map<String, String>> doubts = [];

  // _SystemFeedbackPageState(){
  //   view_data();
  // }

  // Controllers for the input fields
  final feedbackController = TextEditingController();
  double _rating = 0.0;
  final  typeController= TextEditingController();

  List<String> id_ = <String>[];
  List<String> feedback_ = <String>[];
  List<String> rating_ = <String>[];
  List<String> type_ = <String>[];

  get systemfeedback=> null;




  // void view_data() async {
  //   List<String> id = <String>[];
  //   List<String> feedback = <String>[];
  //   List<String> rating = <String>[];
  //   List<String> type = <String>[];
  //
  //
  //
  //   try {
  //     final pref = await SharedPreferences.getInstance();
  //
  //     String ip = pref.getString("url").toString();
  //
  //     String url = ip + "farmer_view_feedback";
  //     print(url);
  //     var data = await http.post(Uri.parse(url),body: {
  //       "fid": pref.getString("fid").toString(),
  //     });
  //
  //     var jsondata = json.decode(data.body);
  //     String status = jsondata['status'];
  //     var arr = jsondata["data"];
  //
  //     for (int i = 0; i < arr.length; i++) {
  //       id.add(arr[i]['_id'].toString());
  //       feedback.add(arr[i]['feedback'].toString());
  //       rating.add(arr[i]['rating'].toString());
  //       type.add(arr[i]['type'].toString());
  //
  //
  //
  //     }
  //     setState(() {
  //       id_ = id;
  //       feedback_=feedback;
  //       rating_=rating;
  //       type_=type;
  //
  //
  //     });
  //     print(status);
  //   } catch (e) {
  //     print("Error ------------------- " + e.toString());
  //   }
  // }

  // Method to send system feedback
  void SystemFeedback( String description) async {
    try {

      final sh = await SharedPreferences.getInstance();

      String url = sh.getString("url").toString();
      print(url);

      print("started");
      var data = await http.post(Uri.parse(url + "add_system_feedback"),
          headers: {
            'Content-Type': 'application/json',
          },
          body:jsonEncode(  {

            "feedback": description,
            "rating": _rating,
            "lid": sh.getString("lid").toString(),
          })
      );
      var jasondata = jsonDecode(data.body);

      String status = jasondata['status'].toString();

      if (status == "success") {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Success"),
            duration: Duration(seconds: 4),
          ),
        );
        Navigator.push(context, MaterialPageRoute(builder: (context)=>  SystemFeedbackPage()));

      }
      else {
        // Show an error message for invalid username or password
        showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: Text(''),
              content: Text(
                  'There is having some issue to send the feedback.'),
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
    }
    catch(e)
    {
      print(e);
    }


    // Clear the input fields
    feedbackController.clear();
    typeController.clear();
    setState(() {
      _rating = 0.0;
    });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blueGrey[900],
      appBar: AppBar(
        title: Text('System Feedback',style: TextStyle(
          fontSize: 24,
          fontFamily: 'Helvetica', // Uses custom font
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),),
        backgroundColor: const Color(0xFF9ABD6A),
        centerTitle: true,
        elevation: 4,
      ),
      body: Center(
        child: Card(
          margin: EdgeInsets.all(16),
          color: Colors.blueGrey[800],
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 8,
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    "Give Your Feedback",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  SizedBox(height: 20),
                  TextFormField(
                    controller: feedbackController,
                    style: TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: 'Enter your feedback',
                      labelStyle: TextStyle(color: Colors.white70),
                      filled: true,
                      fillColor: Colors.blueGrey[700],
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.white),
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your feedback';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 20),
                  Text("Rate Us", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                  SizedBox(height: 10),
                  RatingBar.builder(
                    initialRating: _rating,
                    minRating: 1,
                    direction: Axis.horizontal,
                    allowHalfRating: true,
                    itemCount: 5,
                    itemPadding: EdgeInsets.symmetric(horizontal: 4.0),
                    itemBuilder: (context, _) => Icon(Icons.star, color: Colors.amber),
                    onRatingUpdate: (rating) {
                      setState(() {
                        _rating = rating;
                      });
                    },
                  ),
                  SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        String feedback = feedbackController.text.trim();
                        if (feedback.isNotEmpty) {
                          SystemFeedback(feedback);
                        }
                      },
                      child: Text("Submit Feedback", style: TextStyle(fontSize: 18)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber,
                        foregroundColor: Colors.black,
                        padding: EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

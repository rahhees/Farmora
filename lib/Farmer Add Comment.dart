import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AddCommentPage extends StatefulWidget {
  @override
  _AddCommentPageState createState() => _AddCommentPageState();
}

class _AddCommentPageState extends State<AddCommentPage> {
  _AddCommentPageState() {
    view_data();
  }

  // Controllers for the input fields
  final commentController = TextEditingController();

  List<String> id_ = <String>[];
  List<String> comment_ = <String>[];
  List<String> name_ = <String>[];

  void view_data() async {
    List<String> id = <String>[];
    List<String> comment = <String>[];
    List<String> name = <String>[];

    try {
      final pref = await SharedPreferences.getInstance();
      String ip = pref.getString("url").toString();
      String url = ip + "farmer_view_comment";
      String postId = pref.getString('postid') ?? '';

      var data = await http.post(Uri.parse(url), body: {
        'postId': postId,
      });

      var jsondata = json.decode(data.body);
      String status = jsondata['status'];
      var arr = jsondata["data"];

      for (int i = 0; i < arr.length; i++) {
        id.add(arr[i]['_id'].toString());
        comment.add(arr[i]['comment'].toString());
        name.add(arr[i]['FARMER_id']['name'].toString());
      }
      setState(() {
        id_ = id;
        comment_ = comment;
        name_ = name;
      });
      print(status);
    } catch (e) {
      print("Error ------------------- " + e.toString());
    }
  }

  // Method to send comment
  void sendComment(String comment) async {
    try {
      final sh = await SharedPreferences.getInstance();
      String url = sh.getString("url").toString();
      print(url);

      var data = await http.post(Uri.parse(url + "farmer_add_comment"),
          headers: {
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            "comment": comment,
            "fid": sh.getString("fid").toString(),
            "postId": sh.getString("postid").toString(),
          }));
      var jasondata = jsonDecode(data.body);

      String status = jasondata['status'].toString();

      if (status == "ok") {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Comment posted successfully!"),
            duration: Duration(seconds: 3),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (context) => AddCommentPage()));
      } else {
        showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: Text('Error'),
              content: Text('Failed to post comment. Please try again.'),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text('OK', style: TextStyle(color: Colors.green)),
                ),
              ],
            );
          },
        );
      }
    } catch (e) {
      print(e);
    }

    // Clear the input field
    commentController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF7E3),
      appBar: AppBar(
        title: Text(
          "Comments",style: TextStyle(
          fontSize: 24,
          fontFamily: 'Helvetica', // Uses custom font
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        ),
        backgroundColor: const Color(0xFF9ABD6A),
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          // Comment Input Section
          Padding(
            padding: EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Add a Comment",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.green[800],
                  ),
                ),
                SizedBox(height: 10),
                TextField(
                  controller: commentController,
                  decoration: InputDecoration(
                    hintText: "Write your comment here...",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Colors.green),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Colors.green, width: 2),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                  maxLines: 3,
                ),
                SizedBox(height: 16),
                Center(
                  child: ElevatedButton(
                    onPressed: () {
                      if (commentController.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("Please enter a comment."),
                            backgroundColor: Colors.red,
                          ),
                        );
                      } else {
                        sendComment(commentController.text.trim());
                      }
                    },
                    child: Text(
                      "Post Comment",
                      style: TextStyle(fontSize: 16),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF9ABD6A),
                      padding: EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 20, thickness: 1, color: Colors.grey[300]),
          // Comments List Section
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: 16),
              itemCount: id_.length,
              itemBuilder: (context, index) {
                return Card(
                  elevation: 2,
                  margin: EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name_[index],
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.green[800],
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          comment_[index],
                          style: TextStyle(fontSize: 14),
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
    );
  }
}
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:untitled_farmer/Farmer%20Add%20Comment.dart';
import 'package:untitled_farmer/Farmer%20Add%20post.dart';

class ViewMyPostPage extends StatefulWidget {
  const ViewMyPostPage({super.key});

  @override
  State<ViewMyPostPage> createState() => _ViewMyPostPageState();
}

class _ViewMyPostPageState extends State<ViewMyPostPage> {
  _ViewMyPostPageState() {
    view_data();
  }

  List<String> id_ = <String>[];
  List<String> description_ = <String>[];
  List<String> date_ = <String>[];
  List<String> image_ = <String>[];
  List<String> likes_ = <String>[];


  void view_data() async {
    List<String> id = <String>[];
    List<String> description = <String>[];
    List<String> date = <String>[];
    List<String> image = <String>[];
    List<String> likes = <String>[];

    try {
      final pref = await SharedPreferences.getInstance();
      String ip = pref.getString("url").toString();
      String url = ip + "farmer_view_my_post";
      var data = await http.post(Uri.parse(url),body: {"fid": pref.getString("fid")});

      var jsondata = json.decode(data.body);
      String status = jsondata['status'];
      var arr = jsondata["data"];

      for (int i = 0; i < arr.length; i++) {
        id.add(arr[i]['_id'].toString());
        description.add(arr[i]['description'].toString());
        date.add(arr[i]['date'].toString());
        likes.add(arr[i]['likes'].toString());
        image.add(
            pref.getString("imurl").toString() + arr[i]['image'].toString());
      }
      setState(() {
        id_ = id;
        description_ = description;
        date_ = date;
        image_ = image;
        likes_= likes;
      });
    } catch (e) {
      print("Error ------------------- " + e.toString());
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF7E3), // Light background

      appBar: AppBar(
        title: const Text("MY POST & COMMENT",style: TextStyle(
          fontSize: 24,
          fontFamily: 'Helvetica', // Uses custom font
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),),
        backgroundColor: const Color(0xFF9ABD6A),
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_a_photo),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => AddPostPage()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              physics: const BouncingScrollPhysics(),
              itemCount: id_.length,
              itemBuilder: (BuildContext context, int index) {
                return Padding(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Card(
                    elevation: 6,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.0),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(16.0),
                            topRight: Radius.circular(16.0),
                          ),
                          child: Image.network(
                            image_[index],
                            height: 200.0,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              print(
                                  "Error loading image: ${image_[index]}"); // Debugging
                              return Container(
                                height: 200.0,
                                color: Colors.grey[300],
                                child: const Center(
                                  child: Icon(
                                    Icons.broken_image,
                                    color: Colors.grey,
                                    size: 50.0,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                description_[index],
                                style: const TextStyle(
                                  fontSize: 16.0,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),

                              const SizedBox(height: 8.0),
                              Text(
                                "Posted on: ${date_[index]}",
                                style: TextStyle(
                                  fontSize: 14.0,
                                  color: Colors.grey[600],
                                ),
                              ),
                              const SizedBox(height: 16.0),

                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  // Delete Button with confirmation
                                  TextButton.icon(
                                    onPressed: () {
                                      showDialog(
                                        context: context,
                                        builder: (context) {
                                          return AlertDialog(
                                            title: const Text('Confirm Delete'),
                                            content: const Text('Are you sure you want to delete this post?'),
                                            actions: [
                                              TextButton(
                                                onPressed: () {
                                                  Navigator.of(context).pop();
                                                },
                                                child: const Text('Cancel'),
                                              ),
                                              TextButton(
                                                onPressed: () async {
                                                  Navigator.of(context).pop();
                                                  try {
                                                    final sh = await SharedPreferences.getInstance();
                                                    String url = sh.getString("url").toString();
                                                    var data = await http.post(
                                                      Uri.parse(url + "farmer_delete_post"),
                                                      headers: {'Content-Type': 'application/json'},
                                                      body: jsonEncode({
                                                        "postId": id_[index],
                                                      }),
                                                    );
                                                    var jsonData = jsonDecode(data.body);
                                                    if (jsonData['status'].toString() == "ok") {
                                                      ScaffoldMessenger.of(context).showSnackBar(
                                                        const SnackBar(content: Text("Deleted successfully"), duration: Duration(seconds: 4)),
                                                      );
                                                    } else {
                                                      showDialog(
                                                        context: context,
                                                        builder: (context) {
                                                          return AlertDialog(
                                                            title: const Text('Error'),
                                                            content: const Text('Failed to delete post.'),
                                                            actions: [
                                                              TextButton(
                                                                onPressed: () {
                                                                  Navigator.of(context).pop();
                                                                },
                                                                child: const Text('OK'),
                                                              ),
                                                            ],
                                                          );
                                                        },
                                                      );
                                                    }
                                                  } catch (e) {
                                                    print(e);
                                                  }
                                                },
                                                child: const Text('Delete'),
                                              ),
                                            ],
                                          );
                                        },
                                      );
                                    },
                                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                                    label: const Text(
                                      "Delete",
                                      style: TextStyle(color: Colors.red),
                                    ),
                                  ),
                                  // Comment Button
                                  TextButton.icon(
                                    onPressed: () async {
                                      final sh = await SharedPreferences.getInstance();
                                      sh.setString("postid", id_[index]);
                                      Fluttertoast.showToast(msg: "----" + id_[index].toString());
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => AddCommentPage(),
                                        ),
                                      );
                                    },
                                    icon: const Icon(Icons.comment_outlined, color: Colors.indigo),
                                    label: const Text(
                                      "Comment",
                                      style: TextStyle(color: Colors.indigo),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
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

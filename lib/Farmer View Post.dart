import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:untitled_farmer/Farmer%20Add%20Comment.dart';
import 'package:untitled_farmer/Farmer%20Add%20post.dart';
import 'package:untitled_farmer/Farmer%20View%20My%20Posts.dart';

class ViewPostPage extends StatefulWidget {
  const ViewPostPage({super.key});

  @override
  State<ViewPostPage> createState() => _ViewPostPageState();
}

class _ViewPostPageState extends State<ViewPostPage> {
  _ViewPostPageState() {
    view_data();
  }

  List<String> id_ = <String>[];
  List<String> description_ = <String>[];
  List<String> date_ = <String>[];
  List<String> image_ = <String>[];
  List<String> name_ = <String>[];


  void view_data() async {
    List<String> id = <String>[];
    List<String> description = <String>[];
    List<String> date = <String>[];
    List<String> image = <String>[];
    List<String> name = <String>[];

    try {
      final pref = await SharedPreferences.getInstance();
      String ip = pref.getString("url").toString();
      String url = ip + "farmer_view_post";
      var data = await http.post(Uri.parse(url),body: {"fid": pref.getString("fid")});

      var jsondata = json.decode(data.body);
      String status = jsondata['status'];
      var arr = jsondata["data"];

      for (int i = 0; i < arr.length; i++) {
        id.add(arr[i]['_id'].toString());
        description.add(arr[i]['description'].toString());
        date.add(arr[i]['date'].toString());

        // Safely access FARMER_id['name']
        var farmerData = arr[i]['FARMER_id'];
        name.add(farmerData != null && farmerData['name'] != null
            ? farmerData['name'].toString()
            : "Unknown Farmer");

        image.add(pref.getString("imurl").toString() + arr[i]['image'].toString());
      }

      setState(() {
        id_ = id;
        description_ = description;
        date_ = date;
        image_ = image;
        name_= name;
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
        title: const Text("POST & COMMENT",style: TextStyle(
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
                MaterialPageRoute(builder: (context) => ViewMyPostPage()),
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
                // Assuming likes_ is a list of like counts for each post
               // int likeCount = likes_[index]; // Replace with actual like count logic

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
                                "Posted on: ${name_[index]}",
                                style: TextStyle(
                                  fontSize: 14.0,
                                  color: Colors.grey[600],
                                ),
                              ),
                              const SizedBox(height: 16.0),


                              Row(
                                mainAxisAlignment: MainAxisAlignment
                                    .spaceBetween,
                                children: [
                                  // Like Button with count
                                  // TextButton.icon(
                                  //   onPressed: () {
                                  //     setState(() async {
                                  //         try {
                                  //
                                  //           final sh = await SharedPreferences.getInstance();
                                  //
                                  //           String url = sh.getString("url").toString();
                                  //           print(url);
                                  //
                                  //           print("started");
                                  //           var data = await http.post(Uri.parse(url + "farmer_add_postlike"),
                                  //               headers: {
                                  //                 'Content-Type': 'application/json',
                                  //               },
                                  //               body:jsonEncode(  {
                                  //                 // "likes": likes,
                                  //                 "fid": sh.getString("fid").toString(),
                                  //                 "postId": sh.getString("postid").toString(),
                                  //                 //
                                  //               })
                                  //           );
                                  //           var jasondata = jsonDecode(data.body);
                                  //
                                  //           String status = jasondata['status'].toString();
                                  //
                                  //           if (status == "ok") {
                                  //             ScaffoldMessenger.of(context).showSnackBar(
                                  //               SnackBar(content: Text("liked...."),
                                  //                 duration: Duration(seconds: 4),
                                  //               ),
                                  //             );
                                  //
                                  //
                                  //           }
                                  //           else {
                                  //             // Show an error message for invalid username or password
                                  //             showDialog(
                                  //               context: context,
                                  //               builder: (context) {
                                  //                 return AlertDialog(
                                  //                   title: Text(''),
                                  //                   content: Text(
                                  //                       'error'),
                                  //                   actions: [
                                  //                     TextButton(
                                  //                       onPressed: () {
                                  //                         Navigator.of(context).pop();
                                  //                       },
                                  //                       child: Text('OK'),
                                  //                     ),
                                  //                   ],
                                  //                 );
                                  //               },
                                  //             );
                                  //           }
                                  //         }
                                  //         catch(e)
                                  //         {
                                  //           print(e);
                                  //         }
                                  //
                                  //
                                  //         // Clear the input fields
                                  //
                                  //
                                  //
                                  //     });
                                  //   },
                                  //   icon: const Icon(
                                  //       Icons.thumb_up_alt_outlined,
                                  //       color: Colors.indigo),
                                  //   label: Text(
                                  //     "Like ",
                                  //        // "($likeCount)"
                                  //     // Display the like count
                                  //     style: const TextStyle(
                                  //         color: Colors.indigo),
                                  //   ),
                                  // ),
                                  // Comment Button
                                  TextButton.icon(
                                    onPressed: () async {
                                      final sh = await SharedPreferences
                                          .getInstance();
                                      sh.setString("postid", id_[index]);

                                      Fluttertoast.showToast(
                                          msg: "----" + id_[index].toString());
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              AddCommentPage(),
                                        ),
                                      );
                                    },
                                    icon: const Icon(Icons.comment_outlined,
                                        color: Colors.indigo),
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

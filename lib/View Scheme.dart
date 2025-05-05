import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:untitled_farmer/Farmer%20Scheme%20View%20Detail.dart';
import 'package:url_launcher/url_launcher.dart';

class SchemePage extends StatefulWidget {
  const SchemePage({super.key});

  @override
  State<SchemePage> createState() => _SchemePageState();
}

class _SchemePageState extends State<SchemePage> {
  _SchemePageState() {
    view_data();
  }


  List<String> id_ = <String>[];
  List<String> name_ = <String>[];
  List<String> title_ = <String>[];
  List<String> image_ = <String>[];
  List<String> link_ = <String>[];

  void view_data() async {
    List<String> id = <String>[];
    List<String> name = <String>[];
    List<String> title = <String>[];
    List<String> image = <String>[];
    List<String> link = <String>[];

    try {
      final pref = await SharedPreferences.getInstance();
      String ip = pref.getString("url").toString();
      String url = ip + "app_view_scheme";
      var data = await http.post(Uri.parse(url),body: {"place": pref.getString("far_place")});

      var jsondata = json.decode(data.body);
      String status = jsondata['status'];
      var arr = jsondata["data"];

      for (int i = 0; i < arr.length; i++) {
        id.add(arr[i]['_id'].toString());
        name.add(arr[i]['name'].toString());
        title.add(arr[i]['title'].toString());
        link.add(arr[i]['link'].toString());
        image.add(pref.getString("imurl").toString() + arr[i]['image'].toString());
      }
      setState(() {
        id_ = id;
        name_ = name;
        title_ = title;
        image_ = image;
        link_ = link;
      });
    } catch (e) {
      print("Error ------------------- " + e.toString());
    }
  }

  Future<void> _launchURL(String url) async {
    try {
      if (!url.startsWith("http")) {
        url = "https://$url"; // Ensure it has a valid schema
      }

      Uri uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        Fluttertoast.showToast(msg: "Could not open the link: $url");
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Error opening URL: $e");
    }
  }
  void _showMessageOverlay() {
    OverlayEntry overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: kToolbarHeight + 10, // Position below the AppBar
        right: 60, // Position near the YouTube icon
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black87,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              "Click here to watch how to apply for a scheme",
              style: TextStyle(color: Colors.white, fontSize: 14),
            ),
          ),
        ),
      ),
    );

    // Insert into overlay
    Overlay.of(context).insert(overlayEntry);

    // Remove after 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      overlayEntry.remove();
    });
  }


  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showMessageOverlay(); // Show message when page loads
    });
  }
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "SCHEMES",
          style: TextStyle(
            fontSize: 24,
            fontFamily: 'Helvetica',
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF9ABD6A),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.video_library, color: Colors.white),
            onPressed: () {
              _launchURL("https://youtu.be/DR3eZviyFnE?si=xEBzwZQ29cw4wk0i");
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
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: InkWell(
                    onTap: () {
                      Fluttertoast.showToast(msg: 'Tapped on ${name_[index]}');
                    },
                    child: Card(
                      elevation: 6,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.0),
                      ),
                      color: Colors.white,
                      shadowColor: Colors.black38,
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
                                print("Error loading image: ${image_[index]}");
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
                                  name_[index],
                                  style: const TextStyle(
                                    fontSize: 20.0,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.indigoAccent,
                                  ),
                                ),
                                const SizedBox(height: 8.0),
                                Text(
                                  title_[index],
                                  style: const TextStyle(
                                    fontSize: 16.0,
                                    color: Colors.black87,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 8.0),

                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child:   ElevatedButton(
                                        onPressed: () async {
                                          final sh = await SharedPreferences.getInstance();
                                          sh.setString("schemeid", id_[index]);

                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) => SchemeDetailViewPage(),
                                            ),
                                          );
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.indigo,
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(12.0),
                                          ),
                                        ),
                                        child: const Text("View More"),
                                      ),
                                    ),

                                    const SizedBox(width: 16), // Spacing between buttons

                                    Expanded(
                                      child: ElevatedButton(
                                        onPressed: () => _launchURL(link_[index]),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.blue,
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(12.0),
                                          ),
                                        ),
                                        child: const Text(
                                          "Apply Now",
                                          style: TextStyle(fontSize: 16),
                                        ),
                                      ),
                                    ),
                                  ],
                                )

                              ],
                            ),
                          ),
                        ],
                      ),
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

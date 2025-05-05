import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class SchemeDetailViewPage extends StatefulWidget {
  const SchemeDetailViewPage({super.key});

  @override
  State<SchemeDetailViewPage> createState() => _SchemeDetailViewPageState();
}

class _SchemeDetailViewPageState extends State<SchemeDetailViewPage> {
  _SchemeDetailViewPageState() {
    view_data();
  }

  List<String> id_ = [];
  List<String> name_ = [];
  List<String> title_ = [];
  List<String> description_ = [];
  List<String> eligibilty_ = [];
  List<String> image_ = [];
  List<String> link_ = [];

  void view_data() async {
    List<String> id = [];
    List<String> name = [];
    List<String> title = [];
    List<String> description = [];
    List<String> eligibilty = [];
    List<String> image = [];
    List<String> link = [];

    try {
      final pref = await SharedPreferences.getInstance();
      String ip = pref.getString("url").toString();
      String url = ip+"app_view_scheme_detail";
      var data = await http.post(Uri.parse(url), body: {
        "schemeid": pref.getString("schemeid").toString()
      });

      var jsondata = json.decode(data.body);
      var arr = jsondata["data"];

      for (var item in arr) {
        id.add(item['id'].toString());
        name.add(item['name'].toString());
        title.add(item['title'].toString());
        description.add(item['description'].toString());
        eligibilty.add(item['eligibilty'].toString());
        link.add(item['link'].toString());
        image.add("${pref.getString("imurl")}${item['image']}");
      }

      setState(() {
        id_ = id;
        name_ = name;
        title_ = title;
        description_ = description;
        eligibilty_ = eligibilty;
        image_ = image;
        link_ = link;
      });
    } catch (e) {
      print("Error: $e");
    }
  }

  Future<void> _launchURL(String url) async {
    try {
      if (!url.startsWith("http")) {
        url = "https://$url";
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF7E3), // Light background

      appBar: AppBar(
        title: const Text("Scheme Details" ,style: TextStyle(
          fontSize: 24,
          fontFamily: 'Helvetica', // Uses custom font
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),),
        centerTitle: true,
        backgroundColor: const Color(0xFF9ABD6A),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: id_.map((id) {
            int index = id_.indexOf(id);
            return Padding(
              padding: const EdgeInsets.all(12.0),
              child: Card(
                elevation: 6,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.0),
                ),
                color: Colors.white,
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
                        width: double.infinity,
                        height: 250,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            height: 250,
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
                              fontSize: 22.0,
                              fontWeight: FontWeight.bold,
                              color: Colors.indigoAccent,
                            ),
                          ),
                          const SizedBox(height: 8.0),
                          Text(
                            title_[index],
                            style: const TextStyle(
                              fontSize: 18.0,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8.0),
                          Text(
                            description_[index],
                            style: const TextStyle(
                              fontSize: 16.0,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 12.0),
                          Row(
                            children: [
                              const Icon(
                                Icons.verified_user,
                                color: Colors.green,
                                size: 20.0,
                              ),
                              const SizedBox(width: 8.0),
                              Expanded(
                                child: Text(
                                  "Eligibility: ${eligibilty_[index]}",
                                  style: const TextStyle(
                                    fontSize: 16.0,
                                    color: Colors.green,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16.0),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center, // Center the button
                            children: [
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
                          ),

                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

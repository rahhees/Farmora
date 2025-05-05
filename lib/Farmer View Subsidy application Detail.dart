import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:untitled_farmer/Farmer%20Update%20Subsidy%20Application.dart';

class ViewSubsidyApplicationDetailPage extends StatefulWidget {
  const ViewSubsidyApplicationDetailPage({super.key});

  @override
  State<ViewSubsidyApplicationDetailPage> createState() => _ViewSubsidyApplicationDetailPageState();
}

class _ViewSubsidyApplicationDetailPageState extends State<ViewSubsidyApplicationDetailPage> {
  List<Map<String, String>> applications = [];

  @override
  void initState() {
    super.initState();
    viewData();
  }

  List<String> id_ = <String>[];
  List<String> name_ = <String>[];
  List<String> gender_ = <String>[];
  List<String> phone_ = <String>[];
  List<String> place_ = <String>[];
  List<String> post_ = <String>[];
  List<String> pin_ = <String>[];
  List<String> adharno_ = <String>[];
  List<String> image_ = <String>[];
  List<String> dob_ = <String>[];
  List<String> lrimage_ = <String>[];
  List<String> farmercategory_ = <String>[];
  List<String> farmertype_ = <String>[];
  List<String> date_ = <String>[];
  List<String> applicationstatus_ = <String>[];
  List<String> accname_ = <String>[];
  List<String> ifsccode_ = <String>[];
  List<String> bankname_ = <String>[];
  List<String> accountno_ = <String>[];
  List<String> passbookimage_ = <String>[];
  List<String> subsidyamount_ = <String>[];

  void viewData() async {
    List<String> id = [];
    List<String> name = [];
    List<String> gender = [];
    List<String> phone = [];
    List<String> place = [];
    List<String> post = [];
    List<String> pin = [];
    List<String> adharno = [];
    List<String> image = [];
    List<String> dob = [];
    List<String> lrimage = [];
    List<String> farmercategory = [];
    List<String> farmertype = [];
    List<String> date = [];
    List<String> applicationstatus = [];
    List<String> accname = [];
    List<String> accountno = [];
    List<String> ifsccode = [];
    List<String> bankname = [];
    List<String> passbookimage = [];
    List<String> subsidyamount = [];

    try {
      final pref = await SharedPreferences.getInstance();
      String baseUrl = pref.getString("url") ?? "";

      if (!baseUrl.endsWith("/")) {
        baseUrl += "/";
      }

      String url = baseUrl + "farmer_view_subsidy_application_detailview";
      var response = await http.post(
        Uri.parse(url),
        body: {"sid": pref.getString("sid").toString()},
      );

      var jsondata = json.decode(response.body);
      String status = jsondata['status'];

      if (status == "success") {
        var arr = jsondata["data"];

        for (var item in arr) {
          id.add(item['id'].toString());
          name.add(item['name'].toString());
          gender.add(item['gender'].toString());
          phone.add(item['phone'].toString());
          place.add(item['place'].toString());
          post.add(item['post'].toString());
          pin.add(item['pin'].toString());
          adharno.add(item['adharno'].toString());
          dob.add(item['dob'].toString());
          farmercategory.add(item['farmcategory']?.toString() ?? "Not Provided");
          farmertype.add(item['farmtype']?.toString() ?? "Not Provided");
          date.add(item['date'].toString());
          applicationstatus.add(item['applicationstatus'].toString());
          accname.add(item['accname'].toString());
          ifsccode.add(item['ifsccode'].toString());
          bankname.add(item['bankname'].toString());
          accountno.add(item['accountno'].toString());
          subsidyamount.add(item['subsidyamount'].toString());

          // ✅ Fix Image URLs
          image.add((baseUrl + item['image'].toString()).replaceAll("//", "/").replaceFirst(":/", "://"));
          lrimage.add((baseUrl + item['lrimage'].toString()).replaceAll("//", "/").replaceFirst(":/", "://"));
          passbookimage.add((baseUrl + item['passbookimage'].toString()).replaceAll("//", "/").replaceFirst(":/", "://"));
          print("🖼️ Image URL: ${baseUrl + item['image'].toString()}");

        }

        setState(() {
          id_ = id;
          name_ = name;
          gender_ = gender;
          phone_ = phone;
          place_ = place;
          post_ = post;
          pin_ = pin;
          adharno_ = adharno;
          image_ = image;
          dob_ = dob;
          lrimage_ = lrimage;
          farmercategory_ = farmercategory;
          farmertype_ = farmertype;
          date_ = date;
          applicationstatus_ = applicationstatus;
          accname_ = accname;
          ifsccode_ = ifsccode;
          bankname_ = bankname;
          accountno_ = accountno;
          passbookimage_ = passbookimage;
          subsidyamount_ = subsidyamount;

          // ✅ Create applications list
          applications = List.generate(id.length, (index) => {
            "id": id[index],
            "name": name[index],
            "gender": gender[index],
            "phone": phone[index],
            "place": place[index],
            "post": post[index],
            "pin": pin[index],
            "adharno": adharno[index],
            "image": image[index], // ✅ Updated Image URL
            "dob": dob[index],
            "lrimage": lrimage[index], // ✅ Updated Image URL
            "farmercategory": farmercategory[index],
            "farmertype": farmertype[index],
            "date": date[index],
            "applicationstatus": applicationstatus[index],
            "accname": accname[index],
            "ifsccode": ifsccode[index],
            "bankname": bankname[index],
            "accountno": accountno[index],
            "passbookimage": passbookimage[index], // ✅ Updated Image URL
            "subsidyamount": subsidyamount[index],
          });
        });

        print("✅ Data Loaded Successfully");
      } else {
        print("⚠️ No Data Found");
      }
    } catch (e) {
      print("❌ Error Fetching Data: $e");
    }
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF7E3), // Light background
      appBar: AppBar(
        title: const Text("Subsidy Applications",style: TextStyle(
          fontSize: 24,
          fontFamily: 'Helvetica', // Uses custom font
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),),
        centerTitle: true,
        backgroundColor: const Color(0xFF9ABD6A),
      ),
      body: applications.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
        itemCount: applications.length,
        itemBuilder: (context, index) {
          var app = applications[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: CircleAvatar(
                      backgroundImage: NetworkImage(app["image"]!),
                      radius: 50,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text("Name: ${app["name"]}", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text("Gender: ${app["gender"]}"),
                  Text("Phone: ${app["phone"]}"),
                  Text("Place: ${app["place"]}"),
                  Text("Post: ${app["post"]}"),
                  Text("PIN: ${app["pin"]}"),
                  Text("Aadhaar No: ${app["adharno"]}"),
                  Text("Date of Birth: ${app["dob"]}"),
                  Text("Farmer Category: ${app["farmercategory"]}"),
                  Text("Farmer Type: ${app["farmertype"]}"),
                  Text("Application Date: ${app["date"]}"),
                  Text("Status: ${app["applicationstatus"]}", style: TextStyle(
                    color: app["applicationstatus"] == "Approved" ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold,
                  )),
                  const SizedBox(height: 16),
                  const Text("Bank Details", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  Text("Account Name: ${app["accname"]}"),
                  Text("Account No: ${app["accountno"]}"),
                  Text("IFSC Code: ${app["ifsccode"]}"),
                  Text("Bank Name: ${app["bankname"]}"),
                  const SizedBox(height: 16),
                  const Text("Subsidy Details", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  Text("Subsidy Amount: ₹${app["subsidyamount"]}"),
                  const SizedBox(height: 16),
                  const Text("Documents", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  Image.network(
                    app["lrimage"]!,
                    height: 100,
                    width: 100,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(Icons.error, color: Colors.red); // Display an error icon
                    },
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return CircularProgressIndicator(); // Show a loader while loading
                    },
                  ),
                  Image.network(
                    app["passbookimage"]!,
                    height: 100,
                    width: 100,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(Icons.error, color: Colors.red); // Display an error icon
                    },
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return CircularProgressIndicator(); // Show a loader while loading
                    },
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: ElevatedButton(
                      onPressed: () async {
                        SharedPreferences sh = await SharedPreferences.getInstance();
                        sh.setString('suid', id_[index]);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => UpdateSubsidyApplication()
                          ),
                        );
                      },
                      child: const Text("Update Application"),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

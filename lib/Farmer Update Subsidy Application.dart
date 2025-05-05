import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:untitled_farmer/Farmer%20View%20Subsidy%20application%20Detail.dart';

class UpdateSubsidyApplication extends StatefulWidget {
  const UpdateSubsidyApplication({super.key});

  @override
  State<UpdateSubsidyApplication> createState() => _UpdateSubsidyApplicationState();
}

class _UpdateSubsidyApplicationState extends State<UpdateSubsidyApplication> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController fnameController = TextEditingController();
  final TextEditingController placeController = TextEditingController();
  final TextEditingController adharnoController = TextEditingController();
  final TextEditingController postController = TextEditingController();
  final TextEditingController pinController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController dobController = TextEditingController();
  final TextEditingController accnameController = TextEditingController();
  final TextEditingController ifscController = TextEditingController();
  final TextEditingController banknameController = TextEditingController();
  final TextEditingController accnoController = TextEditingController();

  XFile? _image;
  XFile? _lrimage;
  XFile? _passbookImage;

  String selectedGender = 'Male';
  String? selectfarmertype;
  String? selectfarmercategory;

  List<String> farmerTypes = ['Small', 'Medium', 'Large'];
  List<String> farmerCategories = ['General', 'SC', 'ST', 'OBC'];

  @override
  void initState() {
    super.initState();
    _fetchProfileData();
  }
  Future<void> _fetchProfileData() async {
    try {
      final pref = await SharedPreferences.getInstance();
      String ip = pref.getString("url") ?? "";
      String? sid = pref.getString("sid");

      if (sid == null || sid.isEmpty) return;

      String url = ip+"view_one_subsidy_info"; // Ensure proper URL formatting
      var response = await http.post(Uri.parse(url), body: {"sid": sid});

      if (response.statusCode == 200) {
        var jsonData = json.decode(response.body);

        if (jsonData['status'] == "success" && jsonData.containsKey('data')) {
          var data = jsonData['data'];

          setState(() {
            fnameController.text = data['name'] ?? "";
            placeController.text = data['place'] ?? "";
            postController.text = data['post'] ?? "";
            pinController.text = data['pin']?.toString() ?? "";
            phoneController.text = data['phone']?.toString() ?? "";
            adharnoController.text = data['adharno'] ?? "";
            selectedGender = data['gender'] ?? 'Male';
            dobController.text = data['dob'] ?? "";

            selectfarmertype = farmerTypes.contains(data['farmtype'])
                ? data['farmtype']
                : farmerTypes.first;
            selectfarmercategory = farmerCategories.contains(data['farmcategory'])
                ? data['farmcategory']
                : farmerCategories.first;

            accnameController.text = data['accname'] ?? "";
            ifscController.text = data['ifsccode'] ?? "";
            banknameController.text = data['bankname'] ?? "";
            accnoController.text = data['accountno'] ?? "";
          });
        }
      } else {
        print("Error: ${response.statusCode}");
      }
    } catch (e) {
      print("Error fetching profile data: $e");
    }
  }



  Future<void> _pickImage(String imageType) async {
    final image = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        if (imageType == "profile") {
          _image = image;
        } else if (imageType == "landReceipt") {
          _lrimage = image;
        } else if (imageType == "passbook") {
          _passbookImage = image;
        }
      });
    }
  }

  Future<void> _selectDOB() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (pickedDate != null) {
      setState(() {
        dobController.text = pickedDate.toLocal().toString().split(' ')[0];
      });
    }
  }

  Future<void> Updatesubsidy() async {
    if (!_formKey.currentState!.validate()) return;

    // Debug line
    final sh = await SharedPreferences.getInstance();
    String? sid = sh.getString("sid");

    if (sid == null || sid.isEmpty) {
      print("Error: sid is null or empty!");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error: No ID found')),
      );
      return;
    }

    String? baseUrl = sh.getString("url");
    if (baseUrl == null || baseUrl.isEmpty) {
      print("Error: API URL is not set!");
      return;
    }

    String url = baseUrl+"Update_subsidy_application";
    print("API URL: $url");
    print("Sending ID: $sid");

    var request = http.MultipartRequest('POST', Uri.parse(url));

    if (_image != null) {
      request.files.add(await http.MultipartFile.fromPath('image', _image!.path));
    }
    if (_lrimage != null) {
      request.files.add(await http.MultipartFile.fromPath('lrimage', _lrimage!.path));
    }
    if (_passbookImage?.path != null) {
      request.files.add(await http.MultipartFile.fromPath('passbookimage', _passbookImage!.path));
    }

    request.fields.addAll({
      'sid': sid, // Ensure 'sid' is included in the request
      'name': fnameController.text,
      'post': postController.text,
      'place': placeController.text,
      'pin': pinController.text,
      'phone': phoneController.text,
      'adharno': adharnoController.text,
      'gender': selectedGender,
      'dob': dobController.text,
      'farmertype': selectfarmertype ?? "",
      'farmercategory': selectfarmercategory ?? "",
      'accname': accnameController.text,
      'ifsccode': ifscController.text,
      'bankname': banknameController.text,
      'accountno': accnoController.text,
    });

    try {
      var response = await request.send();
      var responseBody = await response.stream.bytesToString();
      print("Server Response: $responseBody");

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Updated Successfully')),
        );
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ViewSubsidyApplicationDetailPage(),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Update Failed. Try Again!')),
        );
      }
    } catch (e) {
      print("Error sending request: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Network Error! Please try again.')),
      );
    }
  }


  Widget _buildTextField(TextEditingController controller, String label, {bool isNumeric = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextFormField(
        controller: controller,
        keyboardType: isNumeric ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter $label';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildDropdown(String label, String? value, List<String> items, ValueChanged<String?> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(),
        ),
        onChanged: onChanged,
        items: items.map((type) {
          return DropdownMenuItem(
            value: type,
            child: Text(type),
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF7E3), // Light background

      appBar: AppBar(title: const Text("Update Subsidy Application" ,style: TextStyle(
        fontSize: 24,
        fontFamily: 'Helvetica', // Uses custom font
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),),backgroundColor: const Color(0xFF9ABD6A), ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTextField(fnameController, "Full Name"),
              _buildTextField(placeController, "Place"),
              _buildTextField(postController, "Post"),
              _buildTextField(pinController, "Pin Code", isNumeric: true),
              _buildTextField(phoneController, "Phone Number", isNumeric: true),
              _buildTextField(adharnoController, "Aadhar Number", isNumeric: true),

              _buildDropdown("Farmer Type", selectfarmertype, farmerTypes, (val) {
                setState(() => selectfarmertype = val);
              }),
              _buildDropdown("Farmer Category", selectfarmercategory, farmerCategories, (val) {
                setState(() => selectfarmercategory = val);
              }),

              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Bank Details",
                  style: Theme.of(context).textTheme.headline6,
                ),
              ),
              _buildTextField(accnameController, "Account Holder Name"),
              _buildTextField(banknameController, "Bank Name"),
              _buildTextField(ifscController, "IFSC Code"),
              _buildTextField(accnoController, "Account Number", isNumeric: true),

              const SizedBox(height: 16.0),
              ElevatedButton(onPressed: () => _pickImage("profile"), child: const Text("Upload Profile Image")),
              ElevatedButton(onPressed: () => _pickImage("landReceipt"), child: const Text("Upload Land Receipt Image")),
              ElevatedButton(onPressed: () => _pickImage("passbook"), child: const Text("Upload Passbook Image")),

              ElevatedButton(onPressed: _selectDOB, child: Text(dobController.text.isEmpty ? "Select DOB" : dobController.text)),
              ElevatedButton(onPressed: Updatesubsidy, child: const Text("Submit")),
            ],
          ),
        ),
      ),
    );
  }
}

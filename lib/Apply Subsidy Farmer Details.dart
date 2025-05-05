import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'Apply Subsidy Add Bank Details.dart';
import 'login.dart';

class AddSubsidyFarmerDetails extends StatefulWidget {
  const AddSubsidyFarmerDetails({super.key});

  @override
  State<AddSubsidyFarmerDetails> createState() => _AddSubsidyFarmerDetailsState();
}

class _AddSubsidyFarmerDetailsState extends State<AddSubsidyFarmerDetails> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController fnameController = TextEditingController();
  final TextEditingController placeController = TextEditingController();
  final TextEditingController adharnoController = TextEditingController();
  final TextEditingController postController = TextEditingController();
  final TextEditingController pinController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController dobController = TextEditingController();

  XFile? _image;
  XFile? _lrimage;
  String selectedGender = 'Male';
  String? selectfarmertype;
  String? selectfarmercategory;

  @override
  void initState() {
    super.initState();
    _fetchProfileData();
  }

  Future<void> _fetchProfileData() async {
    try {
      final pref = await SharedPreferences.getInstance();
      String ip = pref.getString("url") ?? "";
      String? lid = pref.getString("lid");

      if (lid == null || lid.isEmpty) {
        print("Error: LID is missing in SharedPreferences!");
        return;
      }

      String url = ip+"view_one_farmer_profile_info";
      var response = await http.post(
        Uri.parse(url),
        body: {"lid": lid},
      );

      var jsonData = json.decode(response.body);

      if (jsonData['status'] == "success") {
        var data = jsonData['data'];
        setState(() {
          fnameController.text = data['name'].toString();
          placeController.text = data['place'].toString();
          postController.text = data['post'].toString();
          pinController.text = data['pin'].toString();
          phoneController.text = data['phone'].toString();
          adharnoController.text = data['adharno'].toString();
          selectedGender = data['gender'] ?? 'Male';
        });
      } else {
        print("Error: ${jsonData['message']}");
      }
    } catch (e) {
      print("Error fetching profile data: $e");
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
        dobController.text = "${pickedDate.toLocal()}".split(' ')[0];
      });
    }
  }

  Future<void> _pickImage(bool isLandReceipt) async {
    final image = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        if (isLandReceipt) {
          _lrimage = image;
        } else {
          _image = image;
        }
      });
    }
  }

  Future<void> Addsubsidy() async {
    if (!_formKey.currentState!.validate()) return;

    final sh = await SharedPreferences.getInstance();
    String url = sh.getString("url").toString() + 'Add_subsidy_farmer_details';

    print("Submitting Form...");
    print("Name: ${fnameController.text}");
    print("DOB: ${dobController.text}");
    print("Farmer Type: $selectfarmertype");
    print("Farmer Category: $selectfarmercategory");

    var request = http.MultipartRequest('POST', Uri.parse(url));

    request.fields['fid'] = sh.getString("fid").toString();
    request.fields['mid'] = sh.getString("mid").toString();
    request.fields['oid'] = sh.getString("oid").toString();
    request.fields['moamount'] = sh.getString("moamount").toString();

    if (_image != null) {
      request.files.add(await http.MultipartFile.fromPath('image', _image!.path));
    }
    if (_lrimage != null) {
      request.files.add(await http.MultipartFile.fromPath('lrimage', _lrimage!.path));
    }

    request.fields.addAll({
      'name': fnameController.text,
      'post': postController.text,
      'place': placeController.text,
      'pin': pinController.text,
      'phone': phoneController.text,
      'adharno': adharnoController.text,
      'gender': selectedGender,
      'dob': dobController.text,  // Ensure this is not empty
      'farmertype': selectfarmertype ?? "",  // Ensure this is not null
      'farmercategory': selectfarmercategory ?? "",  // Ensure this is not null
    });

    var response = await request.send();
    var responseBody = await response.stream.bytesToString();
    print("Server Response: $responseBody");

    if (response.statusCode == 200) {


      var jsonResponse = jsonDecode(responseBody); // Parse JSON response
      String id =jsonResponse['id'];
      sh.setString("sid", id);
        ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Added Successfully')),
      );
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const AddSubsidyFarmerBankDetails()));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Added Failed. Try Again!')),
      );
    }
  }


  Widget _buildTextField(TextEditingController controller, String label,
      {bool isNumeric = false, bool isEmail = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        keyboardType: isNumeric ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) return 'Please enter $label';
          if (isEmail && !RegExp(r'^[\w-]+@[a-zA-Z_]+?\.[a-zA-Z]{2,3}\$').hasMatch(value)) {
            return 'Enter a valid email';
          }
          if (isNumeric && !RegExp(r'^[0-9]+\$').hasMatch(value)) {
            return 'Only numbers allowed';
          }
          return null;
        },
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF7E3),
      appBar: AppBar(title: const Text("Apply Subsidy",style: TextStyle(
        fontSize: 24,
        fontFamily: 'Helvetica', // Uses custom font
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),),backgroundColor: const Color(0xFF9ABD6A)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildTextField(fnameController, "Full Name"),
              _buildTextField(placeController, "Place"),
              _buildTextField(postController, "Post"),
              _buildTextField(pinController, "Pin Code"),
              _buildTextField(phoneController, "Phone Number"),
              _buildTextField(adharnoController, "Aadhar Number"),
              TextFormField(
                controller: dobController,
                decoration: const InputDecoration(
                  labelText: "Date of Birth",
                  border: OutlineInputBorder(),
                ),
                readOnly: true,
                onTap: _selectDOB,
              ),
              DropdownButtonFormField<String>(
                value: selectedGender,
                decoration: const InputDecoration(labelText: 'Gender', border: OutlineInputBorder()),
                items: ['Male', 'Female', 'Other']
                    .map((gender) => DropdownMenuItem(value: gender, child: Text(gender)))
                    .toList(),
                onChanged: (value) => setState(() => selectedGender = value!),
              ),
              DropdownButtonFormField<String>(
                value: selectfarmertype,
                decoration: const InputDecoration(labelText: 'Farmer Type', border: OutlineInputBorder()),
                items: ['Small', 'Medium', 'Large']
                    .map((type) => DropdownMenuItem(value: type, child: Text(type)))
                    .toList(),
                onChanged: (value) => setState(() => selectfarmertype = value),
                hint: const Text("Select Type"),
              ),
              DropdownButtonFormField<String>(
                value: selectfarmercategory,
                decoration: const InputDecoration(labelText: 'Farmer Category', border: OutlineInputBorder()),
                items: ['General', 'SC', 'ST', 'OBC']
                    .map((category) => DropdownMenuItem(value: category, child: Text(category)))
                    .toList(),
                onChanged: (value) => setState(() => selectfarmercategory = value),
                hint: const Text("Select Category"),
              ),
              const SizedBox(height: 16.0),
              Text(
                "Profile Image",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              _image == null
                  ? ElevatedButton(
                onPressed: () => _pickImage(false),
                child: const Text("Select Profile Image"),
              )
                  : Image.file(
                File(_image!.path), // Correct usage
                height: 100, // Named parameter for height
              ),
              const SizedBox(height: 16.0),
              Text(
                "Land Receipt Image",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              _lrimage == null
                  ? ElevatedButton(
                onPressed: () => _pickImage(true),
                child: const Text("Select Land Receipt Image"),
              )
                  : Image.file(
                File(_lrimage!.path), // Correct usage
                height: 100, // Named parameter for height
              ),
              const SizedBox(height: 16.0),
              ElevatedButton(
                onPressed: Addsubsidy,
                child: const Text("Next Page"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

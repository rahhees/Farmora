import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:untitled_farmer/home.dart';
import 'login.dart';

class FarmerUpdateProfile extends StatefulWidget {
  const FarmerUpdateProfile({super.key});

  @override
  State<FarmerUpdateProfile> createState() => _FarmerUpdateProfileState();
}

class _FarmerUpdateProfileState extends State<FarmerUpdateProfile> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController fnameController = TextEditingController();
  final TextEditingController adharnoController = TextEditingController();
  final TextEditingController postController = TextEditingController();
  final TextEditingController pinController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  XFile? _image;
  String? selectedGender;
  String? selectedPlace;

  final List<String> places = [
    'Edayur',
    'Edarikode',
    'Kottakkal',
    'Kuttippuram',
    'Oorakam',
    'Othukkungal',
    'Parappur',
    'Thennala',
    'Tirur',
    'Valanjery'
  ];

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

      String url = ip + "view_one_farmer_profile_info";
      var response = await http.post(
        Uri.parse(url),
        body: {"lid": lid},
      );

      print("Response: ${response.body}"); // Debugging

      var jsonData = json.decode(response.body);

      if (jsonData['status'] == "success") {
        var data = jsonData['data']; // Extracting the 'data' object

        setState(() {
          fnameController.text = data['name'].toString();
          selectedPlace = data['place'].toString();
          postController.text = data['post'].toString();
          pinController.text = data['pin'].toString();
          phoneController.text = data['phone'].toString();
          adharnoController.text = data['adharno'].toString();
          selectedGender = data['gender'] ?? 'Male';

          // Extracting username & password from nested 'LOGIN_id'
          usernameController.text = data['LOGIN_id']['username'].toString();
          passwordController.text = data['LOGIN_id']['password'].toString();
        });
      } else {
        print("Error: ${jsonData['message']}");
      }
    } catch (e) {
      print("Error fetching profile data: $e");
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    final image = await ImagePicker().pickImage(source: source);
    if (image != null) {
      setState(() {
        _image = image;
      });
    }
  }

  Future<void> _updateProfile() async {
    if (!_formKey.currentState!.validate()) return;
    if (selectedGender == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a gender')),
      );
      return;
    }
    if (selectedPlace == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a place')),
      );
      return;
    }

    try {
      final pref = await SharedPreferences.getInstance();
      String ip = pref.getString("url") ?? "";
      String? lid = pref.getString("lid");

      if (lid == null || lid.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Error: Missing Login ID!")),
        );
        return;
      }

      String url = ip + "update_farmer_profile";
      print("Request URL: $url");

      var request = http.MultipartRequest('POST', Uri.parse(url));

      if (_image != null) {
        request.files.add(await http.MultipartFile.fromPath('image', _image!.path));
      }

      request.fields.addAll({
        'lid': lid,
        'name': fnameController.text,
        'post': postController.text,
        'place': selectedPlace!,
        'pin': pinController.text,
        'phone': phoneController.text,
        'adharno': adharnoController.text,
        'username': usernameController.text,
        'password': passwordController.text,
        'gender': selectedGender!,

      });

      var response = await request.send();
      var responseBody = await response.stream.bytesToString();
      print("Response: $responseBody");

      try {
        Map<String, dynamic> responseData = json.decode(responseBody);

        if (response.statusCode == 200 && responseData['status'] == "success") {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(responseData['message'] ?? 'Profile Updated Successfully')),
          );
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => HomePage()),
          );
        } else {
          String errorMessage = responseData['message'] ?? 'Update Failed. Try Again!';
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(errorMessage)),
          );
        }
      } catch (e) {
        print("Error parsing response: $e");
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Unexpected response format. Try again.")),
        );
      }
    } catch (e) {
      print("Error updating profile: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("An error occurred. Please try again.")),
      );
    }
  }
  Widget _buildTextField(TextEditingController controller, String label,
      {bool isNumeric = false, bool isPassword = false, bool isEmail = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        obscureText: isPassword,
        keyboardType: isNumeric ? TextInputType.number : (isEmail ? TextInputType.emailAddress : TextInputType.text),
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) return 'Please enter $label';
          if (isEmail && !RegExp(r'^[\w-]+@[a-zA-Z_]+?\.[a-zA-Z]{2,3}$').hasMatch(value)) {
            return 'Enter a valid email';
          }
          if (isNumeric && !RegExp(r'^[0-9]+$').hasMatch(value)) {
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
      backgroundColor: const Color(0xFFFDF7E3), // Light background

      appBar: AppBar(title: const Text("Update Profile" ,style: TextStyle(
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
            children: [
              GestureDetector(
                onTap: () => _pickImage(ImageSource.gallery),
                child: CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.grey[200],
                  backgroundImage: _image != null ? FileImage(File(_image!.path)) : null,
                  child: _image == null ? const Icon(Icons.camera_alt, size: 30) : null,
                ),
              ),
              const SizedBox(height: 10),
              _buildTextField(fnameController, "Full Name"),
              DropdownButtonFormField<String>(
                value: selectedPlace,
                decoration: const InputDecoration(labelText: 'Panjayath', border: OutlineInputBorder()),
                items: places.map((place) {
                  return DropdownMenuItem(value: place, child: Text(place));
                }).toList(),
                onChanged: (value) => setState(() => selectedPlace = value),
                validator: (value) => value == null ? 'Please select a place' : null,
              ),
              const SizedBox(height: 10),
              _buildTextField(postController, "Post"),
              _buildTextField(pinController, "Pin Code", isNumeric: true),
              _buildTextField(phoneController, "Phone Number", isNumeric: true),
              _buildTextField(adharnoController, "Aadhar Number", isNumeric: true),
              _buildTextField(usernameController, "User Name(Email)", isEmail: true),
              _buildTextField(passwordController, "Password", isPassword: true),
              DropdownButtonFormField<String>(
                value: selectedGender,
                decoration: const InputDecoration(labelText: 'Gender', border: OutlineInputBorder()),
                items: ['Male', 'Female', 'Other'].map((gender) {
                  return DropdownMenuItem(value: gender, child: Text(gender));
                }).toList(),
                onChanged: (value) => setState(() => selectedGender = value!),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _updateProfile,
                child: const Text("Update Profile"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

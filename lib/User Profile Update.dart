import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:untitled_farmer/User%20Profile.dart';
import 'login.dart';

class UserUpdateProfile extends StatefulWidget {
  const UserUpdateProfile({super.key});

  @override
  State<UserUpdateProfile> createState() => _UserUpdateProfileState();
}

class _UserUpdateProfileState extends State<UserUpdateProfile> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController placeController = TextEditingController();
  final TextEditingController postController = TextEditingController();
  final TextEditingController pinController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  XFile? _image;
  String selectedGender = 'Male'; // Default value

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

      String url = ip+"view_one_user_profile_info";
      var response = await http.post(
        Uri.parse(url),
        body: {"lid": lid},
      );

      print("Response: \${response.body}"); // Debugging

      var jsonData = json.decode(response.body);

      if (jsonData['status'] == "success") {
        var data = jsonData['data'];

        setState(() {
          nameController.text = data['name'].toString();
          placeController.text = data['place'].toString();
          postController.text = data['post'].toString();
          pinController.text = data['pin'].toString();
          phoneController.text = data['phone'].toString();
          selectedGender = data['gender'] ?? 'Male';
          usernameController.text = data['LOGIN_id']['username'].toString();
          passwordController.text = data['LOGIN_id']['password'].toString();
        });
      } else {
        print("Error: \${jsonData['message']}");
      }
    } catch (e) {
      print("Error fetching profile data: \$e");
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

    final pref = await SharedPreferences.getInstance();
    String ip = pref.getString("url") ?? "";
    String url = ip + "update_user_profile";
    String? lid = pref.getString("lid");

    if (lid == null || lid.isEmpty) {
      print("Error: LID is missing in SharedPreferences!");
      return;
    }

    var request = http.MultipartRequest('POST', Uri.parse(url));
    request.fields['lid'] = lid;

    if (_image != null) {
      request.files.add(await http.MultipartFile.fromPath('image', _image!.path));
    }

    request.fields.addAll({
      'name': nameController.text,
      'post': postController.text,
      'place': placeController.text,
      'pin': pinController.text,
      'phone': phoneController.text,
      'username': usernameController.text,
      'password': passwordController.text,
      'gender': selectedGender,
    });

    var response = await request.send();
    var responseBody = await response.stream.bytesToString();
    var jsonResponse = json.decode(responseBody);

    if (response.statusCode == 200 && jsonResponse['status'] == "success") {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile Updated Successfully')),
      );
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const UserprofilePage()));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(jsonResponse['message'] ?? 'Update Failed. Try Again!')),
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
        keyboardType: isNumeric ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) return 'Please enter $label';
          if (isNumeric && !RegExp(r'^[0-9]+$').hasMatch(value)) {
            return 'Only numbers allowed';
          }
          if (isEmail && !RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$').hasMatch(value)) {
            return 'Enter a valid email address';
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
      appBar: AppBar(title: const Text("Update Profile",style: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      )), backgroundColor: const Color(0xFF9ABD6A)),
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
              _buildTextField(nameController, "Full Name"),
              _buildTextField(placeController, "Place"),
              _buildTextField(postController, "Post"),
              _buildTextField(pinController, "Pin Code", isNumeric: true),
              _buildTextField(phoneController, "Phone Number", isNumeric: true),
              _buildTextField(usernameController, "Email", isEmail: true),
              _buildTextField(passwordController, "Password", isPassword: true),
              DropdownButtonFormField<String>(
                value: selectedGender,
                decoration: const InputDecoration(
                    labelText: 'Gender', border: OutlineInputBorder()),
                items: ['Male', 'Female', 'Other']
                    .map((gender) => DropdownMenuItem(value: gender, child: Text(gender)))
                    .toList(),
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

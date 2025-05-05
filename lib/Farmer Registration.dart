import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import 'login.dart';

class FarmerRegistration extends StatefulWidget {
  const FarmerRegistration({super.key});

  @override
  State<FarmerRegistration> createState() => _FarmerRegistrationState();
}

class _FarmerRegistrationState extends State<FarmerRegistration> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController fnameController = TextEditingController();
  final TextEditingController placeController = TextEditingController();
  final TextEditingController adharnoController = TextEditingController();
  final TextEditingController postController = TextEditingController();
  final TextEditingController pinController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  XFile? _image;
  String? selectedGender;
  String? selectedPlace;
  bool _isPasswordVisible = false;

  final List<String> places = [
    'Edayur', 'Edarikode', 'Kottakkal', 'Kuttippuram', 'Oorakam',
    'Othukkungal', 'Parappur', 'Thennala', 'Tirur', 'Valanjery'
  ];

  Future<void> _pickImage(ImageSource source) async {
    final image = await ImagePicker().pickImage(source: source);
    if (image != null) {
      setState(() {
        _image = image;
      });
    }
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    if (selectedGender == null) {
      _showError('Please select a gender');
      return;
    }
    if (selectedPlace == null) {
      _showError('Please select a place');
      return;
    }
    if (_image == null) {
      _showError('Please upload an image');
      return;
    }

    final sh = await SharedPreferences.getInstance();
    String url = sh.getString("url").toString() + 'farmerregistration';

    var request = http.MultipartRequest('POST', Uri.parse(url));
    request.files.add(await http.MultipartFile.fromPath('image', _image!.path));
    request.fields.addAll({
      'name': fnameController.text,
      'post': postController.text,
      'place': selectedPlace!,
      'pin': pinController.text,
      'phone': phoneController.text,
      'username': usernameController.text,
      'password': passwordController.text,
      'adharno': adharnoController.text,
      'gender': selectedGender!,
    });

    var response = await request.send();
    var responseData = await response.stream.bytesToString();
    var jsonResponse = jsonDecode(responseData);

    if (response.statusCode == 200) {
      if (jsonResponse['message'] == 'exist') {
        _showError('Username already exists. Please choose another one.');
      } else if (jsonResponse['message'] == 'Success') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Successfully Registered')),
        );
        Navigator.push(context, MaterialPageRoute(builder: (context) => const Login()));
      } else {
        _showError('Registration Failed. Try Again!');
      }
    } else {
      _showError('Server Error. Please Try Again!');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF7E3),
      appBar: AppBar(
        title: const Text("Farmer Registration",
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF9ABD6A),
      ),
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
              _buildTextField(fnameController, "Full Name", validator: _validateName),
              DropdownButtonFormField<String>(
                value: selectedPlace,
                decoration: const InputDecoration(labelText: 'Place', border: OutlineInputBorder()),
                items: places.map((place) => DropdownMenuItem(value: place, child: Text(place))).toList(),
                onChanged: (value) => setState(() => selectedPlace = value),
              ),
              const SizedBox(height: 10),
              _buildTextField(postController, "Post"),
              _buildTextField(pinController, "Pin Code", isNumeric: true, validator: _validatePin),
              _buildTextField(phoneController, "Phone Number", isNumeric: true, validator: _validatePhone),
              _buildTextField(adharnoController, "Aadhar Number", isNumeric: true, validator: _validateAadhar),
              _buildTextField(usernameController, "Username (Email)", validator: _validateEmail),
              _buildTextField(passwordController, "Password", isPassword: true, validator: _validatePassword),
              DropdownButtonFormField<String>(
                value: selectedGender,
                decoration: const InputDecoration(labelText: 'Gender', border: OutlineInputBorder()),
                items: ['Male', 'Female', 'Other'].map((gender) => DropdownMenuItem(value: gender, child: Text(gender))).toList(),
                onChanged: (value) => setState(() => selectedGender = value),
              ),
              const SizedBox(height: 20),
              ElevatedButton(onPressed: _register, child: const Text("Register")),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, {bool isNumeric = false, bool isPassword = false, String? Function(String?)? validator}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        obscureText: isPassword && !_isPasswordVisible,
        keyboardType: isNumeric ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          suffixIcon: isPassword
              ? IconButton(
            icon: Icon(_isPasswordVisible ? Icons.visibility : Icons.visibility_off),
            onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
          )
              : null,
        ),
        validator: validator,
      ),
    );
  }

  String? _validateName(String? value) => value!.isEmpty || !RegExp(r'^[a-zA-Z ]+$').hasMatch(value) ? 'Enter a valid name' : null;
  String? _validatePhone(String? value) => value!.length == 10 ? null : 'Enter a valid 10-digit phone number';
  String? _validateAadhar(String? value) => value!.length == 12 ? null : 'Enter a valid 12-digit Aadhar number';
  String? _validatePin(String? value) => value!.length == 6 ? null : 'Enter a valid 6-digit pin code';
  String? _validateEmail(String? value) => value!.contains('@') ? null : 'Enter a valid email';
  String? _validatePassword(String? value) => value!.length >= 6 ? null : 'Password must be at least 6 characters long';
}

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:untitled_farmer/Farmer%20View%20Subsidy%20Items.dart';
import 'login.dart';

class AddSubsidyFarmerBankDetails extends StatefulWidget {
  const AddSubsidyFarmerBankDetails({super.key});

  @override
  State<AddSubsidyFarmerBankDetails> createState() => _AddSubsidyFarmerBankDetailsState();
}

class _AddSubsidyFarmerBankDetailsState extends State<AddSubsidyFarmerBankDetails> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController accnameController = TextEditingController();
  final TextEditingController ifscController = TextEditingController();
  final TextEditingController banknameController = TextEditingController();
  final TextEditingController accnoController = TextEditingController();

  XFile? _passbookImage;

  Future<void> _pickPassbookImage() async {
    final image = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _passbookImage = image;
      });
    }
  }

  Future<void> Submit() async {
    if (!_formKey.currentState!.validate()) return;

    final pref = await SharedPreferences.getInstance();
    String url = pref.getString("url").toString()+"Add_subsidy_farmer_bank_details";
    var request = http.MultipartRequest('POST', Uri.parse(url));


    if (_passbookImage != null) {
      request.files.add(await http.MultipartFile.fromPath('passbookimage', _passbookImage!.path));
    }

    request.fields.addAll({
      'accname': accnameController.text,
      'ifsccode': ifscController.text,
      'bankname': banknameController.text,
      'accountno': accnoController.text,
      'id':pref.getString("sid").toString()
    });

    var response = await request.send();

    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Added Successfully')),
      );
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const ViewSubsidyItemsPage()));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed. Try Again!')),
      );
    }
  }

  Widget _buildTextField(TextEditingController controller, String label, {bool isNumeric = false}) {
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
          return null;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF7E3),
      appBar: AppBar(title: const Text("Add Bank Details",style: TextStyle(
        fontSize: 24,
        fontFamily: 'Helvetica', // Uses custom font
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),),
          backgroundColor: const Color(0xFF9ABD6A)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildTextField(accnameController, "Account Name"),
              _buildTextField(ifscController, "IFSC Code"),
              _buildTextField(banknameController, "Bank Name"),
              _buildTextField(accnoController, "Account Number", isNumeric: true),
              const SizedBox(height: 20),
              TextButton(
                onPressed: _pickPassbookImage,
                child: const Text("Upload Passbook Image"),
              ),
              if (_passbookImage != null)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text("Selected: ${_passbookImage!.name}"),
                ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: Submit,
                child: const Text("Submit"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

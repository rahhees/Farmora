import 'dart:convert';


import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'dart:io';


import 'login.dart';


class Reg extends StatelessWidget {
  const Reg({super.key});

  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}

class UserRegistration extends StatefulWidget {
  const UserRegistration({super.key});

  @override
  State<UserRegistration> createState() => _RegistrationState();
}

class _RegistrationState extends State<UserRegistration> {

  final TextEditingController fnameController = TextEditingController();
  final TextEditingController placeController = TextEditingController();
  final TextEditingController postController = TextEditingController();
  final TextEditingController pinController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();



  final RegExp nameRegExp = RegExp(r'^[A-Za-z ]{2,25}$');
  final RegExp placeRegExp = RegExp(r'^[A-Za-z0-9 ]{2,25}$');
  final RegExp postRegExp = RegExp(r'^[A-Za-z0-9 ]{2,25}$');
  final RegExp pinRegExp = RegExp(r'^[0-9]{6}$');
  final RegExp emailRegExp = RegExp(r'^[\w-]+(\.[\w-]+)*@([\w-]+\.)+[a-zA-Z]{2,25}$');
  final RegExp _phoneReguser = RegExp(r'^[6789]\d{9}$');
  final RegExp UnameRegExp = RegExp(r'^[A-Za-z]{3,25}$');
  final RegExp passwordRegExp =RegExp(r'^(?=.\d)(?=.[a-z])(?=.*[A-Z]).{8,}$');
  final RegExp adharno  = RegExp(r'^[6789]\d{9}$');

  String? selectedGender;
  XFile? _image;

  _imgFromCamera() async {
    XFile? image = await ImagePicker().pickImage(
      source: ImageSource.camera,
      imageQuality: 50,
    );
    if (image != null) {
      setState(() {
        _image = image;
      });
    }
  }

  _imgFromGallery() async {
    XFile? image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
    );
    if (image != null) {
      setState(() {
        _image = image;
      });
    }
  }

  void _showPicker(context) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext bc) {
        return SafeArea(
          child: Container(
            child: new Wrap(
              children: <Widget>[
                new ListTile(
                  leading: new Icon(Icons.photo_library),
                  title: new Text('Photo Library'),
                  onTap: () {
                    _imgFromGallery();
                    Navigator.of(context).pop();
                  },
                ),
                new ListTile(
                  leading: new Icon(Icons.photo_camera),
                  title: new Text('Camera'),
                  onTap: () {
                    _imgFromCamera();
                    Navigator.of(context).pop();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }








  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF7E3),
      appBar: AppBar(

        backgroundColor: const Color(0xFF9ABD6A),

        title: Text("Registration",style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        )),
      ),
      body:SingleChildScrollView(
          child: Column(

            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Padding(
                padding: EdgeInsets.all(8.0),
                child: Center(
                  child: GestureDetector(
                    onTap: () {
                      _showPicker(context);
                    },
                    child: CircleAvatar(
                      radius: 55,
                      backgroundColor: Color(0xffdbd8cd),
                      child: _image != null
                          ? ClipRRect(
                        borderRadius: BorderRadius.circular(50),
                        child: Image.file(
                          File(_image!.path),
                          width: 100,
                          height: 100,
                          fit: BoxFit.cover,
                        ),
                      )
                          : Container(
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(50),
                        ),
                        width: 100,
                        height: 100,
                        child: Icon(
                          Icons.camera_alt,
                          color: Colors.grey[800],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  controller:fnameController ,

                  decoration: const InputDecoration(
                    filled: true,
                    fillColor: Colors.transparent,
                    border: OutlineInputBorder(),
                    hintText: "Enter your Name",
                    hintStyle: TextStyle(color: Colors.black),
                    labelText: "Name",
                    labelStyle: TextStyle(color: Colors.black),
                  ),
                  style: TextStyle(
                    color: Colors.black,
                  ),
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Please enter your username';
                    }
                    return null; // Return null if the input is valid
                  },
                ),
              ),


              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    const Text(
                      "Gender:          ",
                      textAlign: TextAlign.left,
                      style: TextStyle(color: Colors.black),
                    ),
                    Radio<String>(
                      value: 'Male',
                      groupValue: selectedGender,
                      onChanged: (value) {
                        setState(() {
                          selectedGender = value;
                        });
                      },
                    ),
                    Text(
                      'Male',
                      style: TextStyle(color: Colors.black),
                    ),
                    Radio<String>(
                      value: 'Female',
                      groupValue: selectedGender,
                      onChanged: (value) {
                        setState(() {
                          selectedGender = value;
                        });
                      },
                    ),
                    Text(
                      'Female',
                      style: TextStyle(color: Colors.black),
                    ),
                    Radio<String>(
                      value: 'Others',
                      groupValue: selectedGender,
                      onChanged: (value) {
                        setState(() {
                          selectedGender = value;
                        });
                      },
                    ),
                    Text(
                      'Others',
                      style: TextStyle(color: Colors.black),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: EdgeInsets.all(8.0),
                child: TextFormField(
                  controller: placeController,
                  decoration: InputDecoration(
                    fillColor: Colors.black,
                    border: OutlineInputBorder(),
                    hintText: "Place",
                    hintStyle: TextStyle(color: Colors.black),
                  ),
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Please enter your place';
                    } else if (!placeRegExp.hasMatch(value)) {
                      return 'Must consist of letters with more than 3 characters.';
                    }
                    return null;
                  },
                  style: TextStyle(
                    color: Colors.black,
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(8.0),
                child: TextFormField(
                  controller: postController,
                  decoration: InputDecoration(
                    fillColor: Colors.black,
                    border: OutlineInputBorder(),
                    hintText: "Post",
                    hintStyle: TextStyle(color: Colors.black),
                  ),
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Please enter your post';
                    } else if (!postRegExp.hasMatch(value)) {
                      return 'Post may consist of alphabets and numbers.';
                    }
                    return null;
                  },
                  style: TextStyle(
                    color: Colors.black,
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(8.0),
                child: TextFormField(
                  controller: pinController,
                  decoration: InputDecoration(
                    fillColor: Colors.black,
                    border: OutlineInputBorder(),
                    hintText: "pin",
                    hintStyle: TextStyle(color: Colors.black),
                  ),
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Please enter your pin';
                    } else if (!pinRegExp.hasMatch(value)) {
                      return 'Must consist of exactly 6 numeric digits.';
                    }
                    return null;
                  },
                  style: TextStyle(
                    color: Colors.black,
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(8.0),
                child: TextFormField(
                  controller: phoneController,
                  decoration: InputDecoration(
                    fillColor: Colors.black,
                    border: OutlineInputBorder(),
                    hintText: "Phone",
                    hintStyle: TextStyle(color: Colors.black),
                  ),
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Please enter your phone no';
                    } else if (!_phoneReguser.hasMatch(value)) {
                      return 'Enter 10 digit valid phone number';
                    }
                    return null;
                  },
                  style: TextStyle(
                    color: Colors.black,
                  ),
                ),
              ),


              Padding(
                padding: EdgeInsets.all(8.0),
                child: TextFormField(
                  controller: emailController,
                  decoration: InputDecoration(
                    fillColor: Colors.black,
                    border: OutlineInputBorder(),
                    hintText: "Email",
                    hintStyle: TextStyle(color: Colors.black),
                  ),
                  style: TextStyle(
                    color: Colors.black,
                  ),
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Please enter your email';
                    } else if (!emailRegExp.hasMatch(value)) {
                      return 'Email address Must contain characters with @ and .';
                    }
                    return null;
                  },
                ),
              ),
              Padding(
                padding: EdgeInsets.all(8.0),
                child: TextFormField(
                  controller: usernameController,
                  decoration: InputDecoration(
                    fillColor: Colors.black,
                    border: OutlineInputBorder(),
                    hintText: "Username",
                    hintStyle: TextStyle(color: Colors.black),
                  ),
                  style: TextStyle(
                    color: Colors.black,
                  ),
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Please enter your username';
                    }else if (!UnameRegExp.hasMatch(value)) {
                      return 'Username must contain more than 3 characters';
                    }
                    return null;
                  },
                ),
              ),
              Padding(
                padding: EdgeInsets.all(8.0),
                child: TextFormField(
                  obscureText: true,
                  controller: passwordController,
                  decoration: InputDecoration(
                    fillColor: Colors.black,
                    border: OutlineInputBorder(),
                    hintText: "Password",
                    hintStyle: TextStyle(color: Colors.black),
                  ),
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Please enter your password';
                    } else if (!passwordRegExp.hasMatch(value)) {
                      return 'Include at least 8 characters with a number,uppercase,lowercase. ';
                    }
                    return null;
                  },
                  style: TextStyle(
                    color: Colors.black,
                  ),
                ),
              ),




              Padding(
                padding: const EdgeInsets.all(16.0),
                child: ElevatedButton(
                  onPressed: () async {
                    final sh = await SharedPreferences.getInstance();

                    if (selectedGender == null) {
                      showDialog(
                        context: context,
                        builder: (context) {
                          return AlertDialog(
                            title: Text('Error'),
                            content: Text('Please select the gender.'),
                            actions: [
                              TextButton(
                                onPressed: () {
                                  Navigator.of(context).pop();
                                },
                                child: Text('OK'),
                              ),
                            ],
                          );
                        },
                      );
                      return;
                    }

                    String fname = fnameController.text.toString();
                    String place = placeController.text.toString();
                    String post = postController.text.toString();
                    String pin = pinController.text.toString();
                    String phone = phoneController.text.toString();
                    String email = emailController.text.toString();
                    String uname = usernameController.text.toString();
                    String pswd = passwordController.text.toString();

                    final bytes = File(_image!.path).readAsBytesSync();
                    String url = sh.getString("url").toString();
                    var uri = Uri.parse(url + 'userregistration');

                    var request = http.MultipartRequest('POST', uri);
                    request.files.add(await http.MultipartFile.fromPath('image', _image!.path));
                    request.fields['name'] = fname;
                    request.fields['phone'] = phone;
                    request.fields['email'] = email;
                    request.fields['post'] = post;
                    request.fields['place'] = place;
                    request.fields['pin'] = pin;
                    request.fields['username'] = uname;
                    request.fields['password'] = pswd;
                    request.fields['gender'] = selectedGender.toString();

                    var response = await request.send();
                    var responseBody = await response.stream.bytesToString();
                    var jsonResponse = jsonDecode(responseBody);

                    if (jsonResponse['status'] == true) {
                      if (jsonResponse['message'] == "exist") {
                        // Show alert box for existing user
                        showDialog(
                          context: context,
                          builder: (context) {
                            return AlertDialog(
                              title: Text('Registration Failed'),
                              content: Text('Username already exists. Try another username.'),
                              actions: [
                                TextButton(
                                  onPressed: () {
                                    Navigator.of(context).pop();
                                  },
                                  child: Text('OK'),
                                ),
                              ],
                            );
                          },
                        );
                      } else if (jsonResponse['message'] == "Success") {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Successfully Registered'),
                            duration: Duration(seconds: 4),
                          ),
                        );
                        Navigator.push(context, MaterialPageRoute(builder: (context) => Login()));
                      }
                    } else {
                      // Show error message if something went wrong
                      showDialog(
                        context: context,
                        builder: (context) {
                          return AlertDialog(
                            title: Text('Error'),
                            content: Text('Registration failed. Please try again.'),
                            actions: [
                              TextButton(
                                onPressed: () {
                                  Navigator.of(context).pop();
                                },
                                child: Text('OK'),
                              ),
                            ],
                          );
                        },
                      );
                    }
                  },

                  child: const Text("Login"),
                ),
              ),


            ],
          )

      ),
    );
  }
}
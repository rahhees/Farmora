import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:untitled_farmer/User%20Home%20page.dart';
import 'dart:convert';

import 'Farmer Registration.dart';
import 'Forgot Password.dart';
import 'User Registration.dart';
import 'home.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF7E3), // Light background
      body: Stack(
        children: [
          // Nature-Inspired Background Image
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: NetworkImage("https://source.unsplash.com/featured/?nature"),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    Container(
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            "FARMORA",
                            style: TextStyle(
                              fontSize: 28.0,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2E7D32), // Darker green for better contrast
                            ),
                          ),
                          const SizedBox(height: 8.0), // Add spacing between title and subtitle
                          const Text(
                            "Connecting farmers with officers and suppliers for smarter farming",
                            textAlign: TextAlign.center, // Center align the text
                            style: TextStyle(
                              fontSize: 16.0,
                              color: Color(0xFF5D4037), // Warm brown that works with your cream background
                              height: 1.2, // Improve line height for readability
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32.0),
                    // Top Image with Curved Edges
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20), // Curved Edges
                      child: Image.asset(
                        "assets/bg4k8.jpg", // Replace with your image file
                        height: 250, // Increased Size
                        width: double.infinity, // Make it responsive
                        fit: BoxFit.cover, // Ensures the image fills the space properly
                      ),
                    ),
                    const SizedBox(height: 50.0),




                    // Email Field
                    TextField(
                      controller: usernameController,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                        hintText: "Full Name",
                        prefixIcon: const Icon(Icons.person, color: Colors.green),
                      ),
                    ),
                    const SizedBox(height: 16.0),

                    // Password Field
                    TextField(
                      controller: passwordController,
                      obscureText: _obscureText,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                        hintText: "Password",
                        prefixIcon: const Icon(Icons.lock, color: Colors.green),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscureText ? Icons.visibility_off : Icons.visibility,
                            color: Colors.grey,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscureText = !_obscureText;
                            });
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16.0),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Checkbox(value: false, onChanged: (value) {}),
                            const Text("Remember Me"),
                          ],
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ForgotPasswordPage(),
                              ),
                            );
                          },
                          child: const Text(
                            "Forgot Password?",
                            style: TextStyle(
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24.0),

                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 100.0,
                          vertical: 16.0,
                        ),
                      ),
                      onPressed: () async {
                        final sh = await SharedPreferences.getInstance();
                        String Uname = usernameController.text.toString();
                        String Paswd = passwordController.text.toString();
                        String url = sh.getString("url").toString();
                        try {
                          var data = await http.post(Uri.parse(url + "and_login"),
                              headers: {
                                'Content-Type': 'application/json',
                              },
                              body: jsonEncode({
                                'username': Uname,
                                "password": Paswd,
                              }));
                          var jasondata = jsonDecode(data.body);
                          String status = jasondata['status'].toString();

                          if (status == "ok") {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Welcome"),
                                duration: Duration(seconds: 4),
                              ),
                            );
                            String fid = jasondata['fid'].toString();
                            String lid = jasondata['lid'].toString();
                            String uid = jasondata ['uid'].toString();
                            String place = jasondata['place'].toString();
                            sh.setString("fid", fid);
                            sh.setString("lid", lid);
                            sh.setString("uid", uid);
                            sh.setString("far_place", place);
                            if (jasondata['type'].toString() == "farmer") {
                              Navigator.push(context,
                                  MaterialPageRoute(builder: (context) => HomePage()));
                            } else if (jasondata['type'].toString() == "user") {
                              Navigator.push(context,
                                  MaterialPageRoute(builder: (context) => UserHomePage()));
                            }
                          } else {
                            showDialog(
                              context: context,
                              builder: (context) {
                                return AlertDialog(
                                  title: const Text('Login Failed'),
                                  content: const Text(
                                      'Invalid username or password. Please try again.'),
                                  actions: [
                                    TextButton(
                                      onPressed: () {
                                        Navigator.of(context).pop();
                                      },
                                      child: const Text('OK'),
                                    ),
                                  ],
                                );
                              },
                            );
                          }
                        } catch (e) {
                          print(e);
                        }
                      },
                      child: const Text(
                        "Login",
                        style: TextStyle(fontSize: 16.0, color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 16.0),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("Don’t have an account? "),
                        GestureDetector(
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (BuildContext context) {
                                return AlertDialog(
                                  title: const Text("Choose Account Type"),
                                  content: const Text("Please select the type of account you want to create."),
                                  actions: [
                                    TextButton(
                                      onPressed: () {
                                        Navigator.pop(context);
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(builder: (context) => FarmerRegistration()),
                                        );
                                      },
                                      child: const Text("Farmer Signup"),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        Navigator.pop(context);
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(builder: (context) => UserRegistration()),
                                        );
                                      },
                                      child: const Text("Customer Signup"),
                                    ),
                                  ],
                                );
                              },
                            );
                          },
                          child: const Text(
                            "Sign up",
                            style: TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:untitled_farmer/Farmer%20View%20Subsidy%20Application.dart';
import 'Apply Subsidy Farmer Details.dart';
import 'Farmer Home Cart Page.dart';
import 'Farmer Profile.dart';
import 'Farmer View My Posts.dart';
import 'Farmer View Plant Order.dart';
import 'Farmer View Post.dart';
import 'Farmer View Product.dart';
import 'Farmer View Rentals.dart';
import 'Farmer View Subsidy Items.dart';
import 'Send complaint.dart';
import 'System Feedback.dart';
import 'View Notification.dart';
import 'View Machinery.dart';
import 'View Officers.dart';
import 'View Plants.dart';
import 'View Public Notification.dart';
import 'package:fluttertoast/fluttertoast.dart';

import 'View Scheme.dart';
import 'Farmer Profile.dart' as farmerProfile; // ✅ Fix naming conflict
import 'Farmer Home Cart Page.dart' as homeCartPage; // ✅ Fix naming conflict

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  final List<String> carouselImages = [
    'assets/bg4k4.jpg',
    'assets/bg4k7.jpg',
    'assets/bg4k8.jpg',
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });

    // Handle navigation based on index
    switch (index) {
      case 0:
      // Already on home, do nothing
        break;
      case 1:
      // Navigate to Orders page (replace with your actual page)
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => HomeCartPage(),
          ),
        );
        break;
      case 2:
      // Navigate to Profile page (replace with your actual page)
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => FarmerPage(),
          ),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF7E3),
      appBar: AppBar(
        title: const Text('FARMORA',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            )),
        backgroundColor: const Color(0xFF9ABD6A),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => PublicNotificationPage()),
              );
            },
          ),
        ],
      ),
      drawer: Drawer(
        backgroundColor: const Color(0xFFFDF7E3),
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            const DrawerHeader(
              decoration: BoxDecoration(color: Color(0xFF9ABD6A)),
              child: Text(
                'FARM ASSIST',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            _buildDrawerItem(context, Icons.article, 'Schemes', SchemePage()),
            _buildDrawerItem(context, Icons.document_scanner, 'Apply Subsidy', ViewSubsidyItemsPage()),
            _buildDrawerItem(context, Icons.handyman, 'Post & Comment', ViewPostPage()),
            _buildDrawerItem(context, Icons.notifications, 'Inbox', NotificationPage()),
            _buildDrawerItem(context, Icons.person, 'Profile', farmerProfile.FarmerPage()), // ✅ Fixed navigation
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 15),
            child: CarouselSlider(
              options: CarouselOptions(
                height: 220,
                autoPlay: true,
                enlargeCenterPage: true,
              ),
              items: carouselImages.map((imagePath) {
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 5),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    image: DecorationImage(
                      image: AssetImage(imagePath),
                      fit: BoxFit.cover,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: SingleChildScrollView(
                child: Wrap(
                  spacing: 15,
                  runSpacing: 15,
                  children: [
                    _buildFeatureCard(context, Icons.article, 'Schemes', 'Govt. schemes & benefits', SchemePage(), Colors.green, Colors.lightGreen),
                    _buildFeatureCard(context, Icons.monetization_on, 'Apply Subsidy', 'Quick subsidy application', ViewSubsidyItemsPage(), Colors.blue, Colors.lightBlueAccent),
                    _buildFeatureCard(context, Icons.assignment, 'Subsidy', 'View subsidy application', ViewSubsidyApplicationPage(), Colors.deepOrange, Colors.orangeAccent),
                    _buildFeatureCard(context, Icons.notifications, 'Inbox', 'Check new alerts', NotificationPage(), Colors.purple, Colors.deepPurpleAccent),
                    _buildFeatureCard(context, Icons.person, 'Officer Profile', 'Connect with officers', OfficerPage(), Colors.teal, Colors.lightBlue),
                    _buildFeatureCard(context, Icons.chat, 'Post & Comment', 'Share thoughts & tips', ViewPostPage(), Colors.red, Colors.pinkAccent),
                    _buildFeatureCard(context, Icons.report_problem, 'Complaints', 'Report issues easily', SentComplaintPage(), Colors.brown, Colors.deepOrangeAccent),
                    _buildFeatureCard(context, Icons.feedback, 'Feedback', 'Share your feedback', SystemFeedbackPage(), Colors.indigo, Colors.blueAccent),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_bag), label: 'Products'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(BuildContext context, IconData icon, String title, Widget page) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (context) => page));
      },
    );
  }

  Widget _buildFeatureCard(BuildContext context, IconData icon, String title, String subtitle, Widget page, Color startColor, Color endColor) {
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (context) => page));
      },
      child: Container(
        width: MediaQuery.of(context).size.width * 0.42,
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          gradient: LinearGradient(
            colors: [startColor, endColor],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 5,
              offset: Offset(3, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.3),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 40, color: Colors.white),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 5),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}

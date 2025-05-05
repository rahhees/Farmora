import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:untitled_farmer/Farmer%20Add%20Product.dart';
import 'package:untitled_farmer/View%20Public%20Notification.dart';
import 'Farmer Profile.dart';
import 'Farmer View  Machinery Order.dart';
import 'Farmer View My Rental Requests.dart';
import 'Farmer View My Rentals.dart';
import 'Farmer View Plant Order.dart';
import 'Farmer View Product Orders.dart';
import 'View Scheme.dart';
import 'Farmer Profile.dart' as farmerProfile;  // ✅ Fix naming conflict
import 'Farmer View Subsidy Items.dart';
import 'View Notification.dart';
import 'View Officers.dart';
import 'View Machinery.dart';
import 'View Plants.dart';
import 'Farmer View Product.dart';
import 'Farmer View Rentals.dart';
import 'Send complaint.dart';
import 'System Feedback.dart';
import 'home.dart';
import 'package:fluttertoast/fluttertoast.dart';

class HomeCartPage extends StatefulWidget {
  @override
  _HomeCartPageState createState() => _HomeCartPageState();
}

class _HomeCartPageState extends State<HomeCartPage> {
  int _selectedIndex = 0;

  final List<String> carouselImages = [
    'assets/m1.jpg',
    'assets/m2.jpg',
    'assets/bg4k6.jpg',
    'assets/bg4k2.jpg',
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });

    // Handle navigation based on index
    switch (index) {
      case 0:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => HomePage(),
          ),
        );
        break;
      case 1:
      // Navigate to Orders page (replace with your actual page)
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
                MaterialPageRoute(
                    builder: (context) => PublicNotificationPage()),
              );
            },
          ),
        ],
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
                    _buildFeatureCard(context, Icons.agriculture,
                        'View Machinery', 'Explore available machinery', MachineryPage(), Colors.green, Colors.lightGreen),
                    _buildFeatureCard(context, Icons.local_florist,
                        'View Plants', 'View plant varieties', PlantPage(), Colors.blue, Colors.lightBlueAccent),
                    _buildFeatureCard(context, Icons.add_business,
                        'Add Products', 'Sell farm products', AddProductsPage(), Colors.orange, Colors.deepOrangeAccent),
                    _buildFeatureCard(context, Icons.storefront,
                        'Manage Products', 'Manage farm products', ProductPage(), Colors.orange, Colors.deepOrangeAccent),
                    _buildFeatureCard(context, Icons.build_circle,
                        'Rent Tools', 'Find farming tools', ViewRentalsPage(), Colors.purple, Colors.deepPurpleAccent),
                    _buildFeatureCard(context, Icons.inventory,
                        'My Rent Tools', 'View rented tools', ViewMyRentalsPage(), Colors.teal, Colors.lightBlue),
                    _buildFeatureCard(context, Icons.assignment_return,
                        'My Rent Requests', 'Manage rental requests', ViewRentRequestPage(), Colors.red, Colors.pinkAccent),
                    _buildFeatureCard(context, Icons.shopping_cart_checkout,
                        'Machinery Order', 'Order farm machinery', MachineryOrderPage(), Colors.brown, Colors.deepOrangeAccent),
                    _buildFeatureCard(context, Icons.grass,
                        'Plant Order', 'Order plants for farming', PlantOrderPage(), Colors.indigo, Colors.blueAccent),
                    _buildFeatureCard(context, Icons.shopping_cart,
                        'Product Order', 'Manage product orders', FarmerViewProductOrderPage(), Colors.cyan, Colors.blueGrey),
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

  Widget _buildFeatureCard(BuildContext context, IconData icon, String title,
      String subtitle, Widget page, Color startColor, Color endColor) {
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
              style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white),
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

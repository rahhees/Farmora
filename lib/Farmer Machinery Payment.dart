import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

import 'home.dart';


class FarmerPaymentScreenPage extends StatefulWidget {
  @override
  _FarmerPaymentScreenPageState createState() => _FarmerPaymentScreenPageState();
}

class _FarmerPaymentScreenPageState extends State<FarmerPaymentScreenPage> {
  late Razorpay _razorpay;
  final TextEditingController _amountController = TextEditingController();
  String amount_ = '';

  @override
  void initState() {
    super.initState();
    _initializeData();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  Future<void> _initializeData() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      setState(() {
        _amountController.text = prefs.getString("amt") ?? '';
        amount_ = _amountController.text.split(".")[0];
      });
      print("Amount from SharedPreferences: $amount_");
    } catch (e) {
      print("Error fetching SharedPreferences data: $e");
    }
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  Future<void> _handlePaymentSuccess(PaymentSuccessResponse response) async {
    print("Payment successful: ${response.paymentId}");
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String url = prefs.getString("url") ?? '';
      String reqid = prefs.getString("omid") ?? '';
      String lid = prefs.getString("lid") ?? '';
      String status = "payment";

      var data = await http.post(
        Uri.parse(url + "Farmer_machinery_payment"),
        body: {
          'oid': reqid,
          "shipping_Address":prefs.getString("address").toString(),
          "amount": prefs.getString("amt") ?? ''

        },
      );

      var jsonData = json.decode(data.body);
      if (jsonData['status'] == 'ok') {
        print("Payment status updated successfully.");
        // Navigator.pushReplacement(
        //   context,
        //  // MaterialPageRoute(builder: (context) => userhome()),
        // );
      } else {
      //   Navigator.pushReplacement(
      //     context,
      // //    MaterialPageRoute(builder: (context) => userhome()),
      //   );
        print("Failed to update payment status.");
      }
    } catch (e) {
      // Navigator.pushReplacement(
      //   context,
      // //  MaterialPageRoute(builder: (context) => userhome()),
      // );
      print("Error during payment success handling: $e");
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    print("Payment failed: ${response.message}");
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Payment failed: ${response.message}")),
    );
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    print("External wallet selected: ${response.walletName}");
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("External wallet selected: ${response.walletName}")),
    );
  }

  Future<void> _makePayment() async {
    if (_amountController.text.isEmpty) {
      print("Amount field is empty.");
      return;
    }
    _openCheckout();
  }

  void _openCheckout() {
    var options = {
      'key': 'rzp_test_edrzdb8Gbx5U5M',
      'amount': int.parse(amount_) * 100, // Razorpay accepts amount in paise
      'name': ' Razorpay Demo',
      'description': 'Test Payment',
      'prefill': {'contact': '8590440219', 'email': 'notabhiavs@gmail.com'},
      'external': {'wallets': ['paytm']},
    };

    print("Opening Razorpay checkout with options: $options");
    try {
      _razorpay.open(options);
    } catch (e) {
      print('Error opening Razorpay checkout: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error opening Razorpay checkout: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Payment'),
        backgroundColor: Colors.blueAccent,
        centerTitle: true,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'Enter the Amount to Pay',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: 20),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              style: TextStyle(fontSize: 18),
              decoration: InputDecoration(
                hintText: 'Enter Amount',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.blueAccent, width: 2),
                  borderRadius: BorderRadius.circular(10),
                ),
                prefixIcon: Icon(Icons.currency_rupee, color: Colors.blueAccent),
              ),
              enabled: false,
            ),
            SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _amountController.text.isEmpty ? null : _makePayment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  padding: EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  'Pay Now',
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

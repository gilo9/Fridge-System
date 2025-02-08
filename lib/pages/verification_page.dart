import "dart:convert";
import "dart:math";

import "package:flutter/material.dart";
import "package:crypto/crypto.dart";
import "package:qr_flutter/qr_flutter.dart";
import "package:smart_fridge/routes.dart";

import "../storage/in_app_storage.dart";

class VerificationPage extends StatefulWidget {
  const VerificationPage({super.key});

  @override
  State<VerificationPage> createState() => _VerificationPageState();
}

class _VerificationPageState extends State<VerificationPage> {


  String _token = "";
  String inputText = "";

  void _tokenGenerator() {
    setState(() {
      _token = _jwtCreator(inputText, DateTime.now().add(const Duration(minutes: 10)));
    });
  }

  String _jwtCreator(final String userId, final DateTime expiryDate) {
    final jwt = {
      "userId": userId,
      "expiresAt": expiryDate.toIso8601String(),
    };

    final jwtJson = jsonEncode(jwt);
    final jwtBytes = utf8.encode(jwtJson);
    final hash = sha256.convert(jwtBytes).toString();
    final fridgeId = 1;
    // Generate a random OTP (6-digit)
    final chunk = Random.secure().nextInt(hash.length);
    final otp = hash.substring(chunk-4, chunk);

    return "$otp";
  }

  Container RoundedRectangle(){
    return Container(
      width: 50,
      height: 100,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(50.0),),
        child: Center(
            child:SizedBox(
                height: 100,
                child:  TextField(
                  style: const TextStyle(fontSize: 30),
                  textAlign: TextAlign.center,
                  maxLength: 1,
                  onChanged: (value) {
                    setState(() {
                    inputText = value;
                    });
                  },
          decoration: InputDecoration(
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(50.0)),
            counterText: "",
            hintText: "",
            contentPadding: const EdgeInsets.symmetric(vertical: 50),
          ),
        )),)

    );

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green,
        title: const Text("Access Fridge"),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: <Widget>[
            const Text("Please enter the 4-Digit Fridge Code:",),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [for (int i = 0; i < 4; i++)RoundedRectangle(),]),

            FloatingActionButton(
              onPressed: (){Navigator.of(context).pushNamed(Routes.fridgeItemsPage);},
              tooltip: "Open Fridge",
              child: const Text("Open Fridge",
              textAlign: TextAlign.center,),
            ),

          ],
        ),
      ),
    );


  }
}

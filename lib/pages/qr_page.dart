import "dart:convert";
import "dart:math";

import "package:flutter/material.dart";
import "package:crypto/crypto.dart";
import "package:qr_flutter/qr_flutter.dart";
import "package:smart_fridge/routes.dart";

class QrPage extends StatefulWidget {
  const QrPage({super.key});

  @override
  State<QrPage> createState() => _QrPageState();
}

class _QrPageState extends State<QrPage> {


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

    // Generate a random OTP (6-digit)
    final chunk = Random.secure().nextInt(hash.length);
    final otp = hash.substring(chunk-4, chunk);

    return "$otp";
  }

  Container RoundedRectangle(String text){
    Container con  = new  Container(
      decoration: BoxDecoration(
        color: Colors.blue,
        borderRadius: BorderRadius.circular(10.0),),
      child: Text(text),
    );
    return con;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.cyan,
        title: const Text("Login"),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: <Widget>[
            const Text("Enter Email"),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 50),
              child: TextField(
                onChanged: (value) {
                  setState(() {
                    inputText = value;
                  });
                },
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: "XXXXX@Xmail.com",
                ),
              ),
            ),
            const Text("Enter Password",),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 50),
              child: TextField(
                onChanged: (value) {
                  setState(() {
                    inputText = value;
                  });
                },
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: "Password",
                ),
              ),
            ),
            const SizedBox(height: 10),

            FloatingActionButton(
                onPressed: null,
                tooltip: "Forgot Password",
                child: const Text("Forgot Password",
                textAlign:TextAlign.center),
            ),
            // if (_token.isNotEmpty)
            // Row(
            //   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            //   children: [
            //     RoundedRectangle(_token.substring(0,1)),
            //     RoundedRectangle(_token.substring(1,2)),
            //     RoundedRectangle(_token.substring(2,3)),
            //     RoundedRectangle(_token.substring(3,4))
            //   ],
            // ),
          Row( mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
            FloatingActionButton(
              onPressed: (){Navigator.of(context).pushNamed(Routes.dashboard);},
              tooltip: "Generate Token",
              child: const Text("Login"),
            ),
            FloatingActionButton(
              onPressed: _tokenGenerator,
              tooltip: "Generate Token",
              child: const Text("Sign Up"),
            ),
            ]
          )
          ],
        ),
      ),
    );


  }
}

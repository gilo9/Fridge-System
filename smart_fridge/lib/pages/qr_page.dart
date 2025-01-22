import "dart:convert";

import "package:flutter/material.dart";
import "package:crypto/crypto.dart";
import "package:qr_flutter/qr_flutter.dart";

class QrPage extends StatefulWidget {
  const QrPage({super.key});

  @override
  State<QrPage> createState() => _QrPageState();
}

class _QrPageState extends State<QrPage> {
  String _token = "";
  void _tokenGenerator() {
    setState(() {
      _token =
          _jwtCreator(inputText, DateTime.now().add(const Duration(hours: 1)));
    });
  }

  _jwtCreator(final String userId, final DateTime expiryDate) {
    final jwt = {"userId": userId, "expiresAt": expiryDate.toIso8601String()};

    final jwtJson = jsonEncode(jwt.toString());
    final jwtBytes = utf8.encode(jwtJson);

    final hash = sha256.convert(jwtBytes);
    return hash.toString();
  }

  String inputText = "";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.cyan,
        title: Text("QR Page"),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text("Click here to generate token"),
            Padding(
              padding: const EdgeInsets.only(left: 50, right: 50),
              child: TextField(
                onChanged: (value) {
                  inputText = value;
                },
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: "USER ID",
                ),
              ),
            ),
            QrImageView(
              data: _token,
              version: QrVersions.auto,
              size: 200,
              gapless: false,
              errorStateBuilder: (context, error) {
                return Text(
                  "Awaiting User ID...",
                  textAlign: TextAlign.center,
                );
              },
            ),
            SizedBox(
              width: 150,
              child: FloatingActionButton(
                onPressed: _tokenGenerator,
                tooltip: "generate",
                child: const Text("Generate Token"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

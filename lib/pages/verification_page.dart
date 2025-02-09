import "dart:math" show Random;
import "dart:convert";

import "package:crypto/crypto.dart";
import "package:flutter/material.dart";
import "package:flutter_secure_storage/flutter_secure_storage.dart";

import "package:smart_fridge/routes.dart";
import "package:smart_fridge/storage/in_app_storage.dart";

import "../notifications/in_app_notification.dart";

class VerificationPage extends StatefulWidget {
  const VerificationPage({super.key});

  @override
  State<VerificationPage> createState() => _VerificationPageState();
}

class _VerificationPageState extends State<VerificationPage> {
  final List<TextEditingController> controllers =
      List.generate(4, (index) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(4, (index) => FocusNode());
  final secureStorage = FlutterSecureStorage();
  String _token = "";
  String inputText = "";

  @override
  void initState() {
    super.initState();
    for (int i = 0; i < 4; i++) {
      controllers[i].addListener(_updateInput);
    }
  }

  @override
  void dispose() {
    for (int i = 0; i < 4; i++) {
      controllers[i].dispose();
      _focusNodes[i].dispose();
    }
    super.dispose();
  }

  void _onDigitEntered(String value, int index) {
    if (value.isNotEmpty && index < 3) {
      _focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
  }

  void handlePaste() {}

  Future<String?> getCode() async {
    final code = await secureStorage.read(key: "code:${InAppStorage.userId}");
    await secureStorage.delete(key: "code:${InAppStorage.userId}");
    return code;
  }

  void _updateInput() {
    String input = controllers.map((controller) => controller.text).join();
    setState(() {
      inputText = input;
    });
  }

  void _tokenGenerator() {
    setState(() {
      _token = _jwtCreator(
          inputText, DateTime.now().add(const Duration(minutes: 10)));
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
    final fridgeId = InAppStorage.fridgeId;
    // Generate a random OTP (6-digit)
    final chunk = Random.secure().nextInt(hash.length);
    final otp = hash.substring(chunk - 4, chunk);

    return otp;
  }

  Container roundedRectangle(int index) {
    return Container(
      width: 50,
      height: 100,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(50.0),
      ),
      child: Center(
        child: SizedBox(
          height: 80,
          child: TextField(
            controller: controllers[index],
            focusNode: _focusNodes[index],
            style: const TextStyle(fontSize: 30),
            textAlign: TextAlign.center,
            maxLength: 1,
            onChanged: (value) => _onDigitEntered(value, index),
            onSubmitted: (value) => _onDigitEntered(value, index),
            decoration: InputDecoration(
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(50.0)),
              counterText: "",
              hintText: "",
              contentPadding: const EdgeInsets.symmetric(vertical: 25),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Access Fridge")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: <Widget>[
            const Text("Please enter the 4-Digit Fridge Code:"),
            Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
              for (int i = 0; i < 4; i++) roundedRectangle(i),
            ]),
            ElevatedButton(
              onPressed: () async {
                final success = inputText == await getCode();
                if (!context.mounted) return;

                if (success) {
                  Navigator.of(context).pushNamed(Routes.fridgeItems);
                } else {
                  InAppNotification.showMessage(
                    context,
                    msg: "Invalid Code\nPlease try again",
                    color: Colors.red,
                    duration: Duration(seconds: 2),
                  );
                }
              },
              child: const Text("Open Fridge"),
            ),
          ],
        ),
      ),
    );
  }
}

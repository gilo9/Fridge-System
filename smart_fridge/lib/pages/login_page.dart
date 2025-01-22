import "package:flutter/material.dart";
import "package:smart_fridge/notifications/in_app_notification.dart";
import "package:smart_fridge/routes.dart";

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.cyan,
        title: Text("Login"),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          children: [
            ShaderMask(
                shaderCallback: (s) => LinearGradient(
                        colors: [Colors.indigo.shade900, Colors.cyan.shade100])
                    .createShader(Rect.fromLTWH(0, 0, s.width, s.height)),
                child:
                    Icon(Icons.food_bank_outlined, size: 128, color: Colors.blueGrey)),
            SizedBox(height: 200),
            ElevatedButton(
              onPressed: () {
                InAppNotification.showMessage(context, msg: "Success");
                Navigator.of(context).pushNamed(Routes.qr);
              },
              child: Text("Login"),
            ),
          ],
        ),
      ),
    );
  }
}

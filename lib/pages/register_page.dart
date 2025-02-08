import "dart:convert" show utf8;

import "package:crypto/crypto.dart" show sha256;
import "package:flutter/material.dart";

import "package:smart_fridge/database/smart_database.dart";
import "package:smart_fridge/models/user.dart";
import "package:smart_fridge/notifications/in_app_notification.dart";
import "package:smart_fridge/routes.dart";
import "package:smart_fridge/theme.dart";

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  _RegisterPageState createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController fridgeIdController = TextEditingController();

  Future<void> register() async {
    if (!formKey.currentState!.validate()) return;

    String email = emailController.text.trim();
    String password = passwordController.text;

    int? fridgeId = int.tryParse(fridgeIdController.text);

    if (fridgeId == null) {
      InAppNotification.showMessage(context,
          msg: "Invalid Fridge ID", color: Colors.red);
      return;
    }

    User newUser = User(
      id: 0,
      email: email,
      passwordHash: sha256.convert(utf8.encode(password)).toString(),
      fridgeId: fridgeId,
    );

    try {
      await SmartDatabase.insertData(newUser);
      InAppNotification.showMessage(context,
          msg: "Registration successful", color: Colors.green);
      Navigator.of(context).pushReplacementNamed(Routes.login);
    } catch (e) {
      InAppNotification.showMessage(context,
          msg: "Error: $e", color: Colors.red);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Register")),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Center(
          child: Column(
            children: [
              const Icon(Icons.person_add, size: 128, color: Colors.blueGrey),
              const SizedBox(height: 30),
              Form(
                key: formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: emailController,
                      decoration: InputDecoration(labelText: "Email"),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Please enter your email";
                        }

                        //validate email regex
                        // [a-zA-Z0-9._%+-] name
                        // @[a-zA-Z0-9.-] domain
                        // [a-zA-Z]{2,} top-level domain

                        if (!RegExp(
                                r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$")
                            .hasMatch(value)) {
                          return "Enter a valid email";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: passwordController,
                      decoration: InputDecoration(labelText: "Password"),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Please enter your password";
                        }
                        if (value.length < 6) {
                          return "Password must be at least 6 characters long";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: fridgeIdController,
                      decoration: InputDecoration(labelText: "Fridge ID"),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Please enter a Fridge ID";
                        }
                        if (int.tryParse(value) == null) {
                          return "Fridge ID must be a number";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 30),
                    ElevatedButton(
                      onPressed: register,
                      child: const Text("Register"),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.of(context)
                          .pushReplacementNamed(Routes.login),
                      style: AppTheme.buttonStyle["secondary"],
                      child: const Text("Back to Login"),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

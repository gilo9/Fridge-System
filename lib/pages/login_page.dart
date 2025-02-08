import "dart:convert";

import "package:flutter/material.dart";
import "package:smart_fridge/database/db_where_stmt.dart";

import "package:smart_fridge/database/smart_database.dart";
import "package:smart_fridge/models/fridge.dart";
import "package:smart_fridge/models/fridge_item.dart";
import "package:smart_fridge/notifications/in_app_notification.dart";
import "package:smart_fridge/storage/in_app_storage.dart";
import "package:smart_fridge/routes.dart";
import "package:crypto/crypto.dart";
import "../models/user.dart";

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  Future<void> login() async {
    if (formKey.currentState!.validate()) {
      final email = emailController.text.trim();
      final password = passwordController.text.trim();

      //sha256 hashing encryption
      final passwordHash = sha256.convert(utf8.encode(password)).toString();

      final users = await SmartDatabase.getData<User>({
        "Email": DbWhereStmt(
          condition: DatabaseWhereConditionEnum.and,
          action: DatabaseWhereActionEnum.equals,
          target: email,
        ),
        "PasswordHash": DbWhereStmt(
          condition: DatabaseWhereConditionEnum.and,
          action: DatabaseWhereActionEnum.equals,
          target: passwordHash,
        ),
      });

      if (users.isNotEmpty) {
        final user = users.first;
        InAppStorage.userId = user.id;
        InAppStorage.fridgeId = user.fridgeId;

        InAppNotification.showMessage(
            context, msg: "Login successful", color: Colors.black
        );

      }
      else {
        InAppNotification.showMessage(
            context, msg: "Login unsuccessful", color: Colors.black
        );
      }


    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.cyan,
        title: Text("Login"),
        centerTitle: true,
      ),
      body: Padding (
        padding: EdgeInsets.all(16.0),
        child: Center(
          child: Column(
            children: [
              ShaderMask(
                shaderCallback: (s) => LinearGradient(
                  colors: [Colors.indigo.shade900, Colors.cyan.shade100])
                  .createShader(Rect.fromLTWH(0, 0, s.width, s.height)),
                  child: const Icon(Icons.food_bank_outlined, size: 128, color: Colors.blueGrey),
              ),
              const SizedBox(height: 30),
              Form(
                key: formKey,
                child: Column(
                  children: [
                    TextFormField(
                      decoration: InputDecoration(
                          labelText: "Email"
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Please enter your email";
                        }

                        //validate email regex
                        // [a-zA-Z0-9._%+-] name
                        // @[a-zA-Z0-9.-] domain
                        // [a-zA-Z]{2,} top-level domain

                        if (!RegExp(r"^[a-zA-Z0-9._%+-] + @[a-zA-Z0-9.-]+\.[a-zA-Z]{2,} ").hasMatch(value)) {
                          return "Enter a valid email";
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 20),
                    TextFormField(
                      decoration: InputDecoration(
                          labelText: "Password"
                      ),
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
                    const SizedBox(height: 30),
                    ElevatedButton(
                      onPressed: login,
                      child: const Text("Login"),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pushNamed(Routes.register),
                      child: const Text("Register"),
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


import "dart:convert" show utf8;

import "package:crypto/crypto.dart" show sha256;
import "package:flutter/material.dart";

import "package:smart_fridge/routes.dart";
import "package:smart_fridge/theme.dart";
import "package:smart_fridge/database/smart_database.dart";
import "package:smart_fridge/database/db_where_stmt.dart";
import "package:smart_fridge/storage/in_app_storage.dart";
import "package:smart_fridge/notifications/in_app_notification.dart";
import "package:smart_fridge/models/user.dart";

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  Future<void> login(BuildContext context) async {
    if (formKey.currentState!.validate()) {
      final email = emailController.text.trim();
      final password = passwordController.text;

      //sha256 hashing
      final passwordHash = sha256.convert(utf8.encode(password)).toString();

      final users = await SmartDatabase.getData<User>({
        // User.email
        "Email": DbWhereStmt(
          condition: DatabaseWhereConditionEnum.and,
          action: DatabaseWhereActionEnum.equals,
          target: email,
        ),
        // User.passwordHash
        "PasswordHash": DbWhereStmt(
          condition: DatabaseWhereConditionEnum.and,
          action: DatabaseWhereActionEnum.equals,
          target: passwordHash,
        ),
      });

      User? user;
      if (users.isNotEmpty) {
        user = users.first;
        InAppStorage.userId = user.id;
        InAppStorage.fridgeId = user.fridgeId;
      }

      if (context.mounted) {
        InAppNotification.showSuccessOrFailure(
          context,
          isSuccess: user != null,
          successMsg: "Login successfull",
          failureMsg: "Login unsuccessfull",
        );

        Navigator.of(context).pushNamed(Routes.fridgeItemsPage);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Login")),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Center(
          child: Column(
            children: [
              ShaderMask(
                shaderCallback: (s) => LinearGradient(
                        colors: [Colors.indigo.shade900, Colors.cyan.shade100])
                    .createShader(Rect.fromLTWH(0, 0, s.width, s.height)),
                child: const Icon(Icons.food_bank_outlined,
                    size: 128, color: Colors.blueGrey),
              ),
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
                                r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}")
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
                    const SizedBox(height: 30),
                    ElevatedButton(
                      onPressed: () => login(context),
                      child: const Text("Login"),
                    ),
                    ElevatedButton(
                      onPressed: () =>
                          Navigator.of(context).pushNamed(Routes.register),
                      style: AppTheme.buttonStyle["secondary"],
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

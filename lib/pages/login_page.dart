import "dart:convert" show utf8;
import "dart:io";

import "package:crypto/crypto.dart" show sha256;
import "package:flutter/material.dart";

import "package:smart_fridge/theme.dart";
import "package:smart_fridge/routes.dart";
import "package:smart_fridge/notifications/in_app_notification.dart";
import "package:smart_fridge/storage/cache_storage.dart";
import "package:smart_fridge/database/db_where_stmt.dart";
import "package:smart_fridge/database/smart_database.dart";
import "package:smart_fridge/models/user.dart";

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  LoginPageState createState() => LoginPageState();
}

class LoginPageState extends State<LoginPage> {
  final formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  Future<void> login(BuildContext context) async {
    if (!formKey.currentState!.validate()) return;

    try {
      final email = emailController.text.trim();
      final password = passwordController.text;

      // Hashing `sha256`
      final passwordHash = sha256.convert(utf8.encode(password)).toString();

      final users = await SmartDatabase.getData<User>({
        // User.email
        "Email": DbWhereStmt(
          condition: DatabaseWhereConditionEnum.and,
          action: DatabaseWhereActionEnum.equals,
          target: email,
          isCaseSensitive: true, // Check case-sensitive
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
        CacheStorage.userId = user.id;
        CacheStorage.fridgeId = user.fridgeId;
      }

      if (context.mounted) {
        final success = user != null;
        InAppNotification.showSuccessOrFailure(
          context,
          isSuccess: success,
          successMsg: "Login successfull",
          failureMsg: "Login unsuccessfull",
        );

        if (success) {
          // Clear email & password after successfull login
          emailController.clear();
          passwordController.clear();

          // Head Chef goes to `Head Chef Home Page`
          // Chef goes to `Fridge Items Page`
          // Driver goes to `Driver Dashboard Page`
          if (user.role == UserRole.headChef) {
            await Navigator.of(context).pushNamed(Routes.headChefHome);
          } else if (user.role == UserRole.chef) {
            await Navigator.of(context).pushNamed(Routes.fridgeItems);
          } else if (user.role == UserRole.driver) {
            await Navigator.of(context).pushNamed(Routes.driverDashboard);
          }

          // After we come back to login page - reset cache storage
          CacheStorage.reset();
        }
      }
    } on SocketException catch (e) {
      if (context.mounted) {
        InAppNotification.showMessage(
          context,
          msg: "Database not connected: ${e.message}",
          color: Colors.red,
          duration: Duration(seconds: 2),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Login"),
        actions: [
          IconButton(
            icon: Icon(Icons.settings_accessibility_rounded),
            onPressed: () {
              Navigator.of(context).pushNamed(Routes.accessibility);
            },
          )
        ],
      ),
      body: Padding(
        padding: EdgeInsets.only(left: 16, right: 16),
        child: SingleChildScrollView(
          child: Center(
            child: Column(
              children: [
                Image.asset("assets/logo.jpg", height: 128, width: 128),
                const SizedBox(height: 30),
                Form(
                  key: formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: emailController,
                        decoration: InputDecoration(labelText: "Email"),
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Please enter your email";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: passwordController,
                        decoration: InputDecoration(labelText: "Password"),
                        obscureText: true, // Hide password
                        obscuringCharacter: "*",
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Please enter password";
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
      ),
    );
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}

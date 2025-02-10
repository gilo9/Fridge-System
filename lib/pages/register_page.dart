import "dart:convert" show utf8;

import "package:crypto/crypto.dart" show sha256;
import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:smart_fridge/custom_widgets/loader.dart";

import "package:smart_fridge/database/smart_database.dart";
import "package:smart_fridge/models/fridge.dart";
import "package:smart_fridge/models/user.dart";
import "package:smart_fridge/notifications/in_app_notification.dart";
import "package:smart_fridge/routes.dart";
import "package:smart_fridge/theme.dart";

import "../storage/in_app_storage.dart";

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  _RegisterPageState createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final formKey = GlobalKey<FormState>();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  final TextEditingController fridgeIdController = TextEditingController();
  final TextEditingController fridgeNameController = TextEditingController();
  final TextEditingController fridgeAddressController = TextEditingController();

  final GlobalKey<FormFieldState> fridgeIdKey = GlobalKey<FormFieldState>();
  final GlobalKey<FormFieldState> fridgeNameKey = GlobalKey<FormFieldState>();
  final GlobalKey<FormFieldState> fridgeAddressKey =
      GlobalKey<FormFieldState>();

  bool loading = false;

  UserRole role = UserRole.headChef;
  bool get isHeadChef => role == UserRole.headChef;
  bool get isChef => role == UserRole.chef;

  Future<void> register(BuildContext context) async {
    if (!formKey.currentState!.validate()) return;

    String email = emailController.text.trim();
    String password = passwordController.text;
    String fridgeName = fridgeNameController.text.trim();
    String fridgeAddress = fridgeAddressController.text.trim();
    int? fridgeIdChef = int.tryParse(fridgeIdController.text);

    if (isChef && fridgeIdChef == null) {
      InAppNotification.showMessage(context,
          msg: "Invalid Fridge ID", color: Colors.red);
      return;
    }

    // Show loading
    Loader loader = Loader();
    loader.show(context);

    int? newFridgeId;
    if (isHeadChef) {
      // If Head Chef - create Fridge assigned
      Fridge newFridge = Fridge(
        id: 0,
        name: fridgeName,
        address: fridgeAddress,
      );
      newFridgeId = await SmartDatabase.insertData(newFridge);
      final fridgeCreated = newFridgeId != null;
      if (context.mounted && !fridgeCreated) {
        InAppNotification.showMessage(
          context,
          msg: "Unexpected Error occured during Fridge registration",
          color: Colors.red,
          duration: Duration(seconds: 2),
        );
      }

      if (!fridgeCreated) return;
    }

    // Create (Register) a new User
    // Driver does not have Fridge details
    final fridgeId = isHeadChef
        ? newFridgeId!
        : isChef
            ? fridgeIdChef!
            : null;

    User newUser = User(
      id: 0,
      email: email,
      passwordHash: sha256.convert(utf8.encode(password)).toString(),
      fridgeId: fridgeId,
      role: role,
    );

    final success = await SmartDatabase.insertData(newUser) != null;
    if (context.mounted) {
      // Hide loading
      loader.hide(context);

      // Show success/failure message
      InAppNotification.showSuccessOrFailure(
        context,
        isSuccess: success,
        successMsg: "Registration successfull",
        failureMsg: "Unexpected Error occured during registration",
        duration: Duration(seconds: 2),
      );

      // If all good - go back to Login page
      if (success) {
        Navigator.of(context).pushReplacementNamed(Routes.login);
      }
    }
  }

  Widget getRadioButton(UserRole userRole, Function() onPressed) {
    return InkWell(
      onTap: onPressed,
      splashColor: Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.only(right: 16),
        child: Row(
          children: [
            Radio<UserRole>(
              value: userRole,
              groupValue: role,
              activeColor: Colors.green.shade600,
              onChanged: (value) => onPressed(),
            ),
            Text(userRole.toString()),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: InAppStorage.colorBlindMode
          ? AppTheme.colourBlindTheme
          : AppTheme.theme,
      home: Builder(
        builder: (context) => Scaffold(
          appBar: AppBar(title: const Text("Register")),
          body: Padding(
            padding: EdgeInsets.only(left: 16, right: 16),
            child: SingleChildScrollView(
              child: Center(
                child: Column(
                  children: [
                    AppTheme.getGradientIcon(Icons.person_add),
                    Form(
                      key: formKey,
                      child: Column(
                        children: [
                          Padding(
                            padding:
                                const EdgeInsets.only(right: 10, bottom: 10),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                getRadioButton(UserRole.headChef, () {
                                  fridgeNameKey.currentState?.reset();
                                  fridgeAddressKey.currentState?.reset();
                                  setState(() => role = UserRole.headChef);
                                }),
                                getRadioButton(UserRole.chef, () {
                                  fridgeIdKey.currentState?.reset();
                                  setState(() => role = UserRole.chef);
                                }),
                                getRadioButton(UserRole.driver, () {
                                  fridgeIdKey.currentState?.reset();
                                  setState(() => role = UserRole.driver);
                                }),
                              ],
                            ),
                          ),
                          TextFormField(
                            controller: emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(labelText: "Email"),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return "Please enter your email";
                              }

                              // Validate email regex
                              // *Name - ` [a-zA-Z0-9._%+-] `
                              // *Domain - ` @[a-zA-Z0-9.-] `
                              // *Top-level Domain - ` [a-zA-Z]{2,} `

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
                            obscureText: true, // Hide characters
                            obscuringCharacter: "*",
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
                            controller: confirmPasswordController,
                            decoration:
                                InputDecoration(labelText: "Confirm Password"),
                            obscureText: true, // Hide characters
                            obscuringCharacter: "*",
                            validator: (value) {
                              if (value != passwordController.text) {
                                return "Must match password";
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),
                          if (isHeadChef) ...[
                            TextFormField(
                              key: fridgeNameKey,
                              controller: fridgeNameController,
                              decoration: InputDecoration(
                                  labelText: "Fridge Name (create a new one)"),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return "Please enter a Fridge Name";
                                }
                                if (value.length > 64) {
                                  return "Please keep name shorter than 64 characters";
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 20),
                            TextFormField(
                              key: fridgeAddressKey,
                              controller: fridgeAddressController,
                              decoration:
                                  InputDecoration(labelText: "Fridge Address"),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return "Please enter a Fridge Address";
                                }
                                if (value.length > 512) {
                                  return "Please keep address shorter than 512 characters";
                                }
                                return null;
                              },
                            )
                          ] else if (isChef)
                            TextFormField(
                              key: fridgeIdKey,
                              controller: fridgeIdController,
                              decoration:
                                  InputDecoration(labelText: "Fridge ID"),
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return "Please enter a Fridge ID";
                                }
                                int? number = int.tryParse(value);
                                if (number == null || number < 1) {
                                  return "Fridge ID must be a positive number";
                                }
                                return null;
                              },
                            ),
                          const SizedBox(height: 30),
                          ElevatedButton(
                            onPressed: () => register(context),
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
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    fridgeIdController.dispose();
    fridgeNameController.dispose();
    fridgeAddressController.dispose();
    super.dispose();
  }
}

import "package:flutter/material.dart";
import "package:smart_fridge/storage/in_app_storage.dart";
import "package:smart_fridge/theme.dart";

class AccessibilityPage extends StatefulWidget {
  const AccessibilityPage({super.key});

  @override
  _AccessibilityPageState createState() => _AccessibilityPageState();
}

class _AccessibilityPageState extends State<AccessibilityPage> {
  bool isColorBlindMode = InAppStorage.colorBlindMode;

  void toggleColorBlindMode(bool value) {
    setState(() {
      isColorBlindMode = value;
      InAppStorage.colorBlindMode = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Accessibility Settings")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AppTheme.getGradientIcon(Icons.visibility),
              const SizedBox(height: 20),
              ListTile(
                title: const Text("Color Blind Mode"),
                trailing: Switch(
                  value: isColorBlindMode,
                  onChanged: toggleColorBlindMode,
                  activeColor: Colors.green,
                ),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Back"),
                style: AppTheme.buttonStyle["secondary"],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

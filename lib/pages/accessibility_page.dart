import "package:flutter/material.dart";
import "package:provider/provider.dart";

import "package:smart_fridge/theme.dart";
import "package:smart_fridge/helpers/theme_provider.dart";

class AccessibilityPage extends StatefulWidget {
  const AccessibilityPage({super.key});

  @override
  AccessibilityPageState createState() => AccessibilityPageState();
}

class AccessibilityPageState extends State<AccessibilityPage> {
  late final themeProvider = Provider.of<ThemeProvider>(context);

  void toggleColorBlindMode(bool value) {
    themeProvider.toggleColorBlindMode(value);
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
                  value: themeProvider.colorBlindMode,
                  onChanged: toggleColorBlindMode,
                  activeColor: Colors.green,
                ),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: AppTheme.buttonStyle["secondary"],
                child: const Text("Back"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

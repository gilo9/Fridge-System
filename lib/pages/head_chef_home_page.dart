import "package:flutter/material.dart";
import "package:smart_fridge/routes.dart";
import "package:smart_fridge/theme.dart";

class HeadChefHomePage extends StatefulWidget {
  const HeadChefHomePage({super.key});

  @override
  _HeadChefHomePageState createState() => _HeadChefHomePageState();
}

class _HeadChefHomePageState extends State<HeadChefHomePage> {
  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return; // If already popped, do nothing

        bool? shouldLogout = await showDialog<bool>(
          context: context,
          // Make background just a little darker
          barrierColor: Colors.black.withAlpha(64),
          builder: (context) => AlertDialog(
            title: Text("Logout?"),
            actions: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(false),
                      style: AppTheme.buttonStyle["secondary"],
                    child: Text("No"),
                  ),
                  ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text("Yes"),
              ),
                ],
              ),
              
            ],
          ),
        );

        if (shouldLogout == true && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text("Head Chef Home")),
        body: Padding(
          padding: EdgeInsets.only(left: 16, right: 16),
          child: SingleChildScrollView(
            child: Center(
              child: Column(
                children: [
                  AppTheme.getGradientIcon(Icons.home_rounded),
                  const SizedBox(height: 30),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pushNamed(Routes.fridgeItems);
                    },
                    child: Text("Fridge Items"),
                  ),
                  SizedBox(height: 30),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pushNamed(Routes.orders);
                    },
                    child: Text("Orders & History"),
                  ),
                  SizedBox(height: 30),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pushNamed(Routes.healthSafefy);
                    },
                    child: Text("Health & Safety Reports"),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Food History"),
        backgroundColor: Colors.green,
      ),
      body: ListView(
        children: const [
          ListTile(
            leading: Icon(Icons.history),
            title: Text("Chicken Biryani"),
            subtitle: Text("650 kcal"),
          ),
          ListTile(
            leading: Icon(Icons.history),
            title: Text("Pizza"),
            subtitle: Text("285 kcal"),
          ),
          ListTile(
            leading: Icon(Icons.history),
            title: Text("Apple"),
            subtitle: Text("52 kcal"),
          ),
        ],
      ),
    );
  }
}
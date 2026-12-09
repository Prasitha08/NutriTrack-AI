import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {

  bool darkMode = false;
  bool notifications = true;
  bool waterReminder = true;

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Settings"),
        backgroundColor: Colors.green,
      ),

      body: ListView(

        children: [

          SwitchListTile(

            title: const Text("Dark Mode"),

            value: darkMode,

            onChanged: (value) {
              setState(() {
                darkMode = value;
              });
            },

          ),

          SwitchListTile(

            title: const Text("Notifications"),

            value: notifications,

            onChanged: (value) {
              setState(() {
                notifications = value;
              });
            },

          ),

          SwitchListTile(

            title: const Text("Water Reminder"),

            value: waterReminder,

            onChanged: (value) {
              setState(() {
                waterReminder = value;
              });
            },

          ),

          const Divider(),

          ListTile(
            leading: const Icon(Icons.info),
            title: const Text("Version"),
            trailing: const Text("1.0.0"),
          ),

          ListTile(
            leading: const Icon(Icons.privacy_tip),
            title: const Text("Privacy Policy"),
            onTap: () {},
          ),

          ListTile(
            leading: const Icon(Icons.description),
            title: const Text("Terms & Conditions"),
            onTap: () {},
          ),

        ],

      ),

    );
  }
}
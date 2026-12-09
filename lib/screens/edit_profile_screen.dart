import 'package:flutter/material.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {

  final name = TextEditingController();
  final age = TextEditingController();
  final height = TextEditingController();
  final weight = TextEditingController();

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Edit Profile"),
        backgroundColor: Colors.green,
      ),

      body: Padding(

        padding: const EdgeInsets.all(20),

        child: Column(

          children: [

            TextField(
              controller: name,
              decoration: const InputDecoration(
                labelText: "Name",
              ),
            ),

            TextField(
              controller: age,
              decoration: const InputDecoration(
                labelText: "Age",
              ),
            ),

            TextField(
              controller: height,
              decoration: const InputDecoration(
                labelText: "Height",
              ),
            ),

            TextField(
              controller: weight,
              decoration: const InputDecoration(
                labelText: "Weight",
              ),
            ),

            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: () {},
              child: const Text("Save"),
            )

          ],
        ),
      ),
    );
  }
}
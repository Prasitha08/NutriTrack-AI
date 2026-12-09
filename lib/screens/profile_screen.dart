
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

import '../services/auth_service.dart';
import 'login_screen.dart';

const Color profileDarkGreen = Color(0xFF123D32);
const Color profileGreen = Color(0xFF21865A);
const Color profileMint = Color(0xFFE6F4EC);
const Color profileBackground = Color(0xFFF6FAF7);
const Color profileGrey = Color(0xFF829087);

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AuthService authService = AuthService();
  final ImagePicker imagePicker = ImagePicker();

  String name = "User";
  String email = "";
  String? profileImageUrl;

  int age = 20;
  double height = 170;
  double weight = 65;
  String gender = "Male";
  String goal = "Maintain Weight";

  bool isLoading = true;
  bool isUploadingPhoto = false;

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  Future<void> loadUser() async {
    try {
      final user = await authService.getUserData();
      final currentUser = FirebaseAuth.instance.currentUser;

      String? imageUrl;

      if (currentUser != null) {
        final profileDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(currentUser.uid)
            .get();

        imageUrl =
            profileDoc.data()?['profileImageUrl'] as String?;
      }

      if (!mounted) return;

      setState(() {
        if (user != null) {
          name = user.name;
          email = user.email;
          age = user.age;
          height = user.height;
          weight = user.weight;
          gender = user.gender;
          goal = user.goal;
        } else {
          email = currentUser?.email ?? "";
        }

        profileImageUrl = imageUrl;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        email = FirebaseAuth.instance.currentUser?.email ?? "";
        isLoading = false;
      });
    }
  }

  Future<void> pickProfilePhoto() async {
    try {
      final XFile? pickedImage = await imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1000,
      );

      if (pickedImage == null) return;

      final currentUser = FirebaseAuth.instance.currentUser;

      if (currentUser == null) {
        throw Exception('Please login first.');
      }

      setState(() {
        isUploadingPhoto = true;
      });

      final imageBytes = await pickedImage.readAsBytes();

      final storageRef = FirebaseStorage.instance
          .ref()
          .child('profile_photos/${currentUser.uid}/profile.jpg');

      await storageRef.putData(
        imageBytes,
        SettableMetadata(
          contentType: pickedImage.mimeType ?? 'image/jpeg',
        ),
      );

      final downloadUrl = await storageRef.getDownloadURL();

      await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .set({
        'profileImageUrl': downloadUrl,
      }, SetOptions(merge: true));

      if (!mounted) return;

      setState(() {
        profileImageUrl = downloadUrl;
        isUploadingPhoto = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile photo updated successfully!'),
          backgroundColor: profileGreen,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isUploadingPhoto = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Photo upload failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  double get bmi {
    if (height <= 0) return 0;
    return weight / ((height / 100) * (height / 100));
  }

  String get bmiCategory {
    if (bmi == 0) return "Unavailable";
    if (bmi < 18.5) return "Underweight";
    if (bmi < 25) return "Normal weight";
    if (bmi < 30) return "Overweight";
    return "Obesity range";
  }

  Color get bmiColor {
    if (bmi == 0) return profileGrey;
    if (bmi < 18.5) return Colors.orange;
    if (bmi < 25) return profileGreen;
    return Colors.deepOrange;
  }

  Future<void> logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Logout"),
        content: const Text(
          "Are you sure you want to logout from NutriTrack AI?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Logout"),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    await authService.logout();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: profileBackground,
      appBar: AppBar(
        backgroundColor: profileDarkGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "My Profile",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 19,
          ),
        ),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: profileGreen,
              ),
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 750;

                return SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: isWide ? 35 : 18,
                    vertical: 25,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: 1050,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildProfileHeader(),
                          const SizedBox(height: 28),
                          const Text(
                            "Personal Information",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: profileDarkGreen,
                            ),
                          ),
                          const SizedBox(height: 15),
                          _buildInfoGrid(isWide),
                          const SizedBox(height: 28),
                          _buildBmiCard(),
                          const SizedBox(height: 28),
                          _buildLogoutButton(),
                          const SizedBox(height: 25),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _buildProfileHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF164D3C),
            Color(0xFF23865A),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: profileGreen.withOpacity(0.17),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: isUploadingPhoto ? null : pickProfilePhoto,
            child: Stack(
              children: [
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white70,
                      width: 2,
                    ),
                  ),
                  child: CircleAvatar(
                    radius: 48,
                    backgroundColor: Colors.white,
                    backgroundImage:
                        profileImageUrl != null &&
                                profileImageUrl!.isNotEmpty
                            ? NetworkImage(profileImageUrl!)
                            : null,
                    child: isUploadingPhoto
                        ? const CircularProgressIndicator(
                            color: profileGreen,
                          )
                        : profileImageUrl == null ||
                                profileImageUrl!.isEmpty
                            ? const Icon(
                                Icons.person_rounded,
                                size: 58,
                                color: profileGreen,
                              )
                            : null,
                  ),
                ),
                if (!isUploadingPhoto)
                  Positioned(
                    bottom: 3,
                    right: 3,
                    child: Container(
                      padding: const EdgeInsets.all(7),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.camera_alt_rounded,
                        size: 19,
                        color: profileGreen,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 17),
          Text(
            name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            email,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.verified_rounded,
                  color: Color(0xFFFFD27A),
                  size: 17,
                ),
                SizedBox(width: 7),
                Text(
                  "NutriTrack Member",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            "Tap your photo to change it",
            style: TextStyle(
              color: Colors.white70,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoGrid(bool isWide) {
    final items = [
      _infoCard(
        Icons.cake_rounded,
        "Age",
        "$age Years",
        const Color(0xFFE9A45B),
      ),
      _infoCard(
        Icons.height_rounded,
        "Height",
        "${height.toStringAsFixed(1)} cm",
        const Color(0xFF668BC5),
      ),
      _infoCard(
        Icons.monitor_weight_rounded,
        "Weight",
        "${weight.toStringAsFixed(1)} kg",
        const Color(0xFFB47ABF),
      ),
      _infoCard(
        Icons.person_outline_rounded,
        "Gender",
        gender,
        const Color(0xFFDC8178),
      ),
      _infoCard(
        Icons.flag_rounded,
        "Fitness Goal",
        goal,
        profileGreen,
      ),
    ];

    if (isWide) {
      return Wrap(
        spacing: 15,
        runSpacing: 15,
        children: items.map((item) {
          return SizedBox(
            width: 320,
            child: item,
          );
        }).toList(),
      );
    }

    return Column(
      children: items.map((item) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: item,
        );
      }).toList(),
    );
  }

  Widget _infoCard(
    IconData icon,
    String title,
    String value,
    Color color,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(
          color: const Color(0xFFE8F0EA),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 47,
            height: 47,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              color: color,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: profileGrey,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: profileDarkGreen,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBmiCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: profileMint,
        borderRadius: BorderRadius.circular(23),
        border: Border.all(
          color: const Color(0xFFD4EBDD),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.monitor_heart_rounded,
                color: profileGreen,
                size: 25,
              ),
              SizedBox(width: 10),
              Text(
                "Body Mass Index (BMI)",
                style: TextStyle(
                  color: profileDarkGreen,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                bmi.toStringAsFixed(1),
                style: const TextStyle(
                  color: profileDarkGreen,
                  fontSize: 39,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bmiCategory,
                      style: TextStyle(
                        color: bmiColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      "Calculated using your height and weight.",
                      style: TextStyle(
                        color: Color(0xFF526A5D),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: const LinearProgressIndicator(
              value: 0.65,
              minHeight: 9,
              backgroundColor: Colors.white,
              valueColor: AlwaysStoppedAnimation<Color>(
                profileGreen,
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            "BMI is a general screening measure, not a complete assessment of health.",
            style: TextStyle(
              color: Color(0xFF526A5D),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: OutlinedButton.icon(
        onPressed: logout,
        icon: const Icon(Icons.logout_rounded),
        label: const Text(
          "Logout",
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.red.shade700,
          side: BorderSide(
            color: Colors.red.shade200,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
      ),
    );
  }
}

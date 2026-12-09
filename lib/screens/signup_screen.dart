
import 'package:flutter/material.dart';
import 'login_screen.dart';
import '../services/auth_service.dart';

const Color signupDarkGreen = Color(0xFF123D32);
const Color signupGreen = Color(0xFF16865B);
const Color signupBackground = Color(0xFFF5F9F6);
const Color signupGrey = Color(0xFF7B8982);

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final ageController = TextEditingController();
  final heightController = TextEditingController();
  final weightController = TextEditingController();

  final AuthService authService = AuthService();

  bool loading = false;
  bool obscure1 = true;
  bool obscure2 = true;

  String gender = "Male";
  String goal = "Maintain Weight";

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    ageController.dispose();
    heightController.dispose();
    weightController.dispose();
    super.dispose();
  }

  // REGISTER ACCOUNT
  Future<void> register() async {
    if (!_formKey.currentState!.validate()) return;

    if (passwordController.text != confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Passwords do not match"),
        ),
      );
      return;
    }

    setState(() => loading = true);

    try {
      final result = await authService.register(
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
        age: int.parse(ageController.text),
        height: double.parse(heightController.text),
        weight: double.parse(weightController.text),
        gender: gender,
        goal: goal,
      );

      if (!mounted) return;

      if (result == "success") {
        // Navigate to LOGIN after successful registration.
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => const LoginScreen(),
          ),
          (route) => false,
        );

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Account created successfully! Please sign in.",
            ),
            backgroundColor: signupGreen,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Registration failed: $e"),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  // TEXT FIELD DECORATION
  InputDecoration fieldDecoration(
    String label,
    IconData icon,
  ) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: signupGreen),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 18,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Color(0xFFE2EAE4),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Color(0xFFE2EAE4),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: signupGreen,
          width: 1.7,
        ),
      ),
    );
  }

  // TEXT FIELD
  Widget textField({
    required String label,
    required IconData icon,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    bool password = false,
    bool? obscure,
    VoidCallback? toggle,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscure ?? false,
      decoration: fieldDecoration(label, icon).copyWith(
        suffixIcon: password
            ? IconButton(
                onPressed: toggle,
                icon: Icon(
                  obscure!
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: signupGrey,
                ),
              )
            : null,
      ),
      validator: validator,
    );
  }

  // REQUIRED VALIDATION
  String? requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "This field is required";
    }
    return null;
  }

  // DROPDOWN FIELD
  Widget dropdownField({
    required String label,
    required IconData icon,
    required String value,
    required List<String> options,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      isExpanded: true,
      decoration: fieldDecoration(label, icon),
      items: options.map((item) {
        return DropdownMenuItem(
          value: item,
          child: Text(item),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }

  // SECTION TITLE
  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 12,
        top: 8,
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 22,
            decoration: BoxDecoration(
              color: signupGreen,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: signupDarkGreen,
            ),
          ),
        ],
      ),
    );
  }

  // FORM FIELDS
  Widget buildFormFields(bool wide) {
    final fields = <Widget>[
      textField(
        label: "Full Name",
        icon: Icons.person_outline,
        controller: nameController,
        validator: requiredValidator,
      ),

      textField(
        label: "Email Address",
        icon: Icons.email_outlined,
        controller: emailController,
        keyboardType: TextInputType.emailAddress,
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return "Enter your email";
          }

          if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
              .hasMatch(value.trim())) {
            return "Enter a valid email";
          }

          return null;
        },
      ),

      textField(
        label: "Password",
        icon: Icons.lock_outline,
        controller: passwordController,
        password: true,
        obscure: obscure1,
        toggle: () {
          setState(() => obscure1 = !obscure1);
        },
        validator: (value) {
          if (value == null || value.isEmpty) {
            return "Enter a password";
          }

          if (value.length < 6) {
            return "Minimum 6 characters";
          }

          return null;
        },
      ),

      textField(
        label: "Confirm Password",
        icon: Icons.lock_reset_outlined,
        controller: confirmPasswordController,
        password: true,
        obscure: obscure2,
        toggle: () {
          setState(() => obscure2 = !obscure2);
        },
        validator: requiredValidator,
      ),

      textField(
        label: "Age",
        icon: Icons.cake_outlined,
        controller: ageController,
        keyboardType: TextInputType.number,
        validator: (value) {
          final age = int.tryParse(value ?? "");

          if (age == null || age < 13 || age > 120) {
            return "Enter a valid age (13–120)";
          }

          return null;
        },
      ),

      textField(
        label: "Height (cm)",
        icon: Icons.height,
        controller: heightController,
        keyboardType:
            const TextInputType.numberWithOptions(decimal: true),
        validator: (value) {
          final height = double.tryParse(value ?? "");

          if (height == null || height <= 0 || height > 300) {
            return "Enter a valid height";
          }

          return null;
        },
      ),

      textField(
        label: "Weight (kg)",
        icon: Icons.monitor_weight_outlined,
        controller: weightController,
        keyboardType:
            const TextInputType.numberWithOptions(decimal: true),
        validator: (value) {
          final weight = double.tryParse(value ?? "");

          if (weight == null || weight <= 0 || weight > 500) {
            return "Enter a valid weight";
          }

          return null;
        },
      ),

      dropdownField(
        label: "Gender",
        icon: Icons.wc_outlined,
        value: gender,
        options: const ["Male", "Female"],
        onChanged: (value) {
          if (value != null) {
            setState(() => gender = value);
          }
        },
      ),

      dropdownField(
        label: "Fitness Goal",
        icon: Icons.flag_outlined,
        value: goal,
        options: const [
          "Weight Loss",
          "Maintain Weight",
          "Weight Gain",
        ],
        onChanged: (value) {
          if (value != null) {
            setState(() => goal = value);
          }
        },
      ),
    ];

    if (!wide) {
      return Column(
        children: fields.map((field) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 17),
            child: field,
          );
        }).toList(),
      );
    }

    return Wrap(
      spacing: 18,
      runSpacing: 17,
      children: fields.map((field) {
        return SizedBox(
          width: 310,
          child: field,
        );
      }).toList(),
    );
  }

  // SIGNUP CARD
  Widget signupCard(bool wide) {
    return Container(
      padding: EdgeInsets.all(wide ? 36 : 23),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: signupDarkGreen.withOpacity(0.07),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            sectionTitle("Personal Information"),

            buildFormFields(wide),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: loading ? null : register,
                style: ElevatedButton.styleFrom(
                  backgroundColor: signupGreen,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: loading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.person_add_alt_1),
                          SizedBox(width: 10),
                          Text(
                            "Create My Account",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
              ),
            ),

            const SizedBox(height: 18),

            // LOGIN NAVIGATION
            Center(
              child: Wrap(
                alignment: WrapAlignment.center,
                children: [
                  const Text(
                    "Already have an account? ",
                    style: TextStyle(color: signupGrey),
                  ),

                  GestureDetector(
                    onTap: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const LoginScreen(),
                        ),
                      );
                    },
                    child: const Text(
                      "Login",
                      style: TextStyle(
                        color: signupGreen,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // MAIN SCREEN
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: signupBackground,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth > 850;

            return Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: wide ? 35 : 18,
                  vertical: 25,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 1050,
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(13),
                            decoration: BoxDecoration(
                              color: signupGreen,
                              borderRadius: BorderRadius.circular(17),
                            ),
                            child: const Icon(
                              Icons.eco_outlined,
                              color: Colors.white,
                              size: 32,
                            ),
                          ),

                          const SizedBox(width: 12),

                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "NutriTrack AI",
                                style: TextStyle(
                                  fontSize: 25,
                                  fontWeight: FontWeight.bold,
                                  color: signupDarkGreen,
                                ),
                              ),
                              Text(
                                "Your journey to healthy living",
                                style: TextStyle(
                                  color: signupGrey,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: 30),

                      const Text(
                        "Create Your Account",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: signupDarkGreen,
                        ),
                      ),

                      const SizedBox(height: 9),

                      const Text(
                        "Let's personalize your nutrition journey.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: signupGrey,
                          fontSize: 14,
                        ),
                      ),

                      const SizedBox(height: 28),

                      signupCard(wide),

                      const SizedBox(height: 22),

                      const Text(
                        "Eat Smart • Stay Healthy • Live Better",
                        style: TextStyle(
                          color: signupGrey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}


import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/ai_service.dart';
import '../services/camera_service.dart';
import 'result_screen.dart';

const Color scannerDarkGreen = Color(0xFF145C42);
const Color scannerGreen = Color(0xFF239B68);
const Color scannerMint = Color(0xFFE8F5EC);
const Color scannerBackground = Color(0xFFF5F9F4);

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  final CameraService _cameraService = CameraService();
  final AIService _aiService = AIService();

  XFile? _selectedImage;
  Uint8List? _selectedImageBytes;

  bool _isLoading = false;

  Future<void> _pickImage(
    Future<XFile?> Function() picker,
  ) async {
    try {
      final XFile? image = await picker();

      if (!mounted || image == null) return;

      final Uint8List bytes = await image.readAsBytes();

      setState(() {
        _selectedImage = image;
        _selectedImageBytes = bytes;
      });
    } catch (e) {
      if (!mounted) return;
      _showMessage('Unable to select image. Please try again.');
      debugPrint('Image selection error: $e');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _detectFood() async {
    if (_selectedImage == null || _isLoading) return;

    setState(() => _isLoading = true);

    try {
      final Map<String, dynamic> result =
          await _aiService.detectFood(_selectedImage!);

      if (!mounted) return;

      final List<dynamic> foods =
          result['foods'] as List<dynamic>;

      final Map<String, dynamic> total =
          Map<String, dynamic>.from(result['total'] as Map);

      if (foods.isEmpty) {
        _showMessage('No recognizable food found. Try another photo.');
        return;
      }

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ResultScreen(
            foods: foods,
            total: total,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      _showMessage(
        'Food analysis failed. Please try again.',
      );

      debugPrint('Gemini detection error: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scannerBackground,

      appBar: AppBar(
        backgroundColor: scannerBackground,
        elevation: 0,
        foregroundColor: scannerDarkGreen,
        title: const Text(
          'AI Food Scanner',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: scannerDarkGreen,
          ),
        ),
      ),

      body: LayoutBuilder(
        builder: (context, constraints) {
          final bool isWide = constraints.maxWidth >= 750;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: isWide
                    ? _buildWideLayout()
                    : _buildMobileLayout(),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMobileLayout() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeading(),
        const SizedBox(height: 22),
        _buildImagePreview(height: 330),
        const SizedBox(height: 20),
        _buildUploadButtons(),
        const SizedBox(height: 18),
        _buildAnalyseButton(),
        const SizedBox(height: 25),
        _buildInstructions(),
      ],
    );
  }

  Widget _buildWideLayout() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeading(),
        const SizedBox(height: 25),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 6,
              child: _buildImagePreview(height: 440),
            ),
            const SizedBox(width: 25),
            Expanded(
              flex: 4,
              child: Column(
                children: [
                  _buildUploadButtons(),
                  const SizedBox(height: 20),
                  _buildAnalyseButton(),
                  const SizedBox(height: 22),
                  _buildInstructions(),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHeading() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Discover what is on your plate!',
          style: TextStyle(
            color: scannerDarkGreen,
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Take a photo of your meal and let AI estimate '
          'its calories and nutrition.',
          style: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildImagePreview({required double height}) {
    return Container(
      width: double.infinity,
      height: height,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: scannerGreen.withOpacity(0.25),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: scannerDarkGreen.withOpacity(0.06),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: _selectedImageBytes == null
            ? Container(
                color: scannerMint,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.add_a_photo_rounded,
                        color: scannerGreen,
                        size: 43,
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Upload Your Food Image',
                      style: TextStyle(
                        color: scannerDarkGreen,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      'Your meal preview will appear here',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              )
            : Stack(
                fit: StackFit.expand,
                children: [
                  Image.memory(
                    _selectedImageBytes!,
                    fit: BoxFit.contain,
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: IconButton(
                      onPressed: _isLoading
                          ? null
                          : () {
                              setState(() {
                                _selectedImage = null;
                                _selectedImageBytes = null;
                              });
                            },
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.red,
                      ),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildUploadButtons() {
    return Column(
      children: [
        _uploadButton(
          title: 'Take a Photo',
          subtitle: 'Capture your meal using camera',
          icon: Icons.camera_alt_rounded,
          onTap: () => _pickImage(_cameraService.captureImage),
          filled: true,
        ),
        const SizedBox(height: 12),
        _uploadButton(
          title: 'Choose from Gallery',
          subtitle: 'Upload an existing food image',
          icon: Icons.photo_library_rounded,
          onTap: () => _pickImage(_cameraService.pickFromGallery),
          filled: false,
        ),
      ],
    );
  }

  Widget _uploadButton({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
    required bool filled,
  }) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: _isLoading ? null : onTap,
        style: OutlinedButton.styleFrom(
          backgroundColor: filled ? scannerDarkGreen : Colors.white,
          foregroundColor: filled ? Colors.white : scannerDarkGreen,
          side: BorderSide(
            color: filled ? scannerDarkGreen : scannerGreen,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(17),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 26),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11,
                      color: filled ? Colors.white70 : Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, size: 15),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalyseButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: _selectedImage == null || _isLoading
            ? null
            : _detectFood,
        style: ElevatedButton.styleFrom(
          backgroundColor: scannerGreen,
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.grey.shade300,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(17),
          ),
          elevation: 3,
        ),
        child: _isLoading
            ? const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 21,
                    height: 21,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.5,
                    ),
                  ),
                  SizedBox(width: 12),
                  Text(
                    'Analysing your meal...',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.auto_awesome_rounded),
                  SizedBox(width: 10),
                  Text(
                    'Analyse Calories',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildInstructions() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: scannerMint,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.lightbulb_outline_rounded,
                color: scannerGreen,
              ),
              SizedBox(width: 9),
              Text(
                'Tips for better results',
                style: TextStyle(
                  color: scannerDarkGreen,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          _tip('Keep the entire plate visible.'),
          _tip('Use clear and well-lit photos.'),
          _tip('Avoid covering food items.'),
          _tip('Capture the plate from above.'),
          const SizedBox(height: 10),
          const Text(
            'Nutrition values are AI-generated estimates.',
            style: TextStyle(
              color: scannerDarkGreen,
              fontSize: 11,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tip(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_rounded,
            color: scannerGreen,
            size: 17,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: scannerDarkGreen,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

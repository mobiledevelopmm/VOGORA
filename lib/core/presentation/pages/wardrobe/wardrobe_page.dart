
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../data/services/wardrobe_service.dart';
import '../../../data/services/clothing_classifier_service.dart';
import '../auth/cubit/auth_cubit.dart';
import '../auth/widgets/fashion_background.dart';

class WardrobePage extends StatefulWidget {
  const WardrobePage({super.key});

  @override
  State<WardrobePage> createState() => _WardrobePageState();
}

class _WardrobePageState extends State<WardrobePage> {
  static const Color darkBrown = Color(0xFF29211F);
  static const Color berry = Color(0xFF8D5365);
  static const Color softPink = Color(0xFFF2E5E8);

  final ImagePicker _picker = ImagePicker();
  final WardrobeService _wardrobeService = WardrobeService();
  final ClothingClassifierService _classifier =
  ClothingClassifierService();

  String selectedCategory = 'Shirt';

  File? selectedImage;
  bool isLoadingMatching = false;

  List<Map<String, dynamic>> matchingClothes = [];

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        imageQuality: 85,
      );

      if (image == null || !mounted) return;

      setState(() {
        selectedImage = File(image.path);
        matchingClothes = [];
      });

      await _loadMatchingClothes();
    } catch (e) {
      if (!mounted) return;
      _showMessage('Unable to select image: $e');
    }
  }

  Future<bool> _showCategorySuggestion(
      String detectedCategory,
      ) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Check Your Selection',
            style: TextStyle(
              color: darkBrown,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'This photo looks like $detectedCategory.\n\n'
                'Would you like to switch to $detectedCategory?',
            style: const TextStyle(color: darkBrown),
          ),
          actions: [
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () {
                      Navigator.pop(dialogContext, false);
                    },
                    child: const Text(
                      'Cancel',
                      style: TextStyle(color: darkBrown),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: berry,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      Navigator.pop(dialogContext, true);
                    },
                    child: Text('Switch to $detectedCategory'),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );

    return result ?? false;
  }

  Future<void> _loadMatchingClothes() async {
    final image = selectedImage;

    if (image == null) return;

    final gender = context.read<AuthCubit>().state.userGender;
    final userId = FirebaseAuth.instance.currentUser?.uid;

    debugPrint(
      'Firebase Project: ${Firebase.app().options.projectId}',
    );
    debugPrint('Current User: $userId');
    debugPrint('Selected Category: $selectedCategory');

    if (userId == null) {
      _showMessage('Please login again.');
      return;
    }

    if (gender == null || gender.isEmpty) {
      _showMessage('Unable to load your gender information.');
      return;
    }

    setState(() {
      isLoadingMatching = true;
      matchingClothes = [];
    });

    try {
      // Step 1: Classify uploaded image.
      final predictedCategory =
      await _classifier.classifyImage(image);

      if (!mounted) return;

      debugPrint('Predicted Category: $predictedCategory');

      // Step 2: Check prediction.
      if (predictedCategory == null ||
          predictedCategory.trim().isEmpty) {
        _showMessage(
          'Unable to recognize clothing. Please try another photo.',
        );
        return;
      }

      // Step 3: Normalize AI prediction.
      final normalizedPrediction =
      predictedCategory.trim().toLowerCase();

      String? detectedCategory;

      if (normalizedPrediction == 'pants') {
        detectedCategory = 'Pants';
      } else if (normalizedPrediction == 'shirt') {
        detectedCategory = 'Shirt';
      }

      if (detectedCategory == null) {
        debugPrint(
          'Unknown category prediction: $predictedCategory',
        );

        _showMessage(
          'Unable to recognize clothing category. Please try another photo.',
        );
        return;
      }

      // Step 4: Suggest switching if categories do not match.
      if (detectedCategory != selectedCategory) {
        final shouldSwitch =
        await _showCategorySuggestion(detectedCategory);

        if (!mounted) return;

        if (!shouldSwitch) {
          return;
        }

        setState(() {
          selectedCategory = detectedCategory!;
        });

        debugPrint(
          'Category switched to: $selectedCategory',
        );
      }

      // Step 5: Load matching clothes.
      final result = await _wardrobeService.getMatchingClothes(
        gender: gender,
        uploadedCategory: selectedCategory,
      );

      if (!mounted) return;

      setState(() {
        matchingClothes = result;
      });

      debugPrint('Matching clothes found: ${result.length}');

      if (result.isEmpty) {
        _showMessage('No matching clothes available.');
      }
    } catch (e, stackTrace) {
      debugPrint('Wardrobe error: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      setState(() {
        matchingClothes = [];
      });

      _showMessage('Unable to process image: $e');
    } finally {
      if (mounted) {
        setState(() {
          isLoadingMatching = false;
        });
      }
    }
  }

  void _removePhoto() {
    setState(() {
      selectedImage = null;
      matchingClothes = [];
    });

    _showMessage('Photo removed.');
  }

  void _showImageOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Upload $selectedCategory Photo',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: darkBrown,
                ),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(
                  Icons.camera_alt_outlined,
                  color: berry,
                ),
                title: const Text('Take a Photo'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.photo_library_outlined,
                  color: berry,
                ),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget _categoryButton(String category) {
    final isSelected = selectedCategory == category;

    return Expanded(
      child: GestureDetector(
        onTap: isLoadingMatching
            ? null
            : () {
          setState(() {
            selectedCategory = category;
            selectedImage = null;
            matchingClothes = [];
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(
            color: isSelected ? berry : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected ? berry : Colors.black12,
            ),
          ),
          child: Center(
            child: Text(
              category,
              style: TextStyle(
                color: isSelected ? Colors.white : darkBrown,
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: darkBrown,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 13,
            color: darkBrown.withValues(alpha: 0.65),
          ),
        ),
      ],
    );
  }

  Widget _buildPhotoCard() {
    return Container(
      width: double.infinity,
      height: 260,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: berry.withValues(alpha: 0.35),
          width: 1.5,
        ),
      ),
      child: selectedImage == null
          ? InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: isLoadingMatching ? null : _showImageOptions,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: const BoxDecoration(
                color: softPink,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.add_photo_alternate_outlined,
                size: 38,
                color: berry,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Upload $selectedCategory Photo',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: darkBrown,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Camera or Gallery',
              style: TextStyle(color: Colors.black54),
            ),
          ],
        ),
      )
          : ClipRRect(
        borderRadius: BorderRadius.circular(19),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.file(
              selectedImage!,
              fit: BoxFit.contain,
            ),
            if (isLoadingMatching)
              Container(
                color: Colors.black26,
                child: const Center(
                  child: CircularProgressIndicator(
                    color: Colors.white,
                  ),
                ),
              ),
            Positioned(
              top: 10,
              right: 10,
              child: IconButton(
                onPressed:
                isLoadingMatching ? null : _removePhoto,
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white,
                ),
                icon: const Icon(
                  Icons.close,
                  color: Colors.red,
                ),
                tooltip: 'Remove Photo',
              ),
            ),
            Positioned(
              bottom: 10,
              right: 10,
              child: TextButton.icon(
                onPressed: isLoadingMatching
                    ? null
                    : _showImageOptions,
                style: TextButton.styleFrom(
                  backgroundColor: Colors.white,
                ),
                icon: const Icon(
                  Icons.edit_outlined,
                  color: berry,
                ),
                label: const Text(
                  'Change Photo',
                  style: TextStyle(color: berry),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMatchingClothes() {
    if (isLoadingMatching) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: CircularProgressIndicator(color: berry),
        ),
      );
    }

    if (selectedImage == null) {
      return _emptyMessage(
        Icons.style_outlined,
        'Choose a clothing photo to see matching suggestions.',
      );
    }

    if (matchingClothes.isEmpty) {
      return _emptyMessage(
        Icons.style_outlined,
        'No matching clothes available.',
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: matchingClothes.length,
      gridDelegate:
      const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      itemBuilder: (context, index) {
        final item = matchingClothes[index];
        final imageURL = item['imageURL']?.toString() ?? '';

        return ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.network(
            imageURL,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Container(
              color: softPink,
              child: const Icon(
                Icons.broken_image_outlined,
                color: berry,
                size: 35,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _emptyMessage(IconData icon, String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 25),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(icon, size: 38, color: berry),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: darkBrown,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _classifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FashionBackground(
      overlayOpacity: 0.82,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'My Wardrobe',
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                  color: darkBrown,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Find clothes that match your style.',
                style: TextStyle(
                  fontSize: 14,
                  color: darkBrown.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 28),
              _sectionTitle(
                'Add Your Clothes',
                'Choose the clothing category first.',
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _categoryButton('Shirt'),
                  const SizedBox(width: 12),
                  _categoryButton('Pants'),
                ],
              ),
              const SizedBox(height: 18),
              _buildPhotoCard(),
              const SizedBox(height: 30),
              _sectionTitle(
                'Matching Clothes',
                selectedCategory == 'Shirt'
                    ? 'Pants to match your shirt.'
                    : 'Shirts to match your pants.',
              ),
              const SizedBox(height: 14),
              _buildMatchingClothes(),
            ],
          ),
        ),
      ),
    );
  }
}


import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../auth/cubit/auth_cubit.dart';
import '../auth/widgets/fashion_background.dart';
import 'cubit/wardrobe_cubit.dart';

class WardrobePage extends StatelessWidget {
  const WardrobePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => WardrobeCubit(),
      child: const _WardrobeView(),
    );
  }
}

class _WardrobeView extends StatelessWidget {
  const _WardrobeView();

  static const Color darkBrown = Color(0xFF29211F);
  static const Color berry = Color(0xFF8D5365);
  static const Color softPink = Color(0xFFF2E5E8);
  static const Color cream = Color(0xFFFFFCF8);

  // Pick image from camera or gallery.
  Future<void> _pickImage(
      BuildContext context,
      ImageSource source,
      ) async {
    final userId = FirebaseAuth.instance.currentUser?.uid;

    if (userId == null) {
      _showMessage(context, 'Please login again.');
      return;
    }

    final gender = context.read<AuthCubit>().state.userGender;

    if (gender == null || gender.isEmpty) {
      _showMessage(
        context,
        'Unable to load your gender information.',
      );
      return;
    }

    await context.read<WardrobeCubit>().pickImage(
      source: source,
      gender: gender,
    );
  }

  // Show message.
  void _showMessage(BuildContext context, String message) {
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // Category confirmation dialog.
  Future<void> _showCategorySuggestion(
      BuildContext context,
      String detectedCategory,
      ) async {
    // Display Pant instead of Pants in the UI.
    final displayCategory = detectedCategory.toLowerCase() == 'pants'
        ? 'Pant'
        : detectedCategory;

    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black54,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: cream,
          elevation: 8,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 28,
            vertical: 24,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: const BoxDecoration(
                      color: softPink,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.checkroom_rounded,
                      color: berry,
                      size: 34,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Check Your Selection',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: darkBrown,
                    ),
                  ),
                  const SizedBox(height: 16),
                  RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: const TextStyle(
                        fontSize: 16,
                        height: 1.5,
                        color: darkBrown,
                      ),
                      children: [
                        const TextSpan(
                          text: 'This photo looks like ',
                        ),
                        TextSpan(
                          text: displayCategory,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: berry,
                          ),
                        ),
                        const TextSpan(text: '.'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Would you like to use $displayCategory?',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.4,
                      color: darkBrown.withValues(alpha: 0.75),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: () {
                            Navigator.pop(dialogContext, false);
                          },
                          style: TextButton.styleFrom(
                            foregroundColor: darkBrown,
                            minimumSize: const Size(0, 48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text(
                            'Cancel',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(dialogContext, true);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: berry,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            minimumSize: const Size(0, 48),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'Use $displayCategory',
                              maxLines: 1,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (!context.mounted) return;

    context.read<WardrobeCubit>().confirmCategorySwitch(
      result ?? false,
    );
  }

  // Camera and gallery options.
  void _showImageOptions(
      BuildContext context,
      WardrobeState state,
      ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Upload ${state.selectedCategory} Photo',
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
                  Navigator.pop(sheetContext);
                  _pickImage(context, ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.photo_library_outlined,
                  color: berry,
                ),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pickImage(context, ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // Category selection button.
  Widget _categoryButton(
      BuildContext context,
      WardrobeState state,
      String category,
      ) {
    final isSelected = state.selectedCategory == category;

    return Expanded(
      child: GestureDetector(
        onTap: state.isLoadingMatching
            ? null
            : () {
          context.read<WardrobeCubit>().selectCategory(category);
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

  // Section title.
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

  // Uploaded photo card.
  Widget _buildPhotoCard(
      BuildContext context,
      WardrobeState state,
      ) {
    final selectedImage = state.selectedImage;
    final isLoading = state.isLoadingMatching;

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
        onTap: isLoading
            ? null
            : () => _showImageOptions(context, state),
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
              'Upload ${state.selectedCategory} Photo',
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
              selectedImage,
              fit: BoxFit.contain,
            ),
            if (isLoading)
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
                onPressed: isLoading
                    ? null
                    : () {
                  context.read<WardrobeCubit>().removePhoto();
                },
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
                onPressed: isLoading
                    ? null
                    : () => _showImageOptions(context, state),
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

  // Empty state.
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

  // Matching clothes.
  Widget _buildMatchingClothes(WardrobeState state) {
    if (state.isLoadingMatching) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: CircularProgressIndicator(color: berry),
        ),
      );
    }

    if (state.selectedImage == null) {
      return _emptyMessage(
        Icons.style_outlined,
        'Choose a clothing photo to see matching suggestions.',
      );
    }

    if (state.matchingClothes.isEmpty) {
      return _emptyMessage(
        Icons.style_outlined,
        'No matching clothes available.',
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: state.matchingClothes.length,
      gridDelegate:
      const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      itemBuilder: (context, index) {
        final item = state.matchingClothes[index];
        final imageURL = item['imageURL']?.toString() ?? '';

        return ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.network(
            imageURL,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                color: softPink,
                child: const Icon(
                  Icons.broken_image_outlined,
                  color: berry,
                  size: 35,
                ),
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<WardrobeCubit, WardrobeState>(
      listenWhen: (previous, current) {
        return previous.errorMessage != current.errorMessage ||
            previous.successMessage != current.successMessage ||
            (!previous.awaitingCategoryConfirmation &&
                current.awaitingCategoryConfirmation);
      },
      listener: (context, state) {
        if (state.errorMessage != null) {
          _showMessage(context, state.errorMessage!);
        }

        if (state.successMessage != null) {
          _showMessage(context, state.successMessage!);
        }

        if (state.awaitingCategoryConfirmation &&
            state.detectedCategory != null) {
          _showCategorySuggestion(
            context,
            state.detectedCategory!,
          );
        }
      },
      child: BlocBuilder<WardrobeCubit, WardrobeState>(
        builder: (context, state) {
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
                        fontSize: 25,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 3,
                        color: berry,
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
                        _categoryButton(context, state, 'Shirt'),
                        const SizedBox(width: 12),
                        _categoryButton(context, state, 'Pant'),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _buildPhotoCard(context, state),
                    const SizedBox(height: 30),
                    _sectionTitle(
                      'Matching Clothes',
                      state.selectedCategory == 'Shirt'
                          ? 'Pant to match your shirt.'
                          : 'Shirt to match your pant.',
                    ),
                    const SizedBox(height: 14),
                    _buildMatchingClothes(state),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

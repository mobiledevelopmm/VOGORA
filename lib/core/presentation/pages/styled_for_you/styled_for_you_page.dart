
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:untitled/core/presentation/pages/styled_for_you/cubit/styled_for_you_cubit.dart';

import '../../../data/datasources/services/outfit_service.dart';
import '../../../data/models/outfit_item_model.dart';
import '../auth/widgets/fashion_background.dart';

class StyledForYouPage extends StatelessWidget {
  final String gender;
  final String? initialCategory;

  const StyledForYouPage({
    super.key,
    required this.gender,
    this.initialCategory,
  });

  static const Color coral = Color(0xFFFF5E62);
  static const Color berry = Color(0xFF91475B);
  static const Color espresso = Color(0xFF29211F);

  // Open outfit image in full-screen dialog.
  void _openImage(
      BuildContext context,
      OutfitItem outfit,
      ) {
    // Get the existing Cubit from StyledForYouPage.
    final cubit = context.read<StyledForYouCubit>();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return BlocProvider.value(
          value: cubit,
          child: Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.all(15),
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: InteractiveViewer(
                    child: Image.network(
                      outfit.imageURL,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) {
                        return const SizedBox(
                          height: 250,
                          child: Center(
                            child: Icon(
                              Icons.broken_image,
                              color: berry,
                              size: 40,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                // Close button
                Positioned(
                  top: 8,
                  right: 8,
                  child: IconButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                    },
                    icon: const Icon(
                      Icons.close,
                      color: Colors.white,
                    ),
                  ),
                ),

                // Save button
                Positioned(
                  top: 12,
                  left: 12,
                  child: _buildHeartButton(
                    dialogContext,
                    outfit,
                    size: 32,
                    iconSize: 18,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Heart button for saving and removing outfits.
  Widget _buildHeartButton(
      BuildContext context,
      OutfitItem outfit, {
        double size = 34,
        double iconSize = 19,
      }) {
    return BlocBuilder<StyledForYouCubit, StyledForYouState>(
      buildWhen: (previous, current) {
        return previous.savedOutfitIds !=
            current.savedOutfitIds;
      },
      builder: (context, state) {
        final isSaved =
        state.savedOutfitIds.contains(outfit.id);

        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.94),
            shape: BoxShape.circle,
          ),
          child: IconButton(
            padding: EdgeInsets.zero,
            onPressed: () {
              context
                  .read<StyledForYouCubit>()
                  .toggleSaved(outfit);
            },
            icon: Icon(
              isSaved
                  ? Icons.favorite
                  : Icons.favorite_border,
              color: isSaved ? coral : berry,
              size: iconSize,
            ),
          ),
        );
      },
    );
  }

  // Category filter chips.
  Widget _buildCategoryFilters(BuildContext context) {
    return BlocBuilder<StyledForYouCubit, StyledForYouState>(
      buildWhen: (previous, current) {
        return previous.selectedCategory !=
            current.selectedCategory;
      },
      builder: (context, state) {
        return SizedBox(
          height: 46,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(
              horizontal: 18,
            ),
            scrollDirection: Axis.horizontal,
            itemCount: StyledForYouCubit.categories.length,
            separatorBuilder: (_, _) {
              return const SizedBox(width: 9);
            },
            itemBuilder: (context, index) {
              final category =
              StyledForYouCubit.categories[index];

              final isSelected =
                  state.selectedCategory == category;

              return ChoiceChip(
                label: Text(category),
                selected: isSelected,
                showCheckmark: false,
                onSelected: (_) {
                  context
                      .read<StyledForYouCubit>()
                      .selectCategory(category);
                },
                backgroundColor: Colors.white,
                selectedColor: berry,
                side: BorderSide(
                  color: isSelected
                      ? berry
                      : const Color(0xFFE6D7D5),
                ),
                labelStyle: TextStyle(
                  color: isSelected
                      ? Colors.white
                      : espresso,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
              );
            },
          ),
        );
      },
    );
  }

  // Individual outfit card.
  Widget _buildOutfitCard(
      BuildContext context,
      OutfitItem outfit,
      ) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: GestureDetector(
        onTap: () {
          _openImage(context, outfit);
        },
        child: Image.network(
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) {
              return child;
            }

            return _buildImagePlaceholder();
          },
          outfit.imageURL,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) {
            return const ColoredBox(
              color: Color(0xFFF1D8D8),
              child: Icon(
                Icons.broken_image,
                color: berry,
              ),
            );
          },
        ),
      ),
    );
  }

  // Outfit image grid.
  Widget _buildImageGrid(
      BuildContext context,
      List<OutfitItem> outfits,
      ) {
    if (outfits.isEmpty) {
      return const Center(
        child: Text(
          'No outfits available yet.',
          style: TextStyle(
            color: espresso,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(
        18,
        15,
        18,
        25,
      ),
      itemCount: outfits.length,
      gridDelegate:
      const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 13,
        mainAxisSpacing: 15,
        childAspectRatio: 0.68,
      ),
      itemBuilder: (context, index) {
        return _buildOutfitCard(
          context,
          outfits[index],
        );
      },
    );
  }

  // Loading, error and outfit content.
  Widget _buildOutfitContent(BuildContext context) {
    return BlocBuilder<StyledForYouCubit, StyledForYouState>(
      builder: (context, state) {
        if (state.isLoading) {
          return const Center(
            child: CircularProgressIndicator(
              color: berry,
            ),
          );
        }

        if (state.errorMessage != null) {
          debugPrint(
            'Styled For You Error: ${state.errorMessage}',
          );

          return const Center(
            child: Text(
              'Something went wrong. Please try again.',
              style: TextStyle(color: espresso),
            ),
          );
        }

        final outfits = context
            .read<StyledForYouCubit>()
            .filteredOutfits;

        return _buildImageGrid(context, outfits);
      },
    );
  }

  // Main page UI.
  Widget _buildPage(BuildContext context) {
    return BlocListener<StyledForYouCubit, StyledForYouState>(
      listenWhen: (previous, current) {
        return previous.message != current.message &&
            current.message != null;
      },
      listener: (context, state) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.message!),
          ),
        );

        context
            .read<StyledForYouCubit>()
            .clearMessage();
      },
      child: FashionBackground(
        overlayOpacity: 0.88,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Page header
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    12,
                    15,
                    20,
                    8,
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: berry,
                        ),
                      ),
                      const Expanded(
                        child: Text(
                          'Styled For You',
                          style: TextStyle(
                            color: espresso,
                            fontSize: 25,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Subtitle
                const Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 20,
                  ),
                  child: Text(
                    'Discover outfits that match your style.',
                    style: TextStyle(
                      color: Color(0xFF796B65),
                      fontSize: 13,
                    ),
                  ),
                ),

                const SizedBox(height: 17),

                // Category filters
                _buildCategoryFilters(context),

                const SizedBox(height: 8),

                // Outfit grid
                Expanded(
                  child: _buildOutfitContent(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImagePlaceholder() {
    return Container(
      color: const Color(0xFFF7E9E7),
      alignment: Alignment.center,
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(
            color: Color(0xFF91475B),
            strokeWidth: 2.5,
          ),
          SizedBox(height: 10),
          Text(
            'Loading...',
            style: TextStyle(
              color: Color(0xFF91475B),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = StyledForYouCubit(
          outfitService: OutfitService(
            FirebaseFirestore.instance,
          ),
        );

        if (initialCategory != null &&
            StyledForYouCubit.categories
                .contains(initialCategory)) {
          cubit.selectCategory(initialCategory!);
        }

        cubit.loadOutfits(gender);

        return cubit;
      },
      child: Builder(
        builder: (context) {
          return _buildPage(context);
        },
      ),
    );
  }
}

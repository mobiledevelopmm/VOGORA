
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:untitled/core/data/services/style_profile_service.dart';
import 'package:untitled/core/presentation/pages/my_style_profile_page/my_style_profile_page.dart';

import '../auth/cubit/auth_cubit.dart';
import '../auth/widgets/fashion_background.dart';
import 'package:untitled/core/data/datasources/services/outfit_service.dart';
import 'package:untitled/core/data/models/outfit_item_model.dart';

import '../auth/cubit/auth_cubit.dart';
import '../auth/widgets/fashion_background.dart';
import '../choose undertone/choose_undertone_page.dart';
import '../styled_for_you/styled_for_you_page.dart';
import '../trending_styles/trending_styles_page.dart';

class HomePage extends StatelessWidget {
  final VoidCallback onOpenProfile;

  const HomePage({
    super.key,
    required this.onOpenProfile,
  });

  static const Color coral = Color(0xFFFF5E62);
  static const Color berry = Color(0xFF91475B);
  static const Color espresso = Color(0xFF29211F);
  static const Color secondary = Color(0xFF6F625D);

  static const List<Map<String, String>> trendingCategories = [
    {
      'title': 'Blokecore',
      'folder': 'blokecore',
      'subtitle': 'Sport-inspired street fashion',
    },
    {
      'title': 'Modern Preppy',
      'folder': 'Modern_Preppy',
      'subtitle': 'Classic and modern fashion',
    },
  ];

  void _openCollection(
      BuildContext context, {
        required bool isTrending,
        String? category,
      }) {
    final gender =
        context.read<AuthCubit>().state.userGender ?? 'Female';

    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(
        builder: (_) {
          if (isTrending) {
            return TrendingStylesPage(gender: gender);
          }

          return StyledForYouPage(
            gender: gender,
            initialCategory: category,
          );
        },
      ),
    );
  }

  Future<void> _openMyStyle(BuildContext context) async {
    final currentGender =
        context.read<AuthCubit>().state.userGender;

    if (currentGender != 'Male' && currentGender != 'Female') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select your gender first.'),
        ),
      );
      return;
    }

    try {
      final profile = await StyleProfileService().getStyleProfile();

      if (!context.mounted) return;

      final measurements = profile?['bodyMeasurements'];

      final isComplete =
          profile != null &&
              ['Cool', 'Warm', 'Neutral'].contains(profile['undertone']) &&
              profile['bodyShape'] is String &&
              (profile['bodyShape'] as String).trim().isNotEmpty &&
              measurements is Map &&
              ['bust', 'waist', 'hip'].every((field) {
                final value = measurements[field];
                return value is num && value > 0;
              });

      if (isComplete) {
        await Navigator.of(context, rootNavigator: true).push(
          MaterialPageRoute(
            builder: (_) => const MyStyleProfilePage(),
          ),
        );
      } else {
        _showStyleJourneyDialog(context);
      }
    } catch (error) {
      debugPrint('Open My Style Error: $error');

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Unable to load your style profile. Please try again.',
          ),
        ),
      );
    }
  }

  // Show the welcome dialog before starting the style journey.

  void _showStyleJourneyDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: const Color(0xFFFFFAF5),
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 23, 22, 19),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Close button and fashion icon
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(dialogContext),
                      child: const Icon(
                        Icons.close_rounded,
                        size: 21,
                        color: secondary,
                      ),
                    ),
                  ],
                ),

                Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFFFFD6C9),
                        Color(0xFFF3B9B2),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: berry.withValues(alpha: 0.12),
                        blurRadius: 14,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.checkroom_rounded,
                    size: 39,
                    color: berry,
                  ),
                ),

                const SizedBox(height: 17),

                const Text(
                  'LET’S GET TO KNOW YOUR STYLE',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.4,
                    color: berry,
                  ),
                ),

                const SizedBox(height: 9),

                const Text(
                  'Let’s Discover Your Style',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: espresso,
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  'Everyone has a unique style. Tell us a little '
                      'about yourself so we can find outfits that '
                      'suit your look and body shape.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.6,
                    color: secondary,
                  ),
                ),

                const SizedBox(height: 21),

                // Journey steps
                _journeyStep(
                  icon: Icons.palette_outlined,
                  title: 'Choose Your Undertone',
                  subtitle: 'Find the colors that complement your skin.',
                ),

                const SizedBox(height: 14),

                _journeyStep(
                  icon: Icons.straighten_rounded,
                  title: 'Enter Your Measurements',
                  subtitle: 'Tell us your body measurements.',
                ),

                const SizedBox(height: 14),

                _journeyStep(
                  icon: Icons.checkroom_outlined,
                  title: 'Discover Your Style',
                  subtitle: 'Explore outfits suited to your body shape.',
                ),

                const SizedBox(height: 23),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);

                      Navigator.of(
                        context,
                        rootNavigator: true,
                      ).push(
                        MaterialPageRoute(
                          builder: (_) =>
                          const ChooseUndertonePage(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: berry,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Continue My Style Journey',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 17,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 7),

                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  style: TextButton.styleFrom(
                    foregroundColor: secondary,
                  ),
                  child: const Text(
                    'Maybe Later',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _journeyStep({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 43,
          height: 43,
          decoration: BoxDecoration(
            color: const Color(0xFFF5E5E2),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(
            icon,
            size: 21,
            color: berry,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: espresso,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 10,
                  height: 1.4,
                  color: secondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<List<Map<String, String>>> _loadTrendingPreviews(
      String gender,
      ) async {
    final manifest =
    await AssetManifest.loadFromAssetBundle(rootBundle);

    final assets = manifest.listAssets();

    final normalizedGender =
    gender.toLowerCase() == 'male' ? 'male' : 'female';

    final List<Map<String, String>> previews = [];

    for (final category in trendingCategories) {
      final folder = category['folder']!;

      final prefix =
          'assets/images/trending/$folder/$normalizedGender/';

      final matchingAssets = assets.where((path) {
        final lowerPath = path.toLowerCase();

        return path.startsWith(prefix) &&
            (lowerPath.endsWith('.jpg') ||
                lowerPath.endsWith('.jpeg') ||
                lowerPath.endsWith('.png') ||
                lowerPath.endsWith('.webp'));
      }).toList()
        ..sort();

      if (matchingAssets.isNotEmpty) {
        previews.add({
          'title': category['title']!,
          'subtitle': category['subtitle']!,
          'image': matchingAssets.first,
        });
      }
    }

    return previews;
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;

    final double previewHeight =
    (screenHeight * 0.205).clamp(155.0, 185.0).toDouble();

    final gender =
        context.watch<AuthCubit>().state.userGender ?? 'Female';

    return FashionBackground(
      overlayOpacity: 0.84,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'VOGORA',
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 3,
                          color: berry,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Hello, Fashion Lover 👋',
                        style: TextStyle(
                          fontSize: 12,
                          color: espresso.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // Inspiration Banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(19, 17, 19, 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(23),
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFFFFD6C9),
                      Color(0xFFF3B9B2),
                      Color(0xFFE8B6B8),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: berry.withValues(alpha: 0.12),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'YOUR STYLE, YOUR STORY',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.7,
                              color: berry,
                            ),
                          ),
                          const SizedBox(height: 9),
                          const Text(
                            'Discover the Style\nThat Feels Like You.',
                            style: TextStyle(
                              fontSize: 22,
                              height: 1.2,
                              fontWeight: FontWeight.w800,
                              color: espresso,
                            ),
                          ),
                          const SizedBox(height: 7),
                          const Text(
                            'Explore outfits made for your personality.',
                            style: TextStyle(
                              fontSize: 10,
                              color: secondary,
                            ),
                          ),
                          const SizedBox(height: 13),
                          ElevatedButton(
                            onPressed: () => _openMyStyle(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: berry,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 15,
                                vertical: 10,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Explore My Style',
                                  style: TextStyle(fontSize: 11),
                                ),
                                SizedBox(width: 7),
                                Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 14,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.checkroom_rounded,
                      size: 76,
                      color: Color(0x6691475B),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 23),

              // Styled for You
              _sectionHeader(
                title: 'Styled for You',
                subtitle: 'Looks selected for your personal style',
                onSeeAll: () => _openCollection(
                  context,
                  isTrending: false,
                ),
              ),

              const SizedBox(height: 12),

              SizedBox(
                height: previewHeight,
                child: StreamBuilder<List<OutfitItem>>(
                  stream: OutfitService(FirebaseFirestore.instance)
                      .getOutfits(
                    gender: gender,
                    type: 'styled_for_you',
                  ),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(color: berry),
                      );
                    }

                    if (snapshot.hasError) {
                      return const Center(
                        child: Text(
                          'Unable to load outfits',
                          style: TextStyle(color: secondary),
                        ),
                      );
                    }

                    final outfits = snapshot.data ?? [];

                    final casual = outfits.where(
                          (outfit) =>
                      outfit.category.trim().toLowerCase() ==
                          'casual',
                    ).toList();

                    final korean = outfits.where(
                          (outfit) =>
                      outfit.category.trim().toLowerCase() ==
                          'korean',
                    ).toList();

                    final previewOutfits = <OutfitItem>[];

                    if (casual.isNotEmpty) {
                      previewOutfits.add(casual.first);
                    }

                    if (korean.isNotEmpty) {
                      previewOutfits.add(korean.first);
                    }

                    if (previewOutfits.isEmpty) {
                      return const Center(
                        child: Text(
                          'No outfits available',
                          style: TextStyle(color: secondary),
                        ),
                      );
                    }

                    return ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: previewOutfits.length,
                      separatorBuilder: (_, _) =>
                      const SizedBox(width: 13),
                      itemBuilder: (context, index) {
                        final outfit = previewOutfits[index];

                        return _PreviewCard(
                          title: outfit.category,
                          subtitle: outfit.description,
                          imageUrl: outfit.imageURL,
                          onTap: () => _openCollection(
                            context,
                            isTrending: false,
                            category: outfit.category,
                          ),
                        );
                      },
                    );
                  },
                ),
              ),

              const SizedBox(height: 22),

              // Trending Styles
              _sectionHeader(
                title: 'Trending Styles',
                subtitle: 'Popular looks and fashion inspiration',
                onSeeAll: () => _openCollection(
                  context,
                  isTrending: true,
                ),
              ),

              const SizedBox(height: 12),

              SizedBox(
                height: previewHeight,
                child: FutureBuilder<List<Map<String, String>>>(
                  future: _loadTrendingPreviews(gender),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: berry,
                        ),
                      );
                    }

                    if (snapshot.hasError) {
                      return const Center(
                        child: Text(
                          'Unable to load trending styles',
                          style: TextStyle(color: secondary),
                        ),
                      );
                    }

                    final previews = snapshot.data ?? [];

                    if (previews.isEmpty) {
                      return const Center(
                        child: Text(
                          'No trending images available',
                          style: TextStyle(color: secondary),
                        ),
                      );
                    }

                    return ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: previews.length,
                      separatorBuilder: (_, _) =>
                      const SizedBox(width: 13),
                      itemBuilder: (context, index) {
                        final item = previews[index];

                        return _AssetPreviewCard(
                          title: item['title']!,
                          subtitle: item['subtitle']!,
                          imagePath: item['image']!,
                          onTap: () => _openCollection(
                            context,
                            isTrending: true,
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionHeader({
    required String title,
    required String subtitle,
    required VoidCallback onSeeAll,
  }) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: espresso,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 10,
                  color: secondary,
                ),
              ),
            ],
          ),
        ),
        TextButton(
          onPressed: onSeeAll,
          style: TextButton.styleFrom(
            foregroundColor: coral,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Row(
            children: [
              Text(
                'See All',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              SizedBox(width: 4),
              Icon(Icons.arrow_forward_ios_rounded, size: 12),
            ],
          ),
        ),
      ],
    );
  }
}

// Styled for You network image card
class _PreviewCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String imageUrl;
  final VoidCallback onTap;

  const _PreviewCard({
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 190,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: const Color(0xFFF1D8D8),
                    child: const Icon(
                      Icons.checkroom_rounded,
                      size: 45,
                      color: HomePage.berry,
                    ),
                  );
                },
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Color(0xCC29211F),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 14,
                right: 12,
                bottom: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Trending Styles local asset card
class _AssetPreviewCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String imagePath;
  final VoidCallback onTap;

  const _AssetPreviewCard({
    required this.title,
    required this.subtitle,
    required this.imagePath,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 190,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                imagePath,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: const Color(0xFFF1D8D8),
                    child: const Icon(
                      Icons.checkroom_rounded,
                      size: 45,
                      color: HomePage.berry,
                    ),
                  );
                },
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Color(0xCC29211F),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 14,
                right: 12,
                bottom: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

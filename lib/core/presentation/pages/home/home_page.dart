
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';

import 'package:untitled/core/presentation/pages/home/subs/choose%20undertone/choose_undertone_page.dart';
import 'package:untitled/core/presentation/pages/home/subs/styled_for_you/styled_for_you_page.dart';
import 'package:untitled/core/presentation/pages/home/subs/trending_styles/trending_styles_page.dart';

import '../auth/cubit/auth_cubit.dart';
import '../auth/widgets/fashion_background.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:untitled/core/data/datasources/services/outfit_service.dart';
import 'package:untitled/core/data/models/outfit_item_model.dart';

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

  void _openUndertonePage(BuildContext context) {
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(
        builder: (_) => const ChooseUndertonePage(),
      ),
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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: const Color(0xFFF1D8D8),
                    child: IconButton(
                      onPressed: onOpenProfile,
                      icon: const Icon(
                        Icons.person_outline_rounded,
                        color: berry,
                        size: 22,
                      ),
                    ),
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
                            onPressed: () =>
                                _openUndertonePage(context),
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
                  stream: OutfitService(FirebaseFirestore.instance).getOutfits(
                    gender: gender,
                    type: 'styled_for_you',
                  ),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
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
                      outfit.category.trim().toLowerCase() == 'casual',
                    ).toList();

                    final korean = outfits.where(
                          (outfit) =>
                      outfit.category.trim().toLowerCase() == 'korean',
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
                      separatorBuilder: (_, _) => const SizedBox(width: 13),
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

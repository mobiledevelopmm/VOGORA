
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../auth/widgets/fashion_background.dart';

class TrendingStylesPage extends StatefulWidget {
  final String gender;

  const TrendingStylesPage({
    super.key,
    required this.gender,
  });

  @override
  State<TrendingStylesPage> createState() =>
      _TrendingStylesPageState();
}

class _TrendingStylesPageState
    extends State<TrendingStylesPage> {

  static const Color berry = Color(0xFF91475B);
  static const Color espresso = Color(0xFF29211F);

  final List<Map<String, String>> categories = [
    {
      'name': 'Blokecore',
      'folder': 'blokecore',
    },
    {
      'name': 'Modern Preppy',
      'folder': 'Modern_Preppy',
    },
    {
      'name': 'Romantic Chic',
      'folder': 'Romantic_Chic',
    },
    {
      'name': 'Plaid Revival',
      'folder': 'Plaid Revival',
    },
    {
      'name': 'Maximalist Chic',
      'folder': 'Maximalist_Chic',
    },
  ];

  List<String> imagePaths = [];

  bool isLoading = true;

  String selectedCategory = 'All';

  String get selectedGender =>
      widget.gender.trim().toLowerCase() == 'male'
          ? 'male'
          : 'female';

  @override
  void initState() {
    super.initState();
    _loadTrendingImages();
  }

  Future<void> _loadTrendingImages() async {
    try {
      final manifest =
      await AssetManifest.loadFromAssetBundle(rootBundle);

      final allAssets = manifest.listAssets();

      final List<String> images = [];

      for (final category in categories) {
        final folder = category['folder']!;

        final prefix =
            'assets/images/trending/$folder/$selectedGender/';

        final categoryImages = allAssets.where((path) {
          final lower = path.toLowerCase();

          return path.startsWith(prefix) &&
              (lower.endsWith('.jpg') ||
                  lower.endsWith('.jpeg') ||
                  lower.endsWith('.png') ||
                  lower.endsWith('.webp'));
        }).toList();

        categoryImages.sort();

        images.addAll(categoryImages);
      }

      if (!mounted) return;

      setState(() {
        imagePaths = images;
        isLoading = false;
      });

      debugPrint('TRENDING GENDER: $selectedGender');
      debugPrint('TRENDING TOTAL IMAGES: ${images.length}');
    } catch (e) {
      debugPrint('Trending image error: $e');

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });
    }
  }

  List<String> get filteredImages {
    if (selectedCategory == 'All') {
      return imagePaths;
    }

    final selectedFolder = categories.firstWhere(
          (category) => category['name'] == selectedCategory,
    )['folder'];

    return imagePaths.where((path) {
      return path.contains('/$selectedFolder/');
    }).toList();
  }

  void _openImage(String path) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(15),
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: InteractiveViewer(
                child: Image.asset(
                  path,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            Positioned(
              right: 8,
              top: 8,
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(
                  Icons.close,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryFilters() {
    final categoryNames = [
      'All',
      ...categories.map((category) => category['name']!),
    ];

    return SizedBox(
      height: 46,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        scrollDirection: Axis.horizontal,
        itemCount: categoryNames.length,
        separatorBuilder: (_, _) =>
        const SizedBox(width: 9),
        itemBuilder: (context, index) {
          final category = categoryNames[index];
          final isSelected = selectedCategory == category;

          return ChoiceChip(
            label: Text(category),
            selected: isSelected,
            showCheckmark: false,
            onSelected: (_) {
              setState(() {
                selectedCategory = category;
              });
            },
            backgroundColor: Colors.white,
            selectedColor: berry,
            side: BorderSide(
              color: isSelected
                  ? berry
                  : const Color(0xFFE6D7D5),
            ),
            labelStyle: TextStyle(
              color: isSelected ? Colors.white : espresso,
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
  }

  Widget _buildImageGrid() {
    final images = filteredImages;

    if (images.isEmpty) {
      return const Center(
        child: Text(
          'No trending styles available yet.',
          style: TextStyle(
            color: espresso,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(18, 15, 18, 25),
      itemCount: images.length,
      gridDelegate:
      const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 13,
        mainAxisSpacing: 15,
        childAspectRatio: 0.68,
      ),
      itemBuilder: (context, index) {
        final path = images[index];

        return GestureDetector(
          onTap: () => _openImage(path),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Image.asset(
              path,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stack) {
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
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return FashionBackground(
      overlayOpacity: 0.88,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                    12, 15, 20, 8),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: berry,
                      ),
                    ),
                    const Expanded(
                      child: Text(
                        'Trending Styles',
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

              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Explore popular looks and fresh inspiration.',
                  style: TextStyle(
                    color: Color(0xFF796B65),
                    fontSize: 13,
                  ),
                ),
              ),

              const SizedBox(height: 17),

              _buildCategoryFilters(),

              const SizedBox(height: 8),

              Expanded(
                child: isLoading
                    ? const Center(
                  child: CircularProgressIndicator(
                    color: berry,
                  ),
                )
                    : _buildImageGrid(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

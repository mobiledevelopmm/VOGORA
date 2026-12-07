
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../auth/widgets/fashion_background.dart';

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

class _TrendingStylesPageState extends State<TrendingStylesPage> {
  static const Color coral = Color(0xFFFF5E62);
  static const Color berry = Color(0xFF91475B);
  static const Color espresso = Color(0xFF29211F);

  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  final List<Map<String, String>> categories = [
    {'name': 'Blokecore', 'folder': 'blokecore'},
    {'name': 'Modern Preppy', 'folder': 'Modern_Preppy'},
    {'name': 'Romantic Chic', 'folder': 'Romantic_Chic'},
    {'name': 'Plaid Revival', 'folder': 'Plaid Revival'},
    {'name': 'Maximalist Chic', 'folder': 'Maximalist_Chic'},
  ];

  List<String> imagePaths = [];
  bool isLoading = true;
  String? loadingError;
  String selectedCategory = 'All';

  String get selectedGender =>
      widget.gender.trim().toLowerCase() == 'male'
          ? 'male'
          : 'female';

  CollectionReference<Map<String, dynamic>> get _savedCollection {
    final uid = _auth.currentUser!.uid;

    return _firestore
        .collection('users')
        .doc(uid)
        .collection('saved_outfits');
  }

  String _savedDocumentId(String path) {
    return 'trending_style_${path.replaceAll('/', '_').replaceAll('.', '_')}';
  }

  DocumentReference<Map<String, dynamic>> _savedDocument(
      String path,
      ) {
    return _savedCollection.doc(_savedDocumentId(path));
  }

  @override
  void initState() {
    super.initState();
    _loadTrendingImages();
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

  Future<void> _loadTrendingImages() async {
    debugPrint('TRENDING: Loading started');
    debugPrint('TRENDING: Gender = $selectedGender');

    try {
      final manifest =
      await AssetManifest.loadFromAssetBundle(rootBundle);

      debugPrint('TRENDING: Asset manifest loaded');

      final allAssets = manifest.listAssets();

      debugPrint('TRENDING: Total assets = ${allAssets.length}');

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

        debugPrint(
          'TRENDING: $folder = ${categoryImages.length} images',
        );

        images.addAll(categoryImages);
      }

      if (images.isEmpty) {
        debugPrint('TRENDING: No matching images found');
      }

      if (!mounted) return;

      setState(() {
        imagePaths = images;
        loadingError = null;
      });
    } catch (e, stackTrace) {
      debugPrint('TRENDING LOAD ERROR: $e');
      debugPrint('$stackTrace');

      if (!mounted) return;

      setState(() {
        loadingError = e.toString();
        imagePaths = [];
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });

        debugPrint('TRENDING: Loading finished');
      }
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

  Future<void> _toggleSaved(String path) async {
    if (_auth.currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please login to save styles.'),
        ),
      );
      return;
    }

    try {
      final docRef = _savedDocument(path);
      final doc = await docRef.get();

      if (doc.exists) {
        await docRef.delete();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Removed from Saved'),
          ),
        );
      } else {
        final category = categories.firstWhere(
              (item) => path.contains('/${item['folder']}/'),
          orElse: () => {'name': 'Trending Style'},
        );

        await docRef.set({
          'id': _savedDocumentId(path),
          'title': category['name'] ?? 'Trending Style',
          'description': 'Trending Style',
          'category': category['name'] ?? 'Trending Style',
          'gender': widget.gender,
          'type': 'trending_style',
          'source': 'trending_style',
          'assetPath': path,
          'savedAt': FieldValue.serverTimestamp(),
        });

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Added to Saved ❤️'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save style: $e'),
        ),
      );
    }
  }

  void _openImage(String path) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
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
                    frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
                      if (wasSynchronouslyLoaded || frame != null) {
                        return child;
                      }
                      return _buildImagePlaceholder();
                    },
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
              Positioned(
                top: 12,
                left: 12,
                child: _buildHeartButton(path),
              ),
              Positioned(
                right: 8,
                top: 8,
                child: IconButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  icon: const Icon(
                    Icons.close,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeartButton(String path) {
    if (_auth.currentUser == null) {
      return _heartButton(
        isSaved: false,
        onPressed: () => _toggleSaved(path),
      );
    }

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: _savedDocument(path).snapshots(),
      builder: (context, snapshot) {
        final isSaved = snapshot.data?.exists ?? false;

        return _heartButton(
          isSaved: isSaved,
          onPressed: () => _toggleSaved(path),
        );
      },
    );
  }

  Widget _heartButton({
    required bool isSaved,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        shape: BoxShape.circle,
      ),
      child: IconButton(
        padding: EdgeInsets.zero,
        onPressed: onPressed,
        icon: Icon(
          isSaved ? Icons.favorite : Icons.favorite_border,
          color: isSaved ? coral : berry,
          size: 18,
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
        separatorBuilder: (_, _) => const SizedBox(width: 9),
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
              frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
                if (wasSynchronouslyLoaded || frame != null) {
                  return child;
                }
                return _buildImagePlaceholder();
              },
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
      },
    );
  }

  Widget _buildContent() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: berry),
      );
    }

    if (loadingError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text(
            'Could not load trending images.\n$loadingError',
            textAlign: TextAlign.center,
            style: const TextStyle(color: espresso),
          ),
        ),
      );
    }

    return _buildImageGrid();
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
                padding: const EdgeInsets.fromLTRB(12, 15, 20, 8),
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
                child: _buildContent(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../data/datasources/services/outfit_service.dart';
import '../../../data/models/outfit_item_model.dart';
import '../auth/widgets/fashion_background.dart';

class StyledForYouPage extends StatefulWidget {
  final String gender;
  final String? initialCategory;

  const StyledForYouPage({
    super.key,
    required this.gender,
    this.initialCategory,
  });

  @override
  State<StyledForYouPage> createState() =>
      _StyledForYouPageState();
}

class _StyledForYouPageState extends State<StyledForYouPage> {
  static const Color coral = Color(0xFFFF5E62);
  static const Color berry = Color(0xFF91475B);
  static const Color espresso = Color(0xFF29211F);

  static const List<String> categories = [
    'All',
    'Casual',
    'Formal',
    'Korean',
    'Streetwear',
    'Sporty',
  ];

  late String selectedCategory;

  late final OutfitService _outfitService;
  late final Stream<List<OutfitItem>> _outfitsStream;

  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  void initState() {
    super.initState();

    selectedCategory = categories.contains(widget.initialCategory)
        ? widget.initialCategory!
        : 'All';

    _outfitService = OutfitService(_firestore);

    _outfitsStream = _outfitService.getOutfits(
      gender: widget.gender,
      type: 'styled_for_you',
    );
  }

  CollectionReference<Map<String, dynamic>> get _savedCollection {
    final uid = _auth.currentUser!.uid;

    return _firestore
        .collection('users')
        .doc(uid)
        .collection('saved_outfits');
  }

  DocumentReference<Map<String, dynamic>> _savedDocument(
      OutfitItem outfit,
      ) {
    return _savedCollection.doc('styled_for_you_${outfit.id}');
  }

  Future<void> _toggleSaved(OutfitItem outfit) async {
    if (_auth.currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please login to save outfits.'),
        ),
      );
      return;
    }

    try {
      final docRef = _savedDocument(outfit);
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
        await docRef.set({
          'id': outfit.id,
          'title': outfit.title,
          'description': outfit.description,
          'category': outfit.category,
          'gender': outfit.gender,
          'type': outfit.type,
          'imageURL': outfit.imageURL,
          'source': 'styled_for_you',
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
          content: Text('Could not save outfit: $e'),
        ),
      );
    }
  }

  void _openImage(OutfitItem outfit) {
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

              Positioned(
                top: 8,
                right: 8,
                child: IconButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  icon: const Icon(
                    Icons.close,
                    color: Colors.white,
                  ),
                ),
              ),

              Positioned(
                top: 12,
                left: 12,
                child: _buildHeartButton(
                  outfit,
                  size: 32,
                  iconSize: 18,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCategoryFilters() {
    return SizedBox(
      height: 46,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 9),
        itemBuilder: (context, index) {
          final category = categories[index];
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

  Widget _buildOutfitCard(OutfitItem outfit) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: GestureDetector(
        onTap: () => _openImage(outfit),
        child: Image.network(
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

  Widget _buildHeartButton(
      OutfitItem outfit, {
        double size = 34,
        double iconSize = 19,
      }) {
    if (_auth.currentUser == null) {
      return _heartButton(
        isSaved: false,
        size: size,
        iconSize: iconSize,
        onPressed: () => _toggleSaved(outfit),
      );
    }

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: _savedDocument(outfit).snapshots(),
      builder: (context, snapshot) {
        final isSaved = snapshot.data?.exists ?? false;

        return _heartButton(
          isSaved: isSaved,
          size: size,
          iconSize: iconSize,
          onPressed: () => _toggleSaved(outfit),
        );
      },
    );
  }

  Widget _heartButton({
    required bool isSaved,
    required VoidCallback onPressed,
    double size = 34,
    double iconSize = 19,
  }) {
    return Container(
      width: size,
      height: size,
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
          size: iconSize,
        ),
      ),
    );
  }

  Widget _buildImageGrid(List<OutfitItem> outfits) {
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
      padding: const EdgeInsets.fromLTRB(18, 15, 18, 25),
      itemCount: outfits.length,
      gridDelegate:
      const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 13,
        mainAxisSpacing: 15,
        childAspectRatio: 0.68,
      ),
      itemBuilder: (context, index) {
        return _buildOutfitCard(outfits[index]);
      },
    );
  }

  Widget _buildOutfitContent() {
    return StreamBuilder<List<OutfitItem>>(
      stream: _outfitsStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: berry),
          );
        }

        if (snapshot.hasError) {
          debugPrint('Styled For You Error: ${snapshot.error}');

          return const Center(
            child: Text(
              'Something went wrong. Please try again.',
              style: TextStyle(color: espresso),
            ),
          );
        }

        final outfits = snapshot.data ?? [];

        final filteredOutfits = selectedCategory == 'All'
            ? outfits
            : outfits.where((outfit) {
          return outfit.category.trim().toLowerCase() ==
              selectedCategory.trim().toLowerCase();
        }).toList();

        return _buildImageGrid(filteredOutfits);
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

              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Discover outfits that match your style.',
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
                child: _buildOutfitContent(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

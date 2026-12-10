
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../auth/widgets/fashion_background.dart';

class SavedOutfitsPage extends StatefulWidget {
  const SavedOutfitsPage({super.key});

  @override
  State<SavedOutfitsPage> createState() => _SavedOutfitsPageState();
}

class _SavedOutfitsPageState extends State<SavedOutfitsPage> {
  static const Color coral = Color(0xFFFF5E62);
  static const Color berry = Color(0xFF91475B);
  static const Color espresso = Color(0xFF29211F);
  static const Color secondary = Color(0xFF6F625D);

  int selectedCategory = 0;

  final List<String> categories = [
    'Styled For You',
    'Trending Style',
    'Recommended Outfit',
  ];

  final List<String> sources = [
    'styled_for_you',
    'trending_style',
    'recommended_outfit',
  ];

  final List<IconData> categoryIcons = [
    Icons.checkroom_rounded,
    Icons.trending_up_rounded,
    Icons.auto_awesome_rounded,
  ];

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _savedCollection {
    final uid = _auth.currentUser!.uid;

    return _firestore
        .collection('users')
        .doc(uid)
        .collection('saved_outfits');
  }

  DocumentReference<Map<String, dynamic>> get _userDocument {
    final uid = _auth.currentUser!.uid;

    return _firestore.collection('users').doc(uid);
  }

  // Normalize gender values.
  String _normalizeGender(dynamic gender) {
    return gender?.toString().trim().toLowerCase() ?? '';
  }

  // Only show outfits matching the logged-in user's gender.
  bool _matchesGender(
      Map<String, dynamic> data,
      String userGender,
      ) {
    final outfitGender =
        data['gender'] ?? data['outfitGender'];

    return _normalizeGender(outfitGender) == userGender;
  }

  Future<void> _removeSaved(String documentId) async {
    try {
      await _savedCollection.doc(documentId).delete();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Removed from Saved'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not remove outfit: $e'),
        ),
      );
    }
  }

  Widget _buildOutfitImage(
      Map<String, dynamic> data, {
        BoxFit fit = BoxFit.cover,
      }) {
    final assetPath = data['assetPath']?.toString() ?? '';
    final imageURL = data['imageURL']?.toString() ??
        data['imageUrl']?.toString() ?? '';

    if (assetPath.isNotEmpty) {
      return Image.asset(
        assetPath,
        fit: fit,
        errorBuilder: (_, _, _) => _imageError(),
      );
    }

    if (imageURL.isNotEmpty) {
      return Image.network(
        imageURL,
        fit: fit,
        errorBuilder: (_, _, _) => _imageError(),
      );
    }

    return _imageError();
  }

  Widget _imageError() {
    return const ColoredBox(
      color: Color(0xFFF1D8D8),
      child: Center(
        child: Icon(
          Icons.broken_image,
          color: berry,
          size: 30,
        ),
      ),
    );
  }

  void _openImage(Map<String, dynamic> data) {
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
                  child: _buildOutfitImage(
                    data,
                    fit: BoxFit.contain,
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
            ],
          ),
        );
      },
    );
  }

  Widget _buildCategoryFilters() {
    return SizedBox(
      height: 45,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final isSelected = selectedCategory == index;

          return ChoiceChip(
            selected: isSelected,
            showCheckmark: false,
            avatar: Icon(
              categoryIcons[index],
              size: 17,
              color: isSelected ? Colors.white : berry,
            ),
            label: Text(categories[index]),
            selectedColor: berry,
            backgroundColor: Colors.white,
            side: BorderSide(
              color: isSelected
                  ? berry
                  : const Color(0xFFE8C9CD),
            ),
            labelStyle: TextStyle(
              color: isSelected ? Colors.white : espresso,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
            onSelected: (_) {
              setState(() {
                selectedCategory = index;
              });
            },
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    final messages = [
      'No saved outfits yet.',
      'No saved trending styles yet.',
      'No recommended outfits saved yet.',
    ];

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(25),
              decoration: const BoxDecoration(
                color: Color(0xFFF7DDE0),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.favorite_border_rounded,
                size: 48,
                color: berry,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Nothing Saved Yet',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: espresso,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              messages[selectedCategory],
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: secondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSavedGrid(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> documents,
      ) {
    if (documents.isEmpty) {
      return _buildEmptyState();
    }

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 25),
      itemCount: documents.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 13,
        mainAxisSpacing: 15,
        childAspectRatio: 0.68,
      ),
      itemBuilder: (context, index) {
        final document = documents[index];
        final data = document.data();

        return ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Stack(
            fit: StackFit.expand,
            children: [
              GestureDetector(
                onTap: () => _openImage(data),
                child: _buildOutfitImage(data),
              ),
              Positioned(
                top: 7,
                right: 7,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.92),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    onPressed: () => _removeSaved(document.id),
                    icon: const Icon(
                      Icons.favorite,
                      color: coral,
                      size: 18,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSavedContent() {
    if (_auth.currentUser == null) {
      return _buildEmptyState();
    }

    // First get the logged-in user's gender.
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: _userDocument.snapshots(),
      builder: (context, userSnapshot) {
        if (userSnapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: berry),
          );
        }

        if (userSnapshot.hasError) {
          return const Center(
            child: Text(
              'Could not load user information.',
              style: TextStyle(color: espresso),
            ),
          );
        }

        final userData = userSnapshot.data?.data();
        final userGender = _normalizeGender(userData?['gender']);

        if (userGender != 'female' && userGender != 'male') {
          return const Center(
            child: Text(
              'Please update your gender in your profile.',
              style: TextStyle(color: espresso),
            ),
          );
        }

        // Load saved outfits for the selected category.
        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: _savedCollection
              .where(
            'source',
            isEqualTo: sources[selectedCategory],
          )
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: berry),
              );
            }

            if (snapshot.hasError) {
              debugPrint('Saved Page Error: ${snapshot.error}');

              return const Center(
                child: Text(
                  'Something went wrong. Please try again.',
                  style: TextStyle(color: espresso),
                ),
              );
            }

            final allDocuments = snapshot.data?.docs ?? [];

            // Keep only the matching gender.
            final filteredDocuments = allDocuments.where((document) {
              return _matchesGender(
                document.data(),
                userGender,
              );
            }).toList();

            return _buildSavedGrid(filteredDocuments);
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return FashionBackground(
      overlayOpacity: 0.82,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(22, 24, 22, 6),
                child: Text(
                  'Saved',
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 3,
                    color: berry,
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 22),
                child: Text(
                  'Your favourite fashion collections',
                  style: TextStyle(
                    fontSize: 14,
                    color: secondary,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              _buildCategoryFilters(),
              const SizedBox(height: 10),
              Expanded(
                child: _buildSavedContent(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

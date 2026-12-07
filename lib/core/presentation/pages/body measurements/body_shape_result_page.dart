
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:untitled/core/data/datasources/services/outfit_service.dart';
import 'package:untitled/core/data/models/outfit_item_model.dart';
import 'package:untitled/core/presentation/pages/my_style_profile_page/my_style_profile_page.dart';

import '../auth/widgets/fashion_background.dart';

class BodyShapeResultPage extends StatefulWidget {
  final String bodyShape;
  final String gender;
  final String undertone;
  final bool showHomeButton;

  const BodyShapeResultPage({
    super.key,
    required this.bodyShape,
    required this.gender,
    required this.undertone,
    this.showHomeButton = false,
  });

  @override
  State<BodyShapeResultPage> createState() =>
      _BodyShapeResultPageState();
}

class _BodyShapeResultPageState extends State<BodyShapeResultPage> {
  static const Color berry = Color(0xFF91475B);
  static const Color espresso = Color(0xFF29211F);
  static const Color secondary = Color(0xFF796B65);
  static const Color coral = Color(0xFFFF5E62);

  late final Stream<List<OutfitItem>> _outfitsStream;

  bool get isMale => widget.gender.toLowerCase() == 'male';

  @override
  void initState() {
    super.initState();

    _outfitsStream = OutfitService(
      FirebaseFirestore.instance,
    ).getOutfits(
      gender: widget.gender,
      type: 'styled_for_you',
    );
  }

  String get description {
    if (isMale) {
      switch (widget.bodyShape) {
        case 'Rectangle':
          return 'Your shoulders, chest and waist have relatively '
              'similar proportions. Structured outfits can help '
              'create a more defined silhouette.';

        case 'Triangle':
          return 'Your waist and hip area are relatively wider than '
              'your upper body. Styling that adds structure to your '
              'shoulders can create visual balance.';

        case 'Trapezoid':
          return 'Your shoulders and chest are broader than your waist, '
              'creating a naturally balanced silhouette.';

        case 'Oval':
          return 'Your midsection is relatively fuller compared with '
              'your upper and lower body. Well-fitted and structured '
              'outfits can create a balanced appearance.';

        case 'Inverted Triangle':
          return 'Your shoulders and chest are more prominent than '
              'your waist and hips. Outfits that add visual balance '
              'to your lower body may complement your proportions.';
      }
    } else {
      switch (widget.bodyShape) {
        case 'Hourglass':
          return 'Your upper and lower body measurements are balanced, '
              'with a more defined waist. Your proportions create a '
              'naturally balanced silhouette.';

        case 'Pear':
          return 'Your hip measurement is more prominent than your '
              'upper body. Styling that adds visual balance to your '
              'upper body may complement your proportions.';

        case 'Rectangle':
          return 'Your upper body, waist and hip measurements are '
              'relatively balanced. You can experiment with styles '
              'that create curves or add dimension.';

        case 'Inverted Triangle':
          return 'Your upper body measurement is more prominent than '
              'your hips. Outfits that add visual volume to the lower '
              'body can create a balanced look.';

        case 'Apple':
          return 'Your waist measurement is relatively prominent '
              'compared with your upper and lower body measurements. '
              'Comfortable, well-balanced silhouettes may suit you.';
      }
    }

    return 'Your measurements have been used to estimate '
        'your body shape.';
  }

  List<String> get stylingTips {
    if (isMale) {
      switch (widget.bodyShape) {
        case 'Rectangle':
          return [
            'Try structured jackets to define your shoulders.',
            'Experiment with layering and different textures.',
            'Choose well-fitted clothes to add dimension.',
          ];

        case 'Triangle':
          return [
            'Try structured shoulders and fitted jackets.',
            'Choose darker colours around the waist area.',
            'Explore straight-leg trousers for balance.',
          ];

        case 'Trapezoid':
          return [
            'Try fitted shirts that follow your natural shape.',
            'Explore tailored trousers and clean silhouettes.',
            'Experiment with different jacket styles.',
          ];

        case 'Oval':
          return [
            'Try vertical patterns and open-neckline shirts.',
            'Choose structured jackets that fit comfortably.',
            'Explore straight-leg trousers and simple layers.',
          ];

        case 'Inverted Triangle':
          return [
            'Try straight-leg or relaxed-fit trousers.',
            'Choose simple tops without excessive shoulder details.',
            'Explore balanced colours and layered outfits.',
          ];
      }
    } else {
      switch (widget.bodyShape) {
        case 'Hourglass':
          return [
            'Try fitted tops and wrap dresses.',
            'Highlight your waist with belts.',
            'Explore high-waisted trousers and skirts.',
          ];

        case 'Pear':
          return [
            'Try statement tops and interesting necklines.',
            'Explore A-line skirts and wide-leg trousers.',
            'Use balanced colours and details in your outfits.',
          ];

        case 'Rectangle':
          return [
            'Experiment with layered outfits.',
            'Try belted dresses and peplum tops.',
            'Explore different textures and silhouettes.',
          ];

        case 'Inverted Triangle':
          return [
            'Try V-neck and simple neckline designs.',
            'Explore wide-leg trousers and A-line skirts.',
            'Add visual details around the hip area.',
          ];

        case 'Apple':
          return [
            'Try V-neck and open-neckline tops.',
            'Explore straight-leg or wide-leg trousers.',
            'Experiment with flowing and structured layers.',
          ];
      }
    }

    return [
      'Experiment with different outfit silhouettes.',
      'Choose comfortable and well-fitted clothes.',
      'Wear styles that express your personality.',
    ];
  }

  IconData get shapeIcon {
    switch (widget.bodyShape) {
      case 'Hourglass':
        return Icons.hourglass_empty_rounded;
      case 'Pear':
        return Icons.change_history_rounded;
      case 'Rectangle':
        return Icons.crop_16_9_rounded;
      case 'Inverted Triangle':
        return Icons.filter_vintage_rounded;
      case 'Apple':
      case 'Oval':
        return Icons.circle_outlined;
      case 'Triangle':
        return Icons.change_history_rounded;
      case 'Trapezoid':
        return Icons.crop_3_2_rounded;
      default:
        return Icons.checkroom_rounded;
    }
  }

  List<OutfitItem> _filterRecommendedOutfits(
      List<OutfitItem> outfits,
      ) {
    return outfits.where((outfit) {
      final matchesGender =
          outfit.gender.trim().toLowerCase() ==
              widget.gender.trim().toLowerCase();

      final matchesBodyShape = outfit.suitableBodyShapes.any(
            (shape) =>
        shape.trim().toLowerCase() ==
            widget.bodyShape.trim().toLowerCase(),
      );

      return matchesGender && matchesBodyShape;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return FashionBackground(
      overlayOpacity: 0.88,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: berry,
                      ),
                      tooltip: 'Back',
                    ),
                    const Expanded(
                      child: Text(
                        'YOUR BODY SHAPE',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: berry,
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        if (widget.showHomeButton) {
                          Navigator.of(
                            context,
                            rootNavigator: true,
                          ).popUntil((route) => route.isFirst);
                          return;
                        }

                        Navigator.of(
                          context,
                          rootNavigator: true,
                        ).push(
                          MaterialPageRoute(
                            builder: (_) =>
                            const MyStyleProfilePage(),
                          ),
                        );
                      },
                      icon: Icon(
                        widget.showHomeButton
                            ? Icons.home_rounded
                            : Icons.edit_outlined,
                        color: berry,
                      ),
                      tooltip: widget.showHomeButton
                          ? 'Home'
                          : 'Edit My Style Profile',
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                const Center(
                  child: Text(
                    'Your Style Starts With You',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: espresso,
                      fontSize: 23,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                const Center(
                  child: Text(
                    'We have estimated your body shape!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: secondary,
                      fontSize: 12,
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                // Main Result Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 30,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFFFFD6C9),
                        Color(0xFFF3B9B2),
                        Color(0xFFE8B6B8),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: berry.withValues(alpha: 0.12),
                        blurRadius: 18,
                        offset: const Offset(0, 7),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.65),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          shapeIcon,
                          color: berry,
                          size: 48,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'YOUR BODY SHAPE IS',
                        style: TextStyle(
                          color: berry,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.bodyShape,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: espresso,
                          fontSize: 29,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        description,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: espresso,
                          fontSize: 12,
                          height: 1.7,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                // User Information
                Container(
                  padding: const EdgeInsets.all(17),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: const Color(0xFFE9D9D6),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'YOUR STYLE PROFILE',
                        style: TextStyle(
                          color: berry,
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 15),
                      _infoRow(
                        Icons.person_outline_rounded,
                        'Gender',
                        widget.gender,
                      ),
                      const SizedBox(height: 12),
                      _infoRow(
                        Icons.palette_outlined,
                        'Undertone',
                        widget.undertone,
                      ),
                      const SizedBox(height: 12),
                      _infoRow(
                        Icons.accessibility_new_rounded,
                        'Body Shape',
                        widget.bodyShape,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                // Styling Tips
                const Text(
                  'Styling Tips For You',
                  style: TextStyle(
                    color: espresso,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),

                const SizedBox(height: 5),

                const Text(
                  'Ideas to help you explore your personal style.',
                  style: TextStyle(
                    color: secondary,
                    fontSize: 11,
                  ),
                ),

                const SizedBox(height: 15),

                ...stylingTips.map(
                      (tip) => Container(
                    margin: const EdgeInsets.only(bottom: 11),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.check_circle_rounded,
                          color: coral,
                          size: 19,
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Text(
                            tip,
                            style: const TextStyle(
                              color: espresso,
                              fontSize: 12,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 22),

                // Recommended Outfits
                const Text(
                  'See My Recommended Outfits',
                  style: TextStyle(
                    color: espresso,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  'Outfits selected for your '
                      '${widget.bodyShape} body shape.',
                  style: const TextStyle(
                    color: secondary,
                    fontSize: 11,
                  ),
                ),

                const SizedBox(height: 16),

                StreamBuilder<List<OutfitItem>>(
                  stream: _outfitsStream,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 35),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: berry,
                          ),
                        ),
                      );
                    }

                    if (snapshot.hasError) {
                      return _messageBox(
                        'Unable to load recommended outfits. '
                            'Please try again later.',
                        Icons.error_outline_rounded,
                      );
                    }

                    final outfits = _filterRecommendedOutfits(
                      snapshot.data ?? [],
                    );

                    if (outfits.isEmpty) {
                      return _messageBox(
                        'No outfits found for your body shape yet.',
                        Icons.checkroom_outlined,
                      );
                    }

                    return GridView.builder(
                      shrinkWrap: true,
                      physics:
                      const NeverScrollableScrollPhysics(),
                      itemCount: outfits.length,
                      gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 13,
                        mainAxisSpacing: 15,
                        childAspectRatio: 0.70,
                      ),
                      itemBuilder: (context, index) {
                        final outfit = outfits[index];

                        return _outfitCard(outfit);
                      },
                    );
                  },
                ),

                const SizedBox(height: 22),

                const Center(
                  child: Text(
                    'Your body shape is a styling guide, '
                        'not a limitation.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: secondary,
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Save / Remove Recommended Outfit
  Future<void> _toggleRecommendedFavourite(
      OutfitItem outfit,
      ) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please log in to save outfits.'),
        ),
      );
      return;
    }

    final documentId = 'recommended_outfit_${outfit.id}';

    final savedRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('saved_outfits')
        .doc(documentId);

    try {
      final snapshot = await savedRef.get();

      if (snapshot.exists) {
        await savedRef.delete();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Removed from Saved'),
          ),
        );
      } else {
        await savedRef.set({
          'outfitId': outfit.id,
          'title': outfit.title,
          'description': outfit.description,
          'category': outfit.category,
          'gender': outfit.gender,
          'imageURL': outfit.imageURL,
          'source': 'recommended_outfit',
          'savedAt': FieldValue.serverTimestamp(),
        });

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Added to Saved'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not update favourite: $e'),
        ),
      );
    }
  }

  // Recommended Outfit Card - Image Only
  Widget _outfitCard(OutfitItem outfit) {
    final user = FirebaseAuth.instance.currentUser;

    final documentId = 'recommended_outfit_${outfit.id}';

    final savedRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user?.uid ?? '')
        .collection('saved_outfits')
        .doc(documentId);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: berry.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Outfit Image
          outfit.imageURL.isEmpty
              ? const Center(
            child: Icon(
              Icons.image_not_supported_outlined,
              color: secondary,
              size: 35,
            ),
          )
              : Image.network(
            outfit.imageURL,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) {
                return child;
              }

              return _buildImagePlaceholder();
            },
            errorBuilder: (context, error, stackTrace) {
              return const Center(
                child: Icon(
                  Icons.broken_image_outlined,
                  color: secondary,
                  size: 35,
                ),
              );
            },
          ),

          // Favourite Button
          if (user != null)
            Positioned(
              top: 8,
              right: 8,
              child: StreamBuilder<
                  DocumentSnapshot<Map<String, dynamic>>>(
                stream: savedRef.snapshots(),
                builder: (context, snapshot) {
                  final isSaved =
                      snapshot.data?.exists ?? false;

                  return Container(
                    width: 35,
                    height: 35,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.95),
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      onPressed: () {
                        _toggleRecommendedFavourite(outfit);
                      },
                      icon: Icon(
                        isSaved
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: isSaved ? coral : berry,
                        size: 20,
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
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

  // Message Box
  Widget _messageBox(String message, IconData icon) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 25,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: berry,
            size: 30,
          ),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: secondary,
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // User Information Row
  Widget _infoRow(
      IconData icon,
      String label,
      String value,
      ) {
    return Row(
      children: [
        Icon(
          icon,
          color: berry,
          size: 19,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: secondary,
              fontSize: 12,
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: espresso,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

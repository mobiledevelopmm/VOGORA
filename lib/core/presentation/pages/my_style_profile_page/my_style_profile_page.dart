
import 'package:flutter/material.dart';

import '../../../data/services/style_profile_service.dart';
import '../auth/widgets/fashion_background.dart';
import '../body measurements/body_shape_result_page.dart';
import '../choose undertone/choose_undertone_page.dart';

class MyStyleProfilePage extends StatefulWidget {
  const MyStyleProfilePage({super.key});

  @override
  State<MyStyleProfilePage> createState() =>
      _MyStyleProfilePageState();
}

class _MyStyleProfilePageState extends State<MyStyleProfilePage> {
  static const Color berry = Color(0xFF91475B);
  static const Color espresso = Color(0xFF29211F);
  static const Color secondary = Color(0xFF796B65);

  final StyleProfileService _service = StyleProfileService();

  late Future<Map<String, dynamic>?> _profileFuture;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  void _loadProfile() {
    _profileFuture = _service.getStyleProfile();
  }

  Future<void> _editProfile() async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => const ChooseUndertonePage(
          isEditing: true,
        ),
      ),
    );

    if (!mounted) return;

    if (result == true) {
      final updatedProfile = await _service.getStyleProfile();

      if (!mounted) return;

      if (updatedProfile == null ||
          updatedProfile['bodyShape'] == null ||
          updatedProfile['undertone'] == null) {
        setState(_loadProfile);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Your profile was saved, but the updated result could not be loaded.',
            ),
            backgroundColor: berry,
          ),
        );
        return;
      }

      Navigator.of(context, rootNavigator: true).pushReplacement(
        MaterialPageRoute(
          builder: (_) => BodyShapeResultPage(
            bodyShape: updatedProfile['bodyShape'].toString(),
            gender: updatedProfile['gender']?.toString() ?? 'Female',
            undertone: updatedProfile['undertone'].toString(),
            showHomeButton: true,
          ),
        ),
      );
    }
  }

  String _value(dynamic value, String unit) {
    if (value == null || value == 0) return 'Not provided';

    return '${value is num ? value : value.toString()} $unit';
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          color: espresso,
          fontSize: 16,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _infoCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: const Color(0xFFEDE1DC),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: berry, size: 21),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: secondary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: espresso,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfile(Map<String, dynamic> profile) {
    final measurements = Map<String, dynamic>.from(
      profile['bodyMeasurements'] as Map? ?? {},
    );

    final units = Map<String, dynamic>.from(
      measurements['units'] as Map? ?? {},
    );

    final gender = profile['gender']?.toString() ?? 'Female';

    final isMale = gender.toLowerCase() == 'male';

    final undertone =
        profile['undertone']?.toString() ?? 'Not provided';

    final bodyShape =
        profile['bodyShape']?.toString() ?? 'Not provided';

    final measurementLabel = isMale ? 'Chest' : 'Bust';

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(21, 20, 21, 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Column(
              children: [
                Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3DFDA),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: const Icon(
                    Icons.person_outline_rounded,
                    color: berry,
                    size: 39,
                  ),
                ),
                const SizedBox(height: 13),
                const Text(
                  'MY STYLE PROFILE',
                  style: TextStyle(
                    color: berry,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.8,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$gender Style Profile',
                  style: const TextStyle(
                    color: secondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          _sectionTitle('Your Undertone'),

          _infoCard(
            icon: Icons.palette_outlined,
            title: 'Skin Undertone',
            value: undertone,
          ),

          const SizedBox(height: 17),

          _sectionTitle('Your Body Measurements'),

          _infoCard(
            icon: Icons.height_rounded,
            title: 'Height',
            value: _value(
              measurements['height'],
              units['height']?.toString() ?? 'cm',
            ),
          ),

          _infoCard(
            icon: Icons.monitor_weight_outlined,
            title: 'Weight',
            value: _value(
              measurements['weight'],
              units['weight']?.toString() ?? 'kg',
            ),
          ),

          _infoCard(
            icon: Icons.straighten_rounded,
            title: 'Shoulder',
            value: _value(
              measurements['shoulder'],
              units['shoulder']?.toString() ?? 'cm',
            ),
          ),

          _infoCard(
            icon: Icons.accessibility_new_rounded,
            title: measurementLabel,
            value: _value(
              measurements['bust'],
              units['bust']?.toString() ?? 'cm',
            ),
          ),

          _infoCard(
            icon: Icons.straighten_rounded,
            title: 'Waist',
            value: _value(
              measurements['waist'],
              units['waist']?.toString() ?? 'cm',
            ),
          ),

          _infoCard(
            icon: Icons.accessibility_rounded,
            title: 'Hip',
            value: _value(
              measurements['hip'],
              units['hip']?.toString() ?? 'cm',
            ),
          ),

          const SizedBox(height: 17),

          _sectionTitle('Your Body Shape'),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(19),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFFFFD6C9),
                  Color(0xFFF3B9B2),
                ],
              ),
              borderRadius: BorderRadius.circular(19),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.checkroom_rounded,
                  color: berry,
                  size: 35,
                ),
                const SizedBox(height: 9),
                Text(
                  bodyShape,
                  style: const TextStyle(
                    color: espresso,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Calculated from your body measurements',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: secondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          SizedBox(
            width: double.infinity,
            height: 53,
            child: ElevatedButton.icon(
              onPressed: _editProfile,
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: const Text(
                'EDIT MY STYLE PROFILE',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: berry,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FashionBackground(
      overlayOpacity: 0.88,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          title: const Text(
            'My Style Profile',
            style: TextStyle(
              color: espresso,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          iconTheme: const IconThemeData(color: espresso),
        ),
        body: FutureBuilder<Map<String, dynamic>?>(
          future: _profileFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: berry),
              );
            }

            if (snapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Unable to load your style profile.'),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () {
                        setState(_loadProfile);
                      },
                      child: const Text('Try Again'),
                    ),
                  ],
                ),
              );
            }

            final profile = snapshot.data;

            if (profile == null) {
              return const Center(
                child: Text('No style profile found.'),
              );
            }

            return _buildProfile(profile);
          },
        ),
      ),
    );
  }
}
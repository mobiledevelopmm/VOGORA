
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class StyleProfileService {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _firebaseAuth;

  StyleProfileService({
    FirebaseFirestore? firestore,
    FirebaseAuth? firebaseAuth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  DocumentReference<Map<String, dynamic>> get _userDocument {
    final user = _firebaseAuth.currentUser;

    if (user == null) {
      throw Exception('User is not logged in.');
    }

    return _firestore.collection('users').doc(user.uid);
  }

  Future<String> _getCurrentGender() async {
    final snapshot = await _userDocument.get();
    final gender = snapshot.data()?['gender'];

    if (gender != 'Male' && gender != 'Female') {
      throw Exception('Please select a valid gender first.');
    }

    return gender as String;
  }

  Future<Map<String, dynamic>> _getProfiles() async {
    final snapshot = await _userDocument.get();
    final data = snapshot.data() ?? {};

    final rawProfiles = data['styleProfiles'];

    final profiles = <String, dynamic>{};

    if (rawProfiles is Map) {
      rawProfiles.forEach((key, value) {
        if (value is Map) {
          profiles[key.toString()] =
          Map<String, dynamic>.from(value);
        }
      });
    }

    return profiles;
  }

  // Save undertone under the currently selected gender.
  Future<void> saveUndertone(String undertone) async {
    if (!['Cool', 'Warm', 'Neutral'].contains(undertone)) {
      throw Exception('Invalid undertone selection.');
    }

    final gender = await _getCurrentGender();
    final profiles = await _getProfiles();

    final currentProfile =
    Map<String, dynamic>.from(profiles[gender] ?? {});

    currentProfile['undertone'] = undertone;
    currentProfile['styleProfileUpdatedAt'] =
        FieldValue.serverTimestamp();

    profiles[gender] = currentProfile;

    await _userDocument.set({
      'styleProfiles': profiles,
    }, SetOptions(merge: true));
  }

  Future<void> saveBodyMeasurements({
    required String undertone,
    required double height,
    required double weight,
    required double shoulder,
    required double bust,
    required double waist,
    required double hip,
    required Map<String, String> units,
    required String bodyShape,
  }) async {
    if (!['Cool', 'Warm', 'Neutral'].contains(undertone)) {
      throw Exception('Invalid undertone selection.');
    }

    const allowedUnits = {
      'height': ['cm', 'in'],
      'weight': ['kg', 'lb'],
      'shoulder': ['cm', 'in'],
      'bust': ['cm', 'in'],
      'waist': ['cm', 'in'],
      'hip': ['cm', 'in'],
    };

    for (final entry in allowedUnits.entries) {
      final selectedUnit = units[entry.key];

      if (selectedUnit == null ||
          !entry.value.contains(selectedUnit)) {
        throw Exception('Invalid unit for ${entry.key}.');
      }
    }

    final gender = await _getCurrentGender();
    final profiles = await _getProfiles();

    profiles[gender] = {
      'undertone': undertone,
      'bodyMeasurements': {
        'height': height,
        'weight': weight,
        'shoulder': shoulder,
        'bust': bust,
        'waist': waist,
        'hip': hip,
        'units': units,
      },
      'bodyShape': bodyShape,
      'styleProfileUpdatedAt': FieldValue.serverTimestamp(),
    };

    await _userDocument.set({
      'styleProfiles': profiles,
    }, SetOptions(merge: true));
  }

  // Retrieve the profile belonging to the currently selected gender.
  Future<Map<String, dynamic>?> getStyleProfile() async {
    final gender = await _getCurrentGender();

    final snapshot = await _userDocument.get();
    final data = snapshot.data();

    if (data == null) return null;

    final rawProfiles = data['styleProfiles'];

    if (rawProfiles is Map && rawProfiles[gender] is Map) {
      final profile = Map<String, dynamic>.from(
        rawProfiles[gender] as Map,
      );

      if (profile.isEmpty) return null;

      profile['gender'] = gender;
      return profile;
    }

    // Migrate an existing legacy profile into the current gender.
    final legacyUndertone = data['undertone'];
    final legacyMeasurements = data['bodyMeasurements'];
    final legacyBodyShape = data['bodyShape'];

    if (legacyUndertone == null &&
        legacyMeasurements == null &&
        legacyBodyShape == null) {
      return null;
    }

    final legacyProfile = <String, dynamic>{
      'gender': gender,
      'undertone': legacyUndertone,
      'bodyMeasurements': legacyMeasurements,
      'bodyShape': legacyBodyShape,
    };

    legacyProfile.removeWhere((key, value) => value == null);

    final profiles = <String, dynamic>{};

    if (rawProfiles is Map) {
      rawProfiles.forEach((key, value) {
        if (value is Map) {
          profiles[key.toString()] =
          Map<String, dynamic>.from(value);
        }
      });
    }

    profiles[gender] = legacyProfile;

    await _userDocument.set({
      'styleProfiles': profiles,
      'undertone': FieldValue.delete(),
      'bodyMeasurements': FieldValue.delete(),
      'bodyShape': FieldValue.delete(),
      'styleProfileUpdatedAt': FieldValue.delete(),
    }, SetOptions(merge: true));

    return legacyProfile;
  }
}

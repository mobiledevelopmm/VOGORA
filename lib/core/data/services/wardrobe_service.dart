import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class WardrobeService {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  WardrobeService({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  // Current logged-in user
  String get _userId {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Please login first.');
    }

    return user.uid;
  }

  // Normalize gender
  String _normalizeGender(String gender) {
    final value = gender.trim().toLowerCase();

    if (value == 'male') return 'Male';
    if (value == 'female') return 'Female';

    throw Exception('Invalid gender: $gender');
  }

  // Normalize clothing category
  String _normalizeCategory(String category) {
    final value = category.trim().toLowerCase();

    if (value == 'shirt' || value == 'shirts') {
      return 'shirts';
    }

    if (value == 'pant' ||
        value == 'pants' ||
        value == 'trouser' ||
        value == 'trousers') {
      return 'pants';
    }

    throw Exception('Invalid clothing category: $category');
  }

  // Get opposite category for matching
  String getMatchingCategory(String uploadedCategory) {
    final category = _normalizeCategory(uploadedCategory);

    return category == 'shirts' ? 'pants' : 'shirts';
  }

  // Get catalog clothes from Firestore
  Future<List<Map<String, dynamic>>> getCatalog({
    required String gender,
    required String category,
  }) async {
    final normalizedGender = _normalizeGender(gender);
    final normalizedCategory = _normalizeCategory(category);

    final snapshot = await _firestore
        .collection('wardrobe_catalog')
        .doc(normalizedGender)
        .collection(normalizedCategory)
        .get();

    return snapshot.docs
        .map((doc) {
          return {'id': doc.id, ...doc.data()};
        })
        .where((item) {
          return item['isActive'] != false &&
              item['imageURL'] != null &&
              item['imageURL'].toString().isNotEmpty;
        })
        .toList();
  }

  // Get matching clothes
  Future<List<Map<String, dynamic>>> getMatchingClothes({
    required String gender,
    required String uploadedCategory,
  }) async {
    final matchingCategory = getMatchingCategory(uploadedCategory);

    return getCatalog(gender: gender, category: matchingCategory);
  }

  // Save user's uploaded clothing information
  Future<void> saveUserClothing({
    required String imageURL,
    required String category,
    required String gender,
    String? color,
  }) async {
    if (imageURL.trim().isEmpty) {
      throw Exception('Image URL cannot be empty.');
    }

    final normalizedCategory = _normalizeCategory(category);
    final normalizedGender = _normalizeGender(gender);

    await _firestore
        .collection('users')
        .doc(_userId)
        .collection('wardrobe_items')
        .add({
          'imageURL': imageURL,
          'category': normalizedCategory == 'shirts' ? 'Shirt' : 'Pants',
          'gender': normalizedGender,
          'color': color,
          'createdAt': FieldValue.serverTimestamp(),
        });
  }

  // Watch user's own wardrobe
  Stream<List<Map<String, dynamic>>> watchUserClothes() {
    return _firestore
        .collection('users')
        .doc(_userId)
        .collection('wardrobe_items')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return {'id': doc.id, ...doc.data()};
          }).toList();
        });
  }

  // Delete user's clothing
  Future<void> deleteUserClothing(String clothingId) async {
    await _firestore
        .collection('users')
        .doc(_userId)
        .collection('wardrobe_items')
        .doc(clothingId)
        .delete();
  }
}

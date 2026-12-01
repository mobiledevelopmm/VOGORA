
import 'package:cloud_firestore/cloud_firestore.dart';

class WardrobeService {
  final FirebaseFirestore _firestore;

  WardrobeService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  String _normalizeGender(String gender) {
    final value = gender.trim().toLowerCase();

    if (value == 'male') return 'Male';
    if (value == 'female') return 'Female';

    throw Exception('Invalid gender: $gender');
  }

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

  String getMatchingCategory(String selectedCategory) {
    final category = _normalizeCategory(selectedCategory);

    return category == 'shirts' ? 'pants' : 'shirts';
  }

  Future<List<Map<String, dynamic>>> getMatchingClothes({
    required String gender,
    required String uploadedCategory,
  }) async {
    final normalizedGender = _normalizeGender(gender);
    final matchingCategory = getMatchingCategory(uploadedCategory);

    final snapshot = await _firestore
        .collection('wardrobe_catalog')
        .doc(normalizedGender)
        .collection(matchingCategory)
        .get();

    final results = <Map<String, dynamic>>[];

    for (final doc in snapshot.docs) {
      final data = doc.data();

      final documentCategory =
          data['category']?.toString().trim().toLowerCase() ?? '';

      final imageURL =
          data['imageURL']?.toString().trim() ?? '';

      final isCorrectCategory = matchingCategory == 'shirts'
          ? documentCategory == 'shirt' ||
          documentCategory == 'shirts'
          : documentCategory == 'pant' ||
          documentCategory == 'pants' ||
          documentCategory == 'trouser' ||
          documentCategory == 'trousers';

      final isActive = data['isActive'] == true;

      if (!isActive || imageURL.isEmpty || !isCorrectCategory) {
        continue;
      }

      results.add({
        ...data,
        'id': doc.id,
      });
    }

    return results;
  }
}

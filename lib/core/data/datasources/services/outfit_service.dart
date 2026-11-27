
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../models/outfit_item_model.dart';

class OutfitService {
  final FirebaseFirestore _firestore;

  OutfitService(this._firestore);

  static const List<String> _categories = [
    'casual',
    'formal',
    'korean',
    'sporty',
    'streetwear',
  ];

  Stream<List<OutfitItem>> getOutfits({
    required String gender,
    required String type,
  }) {
    final normalizedGender =
    gender.trim().toLowerCase() == 'male'
        ? 'Male'
        : 'Female';

    final normalizedType = type.trim().toLowerCase();

    debugPrint('========== OUTFIT DEBUG ==========');
    debugPrint('Gender: $normalizedGender');
    debugPrint('Type: $normalizedType');

    final controller = StreamController<List<OutfitItem>>();

    final Map<String, List<OutfitItem>> categoryData = {};

    final Set<String> loadedCategories = {};

    final List<StreamSubscription> subscriptions = [];

    for (final category in _categories) {
      final subscription = _firestore
          .collection('outfits')
          .doc(category)
          .collection(normalizedGender)
          .snapshots()
          .listen(
            (snapshot) {
          debugPrint('CATEGORY: $category');
          debugPrint('DOCUMENT COUNT: ${snapshot.docs.length}');

          final outfits = snapshot.docs.map((doc) {
            final data = doc.data();

            debugPrint('DOCUMENT ID: ${doc.id}');
            debugPrint('IMAGE URL: ${data['imageURL']}');
            debugPrint('GENDER: ${data['gender']}');
            debugPrint('TYPE: ${data['type']}');
            debugPrint('ACTIVE: ${data['isActive']}');

            return OutfitItem.fromFirestore(
              doc.id,
              data,
            );
          }).where((outfit) {
            final matchesGender =
                outfit.gender.trim().toLowerCase() ==
                    normalizedGender.toLowerCase();

            final matchesType =
                outfit.type.trim().toLowerCase() ==
                    normalizedType;

            final isActive = outfit.isActive;

            return matchesGender &&
                matchesType &&
                isActive;
          }).toList();

          categoryData[category] = outfits;
          loadedCategories.add(category);

          if (loadedCategories.length == _categories.length) {
            final allOutfits = <OutfitItem>[];

            for (final categoryName in _categories) {
              allOutfits.addAll(
                categoryData[categoryName] ?? [],
              );
            }

            debugPrint('TOTAL OUTFITS: ${allOutfits.length}');
            debugPrint('==================================');

            controller.add(allOutfits);
          }
        },
        onError: (error, stackTrace) {
          debugPrint(
            'OUTFIT ERROR ($category): $error',
          );

          if (!controller.isClosed) {
            controller.addError(error, stackTrace);
          }
        },
      );

      subscriptions.add(subscription);
    }

    controller.onCancel = () async {
      for (final subscription in subscriptions) {
        await subscription.cancel();
      }
    };

    return controller.stream;
  }
}

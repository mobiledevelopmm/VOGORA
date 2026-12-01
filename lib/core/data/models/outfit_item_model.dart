
import 'package:flutter/cupertino.dart';

class OutfitItem {
  final String id;
  final String title;
  final String description;
  final String category;
  final String gender;
  final String type;
  final String imageURL;
  final bool isActive;
  final List<String> suitableBodyShapes;

  const OutfitItem({
    this.id = '',
    required this.title,
    this.description = '',
    this.category = '',
    this.gender = '',
    this.type = 'styled_for_you',
    required this.imageURL,
    this.isActive = true,
    this.suitableBodyShapes = const [],
  });

  factory OutfitItem.fromFirestore(
      String id,
      Map<String, dynamic> data,
      ) {
    final bodyShapes = data['suitableBodyShapes'];

    return OutfitItem(
      id: id,
      title: data['name']?.toString() ?? '',
      description: data['description']?.toString() ?? '',
      category: data['category']?.toString() ?? '',
      gender: data['gender']?.toString() ?? '',
      type: data['type']?.toString() ?? 'styled_for_you',
      imageURL: data['imageURL']?.toString() ??
          data['imageUrl']?.toString() ??
          '',
      isActive: data['isActive'] != false,
      suitableBodyShapes: bodyShapes is List
          ? bodyShapes
          .map((shape) => shape.toString())
          .toList()
          : const [],
    );
  }
}


import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../data/services/wardrobe_service.dart';
import '../../../../data/services/clothing_classifier_service.dart';

part 'wardrobe_state.dart';
part 'wardrobe_cubit.freezed.dart';

class WardrobeCubit extends Cubit<WardrobeState> {
  final WardrobeService _wardrobeService;
  final ClothingClassifierService _classifier;
  final ImagePicker _picker;

  String? _pendingGender;

  WardrobeCubit({
    WardrobeService? wardrobeService,
    ClothingClassifierService? classifier,
    ImagePicker? picker,
  })  : _wardrobeService = wardrobeService ?? WardrobeService(),
        _classifier = classifier ?? ClothingClassifierService(),
        _picker = picker ?? ImagePicker(),
        super(const WardrobeState.initial());

  // Normalize category names.
  String _normalizeCategory(String category) {
    final value = category.trim().toLowerCase();

    if (value == 'pants' || value == 'pant') {
      return 'Pant';
    }

    if (value == 'shirt' || value == 'shirts') {
      return 'Shirt';
    }

    return category;
  }

  // Select Shirt or Pant.
  void selectCategory(String category) {
    if (state.isLoadingMatching) return;

    final normalizedCategory = _normalizeCategory(category);

    if (normalizedCategory != 'Shirt' &&
        normalizedCategory != 'Pant') {
      return;
    }

    if (state.selectedCategory == normalizedCategory) return;

    emit(
      state.copyWith(
        selectedCategory: normalizedCategory,
        selectedImage: null,
        matchingClothes: [],
        errorMessage: null,
        successMessage: null,
        detectedCategory: null,
        awaitingCategoryConfirmation: false,
        isLoadingMatching: false,
      ),
    );
  }

  // Pick image from camera or gallery.
  Future<void> pickImage({
    required ImageSource source,
    required String gender,
  }) async {
    if (state.isLoadingMatching) return;

    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 85,
      );

      if (pickedFile == null || isClosed) return;

      final imageFile = File(pickedFile.path);

      emit(
        state.copyWith(
          selectedImage: imageFile,
          isLoadingMatching: true,
          matchingClothes: [],
          errorMessage: null,
          successMessage: null,
          detectedCategory: null,
          awaitingCategoryConfirmation: false,
        ),
      );

      _pendingGender = gender;

      await _classifier.loadModel();

      if (isClosed) return;

      final detectedResult =
      await _classifier.classifyImage(imageFile);

      if (isClosed) return;

      if (detectedResult == null) {
        emit(
          state.copyWith(
            isLoadingMatching: false,
            errorMessage: 'Unable to identify this clothing photo.',
          ),
        );
        return;
      }

      // Normalize AI result: Pants becomes Pant.
      final detectedCategory =
      _normalizeCategory(detectedResult);

      // Check whether detected category matches selection.
      if (detectedCategory != state.selectedCategory) {
        emit(
          state.copyWith(
            isLoadingMatching: false,
            detectedCategory: detectedCategory,
            awaitingCategoryConfirmation: true,
            matchingClothes: [],
          ),
        );
        return;
      }

      // Load matching clothes.
      await _fetchMatchingClothes(
        gender: gender,
        category: state.selectedCategory,
      );
    } catch (e) {
      if (isClosed) return;

      emit(
        state.copyWith(
          isLoadingMatching: false,
          errorMessage: 'Unable to process the clothing photo: $e',
        ),
      );
    }
  }

  // Confirm or cancel category switching.
  Future<void> confirmCategorySwitch(bool confirm) async {
    if (!state.awaitingCategoryConfirmation) return;

    if (!confirm) {
      emit(
        state.copyWith(
          awaitingCategoryConfirmation: false,
          detectedCategory: null,
          selectedImage: null,
          matchingClothes: [],
          errorMessage: null,
        ),
      );
      return;
    }

    final detectedCategory = state.detectedCategory;
    final gender = _pendingGender;

    if (detectedCategory == null || gender == null) {
      emit(
        state.copyWith(
          awaitingCategoryConfirmation: false,
          detectedCategory: null,
          errorMessage: 'Unable to switch clothing category.',
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        selectedCategory: _normalizeCategory(detectedCategory),
        awaitingCategoryConfirmation: false,
        detectedCategory: null,
        isLoadingMatching: true,
        matchingClothes: [],
      ),
    );

    await _fetchMatchingClothes(
      gender: gender,
      category: _normalizeCategory(detectedCategory),
    );
  }

  // Get matching clothes from Firestore catalog.
  Future<void> _fetchMatchingClothes({
    required String gender,
    required String category,
  }) async {
    try {
      final clothes = await _wardrobeService.getMatchingClothes(
        gender: gender,
        uploadedCategory: _normalizeCategory(category),
      );

      if (isClosed) return;

      emit(
        state.copyWith(
          isLoadingMatching: false,
          matchingClothes: clothes,
          errorMessage: null,
          successMessage: clothes.isEmpty
              ? null
              : 'Matching clothes found successfully.',
        ),
      );
    } catch (e) {
      if (isClosed) return;

      emit(
        state.copyWith(
          isLoadingMatching: false,
          matchingClothes: [],
          errorMessage: 'Unable to load matching clothes: $e',
        ),
      );
    }
  }

  // Remove selected photo.
  void removePhoto() {
    _pendingGender = null;

    emit(
      state.copyWith(
        selectedImage: null,
        matchingClothes: [],
        isLoadingMatching: false,
        errorMessage: null,
        successMessage: null,
        detectedCategory: null,
        awaitingCategoryConfirmation: false,
      ),
    );
  }

  @override
  Future<void> close() {
    _classifier.dispose();
    return super.close();
  }
}

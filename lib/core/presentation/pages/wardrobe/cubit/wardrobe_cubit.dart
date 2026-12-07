
import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../data/services/wardrobe_service.dart';
import '../../../../data/services/clothing_classifier_service.dart';
import 'wardrobe_state.dart';

class WardrobeCubit extends Cubit<WardrobeState> {
  final WardrobeService _wardrobeService;
  final ClothingClassifierService _classifier;
  final ImagePicker _picker;

  String? _currentGender;


  WardrobeCubit({
    WardrobeService? wardrobeService,
    ClothingClassifierService? classifier,
    ImagePicker? picker,
  })  : _wardrobeService = wardrobeService ?? WardrobeService(),
        _classifier = classifier ?? ClothingClassifierService(),
        _picker = picker ?? ImagePicker(),
        super(const WardrobeState());

  // Change selected category.
  void selectCategory(String category) {
    if (state.isLoadingMatching) return;

    if (category != 'Shirt' && category != 'Pants') return;

    emit(state.copyWith(
      selectedCategory: category,
      clearSelectedImage: true,
      matchingClothes: [],
      clearDetectedCategory: true,
      awaitingCategoryConfirmation: false,
      clearErrorMessage: true,
      clearSuccessMessage: true,
    ));
  }

  // Pick image from camera or gallery.
  Future<void> pickImage({
    required ImageSource source,
    required String gender,
  }) async {
    if (state.isLoadingMatching) return;

    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        imageQuality: 85,
      );

      if (image == null || isClosed) return;

      _currentGender = gender;

      emit(state.copyWith(
        selectedImage: File(image.path),
        matchingClothes: [],
        clearDetectedCategory: true,
        awaitingCategoryConfirmation: false,
        clearErrorMessage: true,
        clearSuccessMessage: true,
      ));

      await loadMatchingClothes();
    } catch (e) {
      if (isClosed) return;

      emit(state.copyWith(
        isLoadingMatching: false,
        errorMessage: 'Unable to select image: $e',
      ));
    }
  }

  // Classify image and load matching clothes.
  Future<void> loadMatchingClothes() async {
    final image = state.selectedImage;
    final gender = _currentGender;

    if (image == null) return;

    if (gender == null || gender.isEmpty) {
      emit(state.copyWith(
        errorMessage: 'Unable to load your gender information.',
      ));
      return;
    }

    emit(state.copyWith(
      isLoadingMatching: true,
      matchingClothes: [],
      clearErrorMessage: true,
      clearSuccessMessage: true,
    ));

    try {
      final predictedCategory =
      await _classifier.classifyImage(image);

      if (isClosed) return;

      if (predictedCategory == null ||
          predictedCategory.trim().isEmpty) {
        emit(state.copyWith(
          isLoadingMatching: false,
          errorMessage:
          'Unable to recognize clothing. Please try another photo.',
        ));
        return;
      }

      final prediction = predictedCategory.trim().toLowerCase();

      String? detectedCategory;

      if (prediction == 'pants') {
        detectedCategory = 'Pants';
      } else if (prediction == 'shirt') {
        detectedCategory = 'Shirt';
      }

      if (detectedCategory == null) {
        emit(state.copyWith(
          isLoadingMatching: false,
          errorMessage:
          'Unable to recognize clothing category. Please try another photo.',
        ));
        return;
      }

      // Ask for confirmation if the categories do not match.
      if (detectedCategory != state.selectedCategory) {
        emit(state.copyWith(
          isLoadingMatching: false,
          detectedCategory: detectedCategory,
          awaitingCategoryConfirmation: true,
        ));
        return;
      }

      await _fetchMatchingClothes(
        gender: gender,
        category: state.selectedCategory,
      );
    } catch (e) {
      if (isClosed) return;

      emit(state.copyWith(
        isLoadingMatching: false,
        matchingClothes: [],
        errorMessage: 'Unable to process image: $e',
      ));
    }
  }

  // Handle category suggestion dialog result.
  Future<void> confirmCategorySwitch(bool shouldSwitch) async {
    if (!state.awaitingCategoryConfirmation) return;

    final detectedCategory = state.detectedCategory;

    if (!shouldSwitch || detectedCategory == null) {
      emit(state.copyWith(
        awaitingCategoryConfirmation: false,
        clearDetectedCategory: true,
        matchingClothes: [],
      ));
      return;
    }

    emit(state.copyWith(
      selectedCategory: detectedCategory,
      awaitingCategoryConfirmation: false,
      clearDetectedCategory: true,
      isLoadingMatching: true,
    ));

    final gender = _currentGender;

    if (gender == null || gender.isEmpty) {
      emit(state.copyWith(
        isLoadingMatching: false,
        errorMessage: 'Unable to load your gender information.',
      ));
      return;
    }

    await _fetchMatchingClothes(
      gender: gender,
      category: detectedCategory,
    );
  }

  // Fetch matching catalog clothes.
  Future<void> _fetchMatchingClothes({
    required String gender,
    required String category,
  }) async {
    try {
      final result = await _wardrobeService.getMatchingClothes(
        gender: gender,
        uploadedCategory: category,
      );

      if (isClosed) return;

      emit(state.copyWith(
        matchingClothes: result,
        isLoadingMatching: false,
        errorMessage: result.isEmpty
            ? 'No matching clothes available.'
            : null,
        clearErrorMessage: result.isNotEmpty,
      ));
    } catch (e) {
      if (isClosed) return;

      emit(state.copyWith(
        matchingClothes: [],
        isLoadingMatching: false,
        errorMessage: 'Unable to load matching clothes: $e',
      ));
    }
  }

  // Remove selected photo.
  void removePhoto() {
    if (state.isLoadingMatching) return;

    emit(state.copyWith(
      clearSelectedImage: true,
      matchingClothes: [],
      clearDetectedCategory: true,
      awaitingCategoryConfirmation: false,
      clearErrorMessage: true,
      successMessage: 'Photo removed.',
    ));
  }

  @override
  Future<void> close() {
    _classifier.dispose();
    return super.close();
  }
}

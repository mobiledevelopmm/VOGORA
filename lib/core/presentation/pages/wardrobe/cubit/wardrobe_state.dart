
import 'dart:io';

class WardrobeState {
  final String selectedCategory;
  final File? selectedImage;
  final bool isLoadingMatching;
  final List<Map<String, dynamic>> matchingClothes;
  final String? detectedCategory;
  final bool awaitingCategoryConfirmation;
  final String? errorMessage;
  final String? successMessage;

  const WardrobeState({
    this.selectedCategory = 'Shirt',
    this.selectedImage,
    this.isLoadingMatching = false,
    this.matchingClothes = const [],
    this.detectedCategory,
    this.awaitingCategoryConfirmation = false,
    this.errorMessage,
    this.successMessage,
  });

  WardrobeState copyWith({
    String? selectedCategory,
    File? selectedImage,
    bool clearSelectedImage = false,
    bool? isLoadingMatching,
    List<Map<String, dynamic>>? matchingClothes,
    String? detectedCategory,
    bool clearDetectedCategory = false,
    bool? awaitingCategoryConfirmation,
    String? errorMessage,
    bool clearErrorMessage = false,
    String? successMessage,
    bool clearSuccessMessage = false,
  }) {
    return WardrobeState(
      selectedCategory: selectedCategory ?? this.selectedCategory,
      selectedImage: clearSelectedImage
          ? null
          : selectedImage ?? this.selectedImage,
      isLoadingMatching:
      isLoadingMatching ?? this.isLoadingMatching,
      matchingClothes: matchingClothes ?? this.matchingClothes,
      detectedCategory: clearDetectedCategory
          ? null
          : detectedCategory ?? this.detectedCategory,
      awaitingCategoryConfirmation:
      awaitingCategoryConfirmation ??
          this.awaitingCategoryConfirmation,
      errorMessage:
      clearErrorMessage ? null : errorMessage ?? this.errorMessage,
      successMessage:
      clearSuccessMessage ? null : successMessage ?? this.successMessage,
    );
  }
}

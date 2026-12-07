part of 'wardrobe_cubit.dart';

@Freezed(makeCollectionsUnmodifiable: false)
abstract class WardrobeState with _$WardrobeState {
  const factory WardrobeState.initial({
    @Default('Shirt') String selectedCategory,
    File? selectedImage,
    @Default(false) bool isLoadingMatching,
    @Default(<Map<String, dynamic>>[])
    List<Map<String, dynamic>> matchingClothes,
    String? errorMessage,
    String? successMessage,
    @Default(false) bool awaitingCategoryConfirmation,
    String? detectedCategory,
  }) = _Initial;
}
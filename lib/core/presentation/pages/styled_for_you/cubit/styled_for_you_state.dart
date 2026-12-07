part of 'styled_for_you_cubit.dart';

@Freezed(makeCollectionsUnmodifiable: false)
abstract class StyledForYouState with _$StyledForYouState {
  const factory StyledForYouState({
    @Default([]) List<OutfitItem> outfits,
    @Default('All') String selectedCategory,
    @Default({}) Set<String> savedOutfitIds,
    @Default(false) bool isLoading,
    String? errorMessage,
    String? message,
  }) = _StyledForYouState;
}
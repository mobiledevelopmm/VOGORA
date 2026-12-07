// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'wardrobe_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WardrobeState {

 String get selectedCategory; File? get selectedImage; bool get isLoadingMatching; List<Map<String, dynamic>> get matchingClothes; String? get errorMessage; String? get successMessage; bool get awaitingCategoryConfirmation; String? get detectedCategory;
/// Create a copy of WardrobeState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WardrobeStateCopyWith<WardrobeState> get copyWith => _$WardrobeStateCopyWithImpl<WardrobeState>(this as WardrobeState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WardrobeState&&(identical(other.selectedCategory, selectedCategory) || other.selectedCategory == selectedCategory)&&(identical(other.selectedImage, selectedImage) || other.selectedImage == selectedImage)&&(identical(other.isLoadingMatching, isLoadingMatching) || other.isLoadingMatching == isLoadingMatching)&&const DeepCollectionEquality().equals(other.matchingClothes, matchingClothes)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage)&&(identical(other.successMessage, successMessage) || other.successMessage == successMessage)&&(identical(other.awaitingCategoryConfirmation, awaitingCategoryConfirmation) || other.awaitingCategoryConfirmation == awaitingCategoryConfirmation)&&(identical(other.detectedCategory, detectedCategory) || other.detectedCategory == detectedCategory));
}


@override
int get hashCode => Object.hash(runtimeType,selectedCategory,selectedImage,isLoadingMatching,const DeepCollectionEquality().hash(matchingClothes),errorMessage,successMessage,awaitingCategoryConfirmation,detectedCategory);

@override
String toString() {
  return 'WardrobeState(selectedCategory: $selectedCategory, selectedImage: $selectedImage, isLoadingMatching: $isLoadingMatching, matchingClothes: $matchingClothes, errorMessage: $errorMessage, successMessage: $successMessage, awaitingCategoryConfirmation: $awaitingCategoryConfirmation, detectedCategory: $detectedCategory)';
}


}

/// @nodoc
abstract mixin class $WardrobeStateCopyWith<$Res>  {
  factory $WardrobeStateCopyWith(WardrobeState value, $Res Function(WardrobeState) _then) = _$WardrobeStateCopyWithImpl;
@useResult
$Res call({
 String selectedCategory, File? selectedImage, bool isLoadingMatching, List<Map<String, dynamic>> matchingClothes, String? errorMessage, String? successMessage, bool awaitingCategoryConfirmation, String? detectedCategory
});




}
/// @nodoc
class _$WardrobeStateCopyWithImpl<$Res>
    implements $WardrobeStateCopyWith<$Res> {
  _$WardrobeStateCopyWithImpl(this._self, this._then);

  final WardrobeState _self;
  final $Res Function(WardrobeState) _then;

/// Create a copy of WardrobeState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? selectedCategory = null,Object? selectedImage = freezed,Object? isLoadingMatching = null,Object? matchingClothes = null,Object? errorMessage = freezed,Object? successMessage = freezed,Object? awaitingCategoryConfirmation = null,Object? detectedCategory = freezed,}) {
  return _then(_self.copyWith(
selectedCategory: null == selectedCategory ? _self.selectedCategory : selectedCategory // ignore: cast_nullable_to_non_nullable
as String,selectedImage: freezed == selectedImage ? _self.selectedImage : selectedImage // ignore: cast_nullable_to_non_nullable
as File?,isLoadingMatching: null == isLoadingMatching ? _self.isLoadingMatching : isLoadingMatching // ignore: cast_nullable_to_non_nullable
as bool,matchingClothes: null == matchingClothes ? _self.matchingClothes : matchingClothes // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,successMessage: freezed == successMessage ? _self.successMessage : successMessage // ignore: cast_nullable_to_non_nullable
as String?,awaitingCategoryConfirmation: null == awaitingCategoryConfirmation ? _self.awaitingCategoryConfirmation : awaitingCategoryConfirmation // ignore: cast_nullable_to_non_nullable
as bool,detectedCategory: freezed == detectedCategory ? _self.detectedCategory : detectedCategory // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [WardrobeState].
extension WardrobeStatePatterns on WardrobeState {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _Initial value)?  initial,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _Initial value)  initial,}){
final _that = this;
switch (_that) {
case _Initial():
return initial(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _Initial value)?  initial,}){
final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String selectedCategory,  File? selectedImage,  bool isLoadingMatching,  List<Map<String, dynamic>> matchingClothes,  String? errorMessage,  String? successMessage,  bool awaitingCategoryConfirmation,  String? detectedCategory)?  initial,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that.selectedCategory,_that.selectedImage,_that.isLoadingMatching,_that.matchingClothes,_that.errorMessage,_that.successMessage,_that.awaitingCategoryConfirmation,_that.detectedCategory);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String selectedCategory,  File? selectedImage,  bool isLoadingMatching,  List<Map<String, dynamic>> matchingClothes,  String? errorMessage,  String? successMessage,  bool awaitingCategoryConfirmation,  String? detectedCategory)  initial,}) {final _that = this;
switch (_that) {
case _Initial():
return initial(_that.selectedCategory,_that.selectedImage,_that.isLoadingMatching,_that.matchingClothes,_that.errorMessage,_that.successMessage,_that.awaitingCategoryConfirmation,_that.detectedCategory);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String selectedCategory,  File? selectedImage,  bool isLoadingMatching,  List<Map<String, dynamic>> matchingClothes,  String? errorMessage,  String? successMessage,  bool awaitingCategoryConfirmation,  String? detectedCategory)?  initial,}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that.selectedCategory,_that.selectedImage,_that.isLoadingMatching,_that.matchingClothes,_that.errorMessage,_that.successMessage,_that.awaitingCategoryConfirmation,_that.detectedCategory);case _:
  return null;

}
}

}

/// @nodoc


class _Initial implements WardrobeState {
  const _Initial({this.selectedCategory = 'Shirt', this.selectedImage, this.isLoadingMatching = false, this.matchingClothes = const <Map<String, dynamic>>[], this.errorMessage, this.successMessage, this.awaitingCategoryConfirmation = false, this.detectedCategory});
  

@override@JsonKey() final  String selectedCategory;
@override final  File? selectedImage;
@override@JsonKey() final  bool isLoadingMatching;
@override@JsonKey() final  List<Map<String, dynamic>> matchingClothes;
@override final  String? errorMessage;
@override final  String? successMessage;
@override@JsonKey() final  bool awaitingCategoryConfirmation;
@override final  String? detectedCategory;

/// Create a copy of WardrobeState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InitialCopyWith<_Initial> get copyWith => __$InitialCopyWithImpl<_Initial>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Initial&&(identical(other.selectedCategory, selectedCategory) || other.selectedCategory == selectedCategory)&&(identical(other.selectedImage, selectedImage) || other.selectedImage == selectedImage)&&(identical(other.isLoadingMatching, isLoadingMatching) || other.isLoadingMatching == isLoadingMatching)&&const DeepCollectionEquality().equals(other.matchingClothes, matchingClothes)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage)&&(identical(other.successMessage, successMessage) || other.successMessage == successMessage)&&(identical(other.awaitingCategoryConfirmation, awaitingCategoryConfirmation) || other.awaitingCategoryConfirmation == awaitingCategoryConfirmation)&&(identical(other.detectedCategory, detectedCategory) || other.detectedCategory == detectedCategory));
}


@override
int get hashCode => Object.hash(runtimeType,selectedCategory,selectedImage,isLoadingMatching,const DeepCollectionEquality().hash(matchingClothes),errorMessage,successMessage,awaitingCategoryConfirmation,detectedCategory);

@override
String toString() {
  return 'WardrobeState.initial(selectedCategory: $selectedCategory, selectedImage: $selectedImage, isLoadingMatching: $isLoadingMatching, matchingClothes: $matchingClothes, errorMessage: $errorMessage, successMessage: $successMessage, awaitingCategoryConfirmation: $awaitingCategoryConfirmation, detectedCategory: $detectedCategory)';
}


}

/// @nodoc
abstract mixin class _$InitialCopyWith<$Res> implements $WardrobeStateCopyWith<$Res> {
  factory _$InitialCopyWith(_Initial value, $Res Function(_Initial) _then) = __$InitialCopyWithImpl;
@override @useResult
$Res call({
 String selectedCategory, File? selectedImage, bool isLoadingMatching, List<Map<String, dynamic>> matchingClothes, String? errorMessage, String? successMessage, bool awaitingCategoryConfirmation, String? detectedCategory
});




}
/// @nodoc
class __$InitialCopyWithImpl<$Res>
    implements _$InitialCopyWith<$Res> {
  __$InitialCopyWithImpl(this._self, this._then);

  final _Initial _self;
  final $Res Function(_Initial) _then;

/// Create a copy of WardrobeState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? selectedCategory = null,Object? selectedImage = freezed,Object? isLoadingMatching = null,Object? matchingClothes = null,Object? errorMessage = freezed,Object? successMessage = freezed,Object? awaitingCategoryConfirmation = null,Object? detectedCategory = freezed,}) {
  return _then(_Initial(
selectedCategory: null == selectedCategory ? _self.selectedCategory : selectedCategory // ignore: cast_nullable_to_non_nullable
as String,selectedImage: freezed == selectedImage ? _self.selectedImage : selectedImage // ignore: cast_nullable_to_non_nullable
as File?,isLoadingMatching: null == isLoadingMatching ? _self.isLoadingMatching : isLoadingMatching // ignore: cast_nullable_to_non_nullable
as bool,matchingClothes: null == matchingClothes ? _self.matchingClothes : matchingClothes // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,successMessage: freezed == successMessage ? _self.successMessage : successMessage // ignore: cast_nullable_to_non_nullable
as String?,awaitingCategoryConfirmation: null == awaitingCategoryConfirmation ? _self.awaitingCategoryConfirmation : awaitingCategoryConfirmation // ignore: cast_nullable_to_non_nullable
as bool,detectedCategory: freezed == detectedCategory ? _self.detectedCategory : detectedCategory // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on

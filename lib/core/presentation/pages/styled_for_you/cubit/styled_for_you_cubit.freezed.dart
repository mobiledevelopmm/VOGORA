// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'styled_for_you_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StyledForYouState {

 List<OutfitItem> get outfits; String get selectedCategory; Set<String> get savedOutfitIds; bool get isLoading; String? get errorMessage; String? get message;
/// Create a copy of StyledForYouState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StyledForYouStateCopyWith<StyledForYouState> get copyWith => _$StyledForYouStateCopyWithImpl<StyledForYouState>(this as StyledForYouState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StyledForYouState&&const DeepCollectionEquality().equals(other.outfits, outfits)&&(identical(other.selectedCategory, selectedCategory) || other.selectedCategory == selectedCategory)&&const DeepCollectionEquality().equals(other.savedOutfitIds, savedOutfitIds)&&(identical(other.isLoading, isLoading) || other.isLoading == isLoading)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(outfits),selectedCategory,const DeepCollectionEquality().hash(savedOutfitIds),isLoading,errorMessage,message);

@override
String toString() {
  return 'StyledForYouState(outfits: $outfits, selectedCategory: $selectedCategory, savedOutfitIds: $savedOutfitIds, isLoading: $isLoading, errorMessage: $errorMessage, message: $message)';
}


}

/// @nodoc
abstract mixin class $StyledForYouStateCopyWith<$Res>  {
  factory $StyledForYouStateCopyWith(StyledForYouState value, $Res Function(StyledForYouState) _then) = _$StyledForYouStateCopyWithImpl;
@useResult
$Res call({
 List<OutfitItem> outfits, String selectedCategory, Set<String> savedOutfitIds, bool isLoading, String? errorMessage, String? message
});




}
/// @nodoc
class _$StyledForYouStateCopyWithImpl<$Res>
    implements $StyledForYouStateCopyWith<$Res> {
  _$StyledForYouStateCopyWithImpl(this._self, this._then);

  final StyledForYouState _self;
  final $Res Function(StyledForYouState) _then;

/// Create a copy of StyledForYouState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? outfits = null,Object? selectedCategory = null,Object? savedOutfitIds = null,Object? isLoading = null,Object? errorMessage = freezed,Object? message = freezed,}) {
  return _then(_self.copyWith(
outfits: null == outfits ? _self.outfits : outfits // ignore: cast_nullable_to_non_nullable
as List<OutfitItem>,selectedCategory: null == selectedCategory ? _self.selectedCategory : selectedCategory // ignore: cast_nullable_to_non_nullable
as String,savedOutfitIds: null == savedOutfitIds ? _self.savedOutfitIds : savedOutfitIds // ignore: cast_nullable_to_non_nullable
as Set<String>,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [StyledForYouState].
extension StyledForYouStatePatterns on StyledForYouState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StyledForYouState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StyledForYouState() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StyledForYouState value)  $default,){
final _that = this;
switch (_that) {
case _StyledForYouState():
return $default(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StyledForYouState value)?  $default,){
final _that = this;
switch (_that) {
case _StyledForYouState() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<OutfitItem> outfits,  String selectedCategory,  Set<String> savedOutfitIds,  bool isLoading,  String? errorMessage,  String? message)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StyledForYouState() when $default != null:
return $default(_that.outfits,_that.selectedCategory,_that.savedOutfitIds,_that.isLoading,_that.errorMessage,_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<OutfitItem> outfits,  String selectedCategory,  Set<String> savedOutfitIds,  bool isLoading,  String? errorMessage,  String? message)  $default,) {final _that = this;
switch (_that) {
case _StyledForYouState():
return $default(_that.outfits,_that.selectedCategory,_that.savedOutfitIds,_that.isLoading,_that.errorMessage,_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<OutfitItem> outfits,  String selectedCategory,  Set<String> savedOutfitIds,  bool isLoading,  String? errorMessage,  String? message)?  $default,) {final _that = this;
switch (_that) {
case _StyledForYouState() when $default != null:
return $default(_that.outfits,_that.selectedCategory,_that.savedOutfitIds,_that.isLoading,_that.errorMessage,_that.message);case _:
  return null;

}
}

}

/// @nodoc


class _StyledForYouState implements StyledForYouState {
  const _StyledForYouState({this.outfits = const [], this.selectedCategory = 'All', this.savedOutfitIds = const {}, this.isLoading = false, this.errorMessage, this.message});
  

@override@JsonKey() final  List<OutfitItem> outfits;
@override@JsonKey() final  String selectedCategory;
@override@JsonKey() final  Set<String> savedOutfitIds;
@override@JsonKey() final  bool isLoading;
@override final  String? errorMessage;
@override final  String? message;

/// Create a copy of StyledForYouState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StyledForYouStateCopyWith<_StyledForYouState> get copyWith => __$StyledForYouStateCopyWithImpl<_StyledForYouState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _StyledForYouState&&const DeepCollectionEquality().equals(other.outfits, outfits)&&(identical(other.selectedCategory, selectedCategory) || other.selectedCategory == selectedCategory)&&const DeepCollectionEquality().equals(other.savedOutfitIds, savedOutfitIds)&&(identical(other.isLoading, isLoading) || other.isLoading == isLoading)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(outfits),selectedCategory,const DeepCollectionEquality().hash(savedOutfitIds),isLoading,errorMessage,message);

@override
String toString() {
  return 'StyledForYouState(outfits: $outfits, selectedCategory: $selectedCategory, savedOutfitIds: $savedOutfitIds, isLoading: $isLoading, errorMessage: $errorMessage, message: $message)';
}


}

/// @nodoc
abstract mixin class _$StyledForYouStateCopyWith<$Res> implements $StyledForYouStateCopyWith<$Res> {
  factory _$StyledForYouStateCopyWith(_StyledForYouState value, $Res Function(_StyledForYouState) _then) = __$StyledForYouStateCopyWithImpl;
@override @useResult
$Res call({
 List<OutfitItem> outfits, String selectedCategory, Set<String> savedOutfitIds, bool isLoading, String? errorMessage, String? message
});




}
/// @nodoc
class __$StyledForYouStateCopyWithImpl<$Res>
    implements _$StyledForYouStateCopyWith<$Res> {
  __$StyledForYouStateCopyWithImpl(this._self, this._then);

  final _StyledForYouState _self;
  final $Res Function(_StyledForYouState) _then;

/// Create a copy of StyledForYouState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? outfits = null,Object? selectedCategory = null,Object? savedOutfitIds = null,Object? isLoading = null,Object? errorMessage = freezed,Object? message = freezed,}) {
  return _then(_StyledForYouState(
outfits: null == outfits ? _self.outfits : outfits // ignore: cast_nullable_to_non_nullable
as List<OutfitItem>,selectedCategory: null == selectedCategory ? _self.selectedCategory : selectedCategory // ignore: cast_nullable_to_non_nullable
as String,savedOutfitIds: null == savedOutfitIds ? _self.savedOutfitIds : savedOutfitIds // ignore: cast_nullable_to_non_nullable
as Set<String>,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on

// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'body_measurements_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BodyMeasurementsState {

 BodyMeasurementsStatus get status; double? get height; double? get weight; double? get shoulder; double? get bust; double? get waist; double? get hip; String? get heightUnit; String? get weightUnit; String? get shoulderUnit; String? get bustUnit; String? get waistUnit; String? get hipUnit; String? get bodyShape; String? get errorMessage;
/// Create a copy of BodyMeasurementsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BodyMeasurementsStateCopyWith<BodyMeasurementsState> get copyWith => _$BodyMeasurementsStateCopyWithImpl<BodyMeasurementsState>(this as BodyMeasurementsState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BodyMeasurementsState&&(identical(other.status, status) || other.status == status)&&(identical(other.height, height) || other.height == height)&&(identical(other.weight, weight) || other.weight == weight)&&(identical(other.shoulder, shoulder) || other.shoulder == shoulder)&&(identical(other.bust, bust) || other.bust == bust)&&(identical(other.waist, waist) || other.waist == waist)&&(identical(other.hip, hip) || other.hip == hip)&&(identical(other.heightUnit, heightUnit) || other.heightUnit == heightUnit)&&(identical(other.weightUnit, weightUnit) || other.weightUnit == weightUnit)&&(identical(other.shoulderUnit, shoulderUnit) || other.shoulderUnit == shoulderUnit)&&(identical(other.bustUnit, bustUnit) || other.bustUnit == bustUnit)&&(identical(other.waistUnit, waistUnit) || other.waistUnit == waistUnit)&&(identical(other.hipUnit, hipUnit) || other.hipUnit == hipUnit)&&(identical(other.bodyShape, bodyShape) || other.bodyShape == bodyShape)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage));
}


@override
int get hashCode => Object.hash(runtimeType,status,height,weight,shoulder,bust,waist,hip,heightUnit,weightUnit,shoulderUnit,bustUnit,waistUnit,hipUnit,bodyShape,errorMessage);

@override
String toString() {
  return 'BodyMeasurementsState(status: $status, height: $height, weight: $weight, shoulder: $shoulder, bust: $bust, waist: $waist, hip: $hip, heightUnit: $heightUnit, weightUnit: $weightUnit, shoulderUnit: $shoulderUnit, bustUnit: $bustUnit, waistUnit: $waistUnit, hipUnit: $hipUnit, bodyShape: $bodyShape, errorMessage: $errorMessage)';
}


}

/// @nodoc
abstract mixin class $BodyMeasurementsStateCopyWith<$Res>  {
  factory $BodyMeasurementsStateCopyWith(BodyMeasurementsState value, $Res Function(BodyMeasurementsState) _then) = _$BodyMeasurementsStateCopyWithImpl;
@useResult
$Res call({
 BodyMeasurementsStatus status, double? height, double? weight, double? shoulder, double? bust, double? waist, double? hip, String? heightUnit, String? weightUnit, String? shoulderUnit, String? bustUnit, String? waistUnit, String? hipUnit, String? bodyShape, String? errorMessage
});




}
/// @nodoc
class _$BodyMeasurementsStateCopyWithImpl<$Res>
    implements $BodyMeasurementsStateCopyWith<$Res> {
  _$BodyMeasurementsStateCopyWithImpl(this._self, this._then);

  final BodyMeasurementsState _self;
  final $Res Function(BodyMeasurementsState) _then;

/// Create a copy of BodyMeasurementsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? height = freezed,Object? weight = freezed,Object? shoulder = freezed,Object? bust = freezed,Object? waist = freezed,Object? hip = freezed,Object? heightUnit = freezed,Object? weightUnit = freezed,Object? shoulderUnit = freezed,Object? bustUnit = freezed,Object? waistUnit = freezed,Object? hipUnit = freezed,Object? bodyShape = freezed,Object? errorMessage = freezed,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as BodyMeasurementsStatus,height: freezed == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double?,weight: freezed == weight ? _self.weight : weight // ignore: cast_nullable_to_non_nullable
as double?,shoulder: freezed == shoulder ? _self.shoulder : shoulder // ignore: cast_nullable_to_non_nullable
as double?,bust: freezed == bust ? _self.bust : bust // ignore: cast_nullable_to_non_nullable
as double?,waist: freezed == waist ? _self.waist : waist // ignore: cast_nullable_to_non_nullable
as double?,hip: freezed == hip ? _self.hip : hip // ignore: cast_nullable_to_non_nullable
as double?,heightUnit: freezed == heightUnit ? _self.heightUnit : heightUnit // ignore: cast_nullable_to_non_nullable
as String?,weightUnit: freezed == weightUnit ? _self.weightUnit : weightUnit // ignore: cast_nullable_to_non_nullable
as String?,shoulderUnit: freezed == shoulderUnit ? _self.shoulderUnit : shoulderUnit // ignore: cast_nullable_to_non_nullable
as String?,bustUnit: freezed == bustUnit ? _self.bustUnit : bustUnit // ignore: cast_nullable_to_non_nullable
as String?,waistUnit: freezed == waistUnit ? _self.waistUnit : waistUnit // ignore: cast_nullable_to_non_nullable
as String?,hipUnit: freezed == hipUnit ? _self.hipUnit : hipUnit // ignore: cast_nullable_to_non_nullable
as String?,bodyShape: freezed == bodyShape ? _self.bodyShape : bodyShape // ignore: cast_nullable_to_non_nullable
as String?,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [BodyMeasurementsState].
extension BodyMeasurementsStatePatterns on BodyMeasurementsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BodyMeasurementsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BodyMeasurementsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BodyMeasurementsState value)  $default,){
final _that = this;
switch (_that) {
case _BodyMeasurementsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BodyMeasurementsState value)?  $default,){
final _that = this;
switch (_that) {
case _BodyMeasurementsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( BodyMeasurementsStatus status,  double? height,  double? weight,  double? shoulder,  double? bust,  double? waist,  double? hip,  String? heightUnit,  String? weightUnit,  String? shoulderUnit,  String? bustUnit,  String? waistUnit,  String? hipUnit,  String? bodyShape,  String? errorMessage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BodyMeasurementsState() when $default != null:
return $default(_that.status,_that.height,_that.weight,_that.shoulder,_that.bust,_that.waist,_that.hip,_that.heightUnit,_that.weightUnit,_that.shoulderUnit,_that.bustUnit,_that.waistUnit,_that.hipUnit,_that.bodyShape,_that.errorMessage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( BodyMeasurementsStatus status,  double? height,  double? weight,  double? shoulder,  double? bust,  double? waist,  double? hip,  String? heightUnit,  String? weightUnit,  String? shoulderUnit,  String? bustUnit,  String? waistUnit,  String? hipUnit,  String? bodyShape,  String? errorMessage)  $default,) {final _that = this;
switch (_that) {
case _BodyMeasurementsState():
return $default(_that.status,_that.height,_that.weight,_that.shoulder,_that.bust,_that.waist,_that.hip,_that.heightUnit,_that.weightUnit,_that.shoulderUnit,_that.bustUnit,_that.waistUnit,_that.hipUnit,_that.bodyShape,_that.errorMessage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( BodyMeasurementsStatus status,  double? height,  double? weight,  double? shoulder,  double? bust,  double? waist,  double? hip,  String? heightUnit,  String? weightUnit,  String? shoulderUnit,  String? bustUnit,  String? waistUnit,  String? hipUnit,  String? bodyShape,  String? errorMessage)?  $default,) {final _that = this;
switch (_that) {
case _BodyMeasurementsState() when $default != null:
return $default(_that.status,_that.height,_that.weight,_that.shoulder,_that.bust,_that.waist,_that.hip,_that.heightUnit,_that.weightUnit,_that.shoulderUnit,_that.bustUnit,_that.waistUnit,_that.hipUnit,_that.bodyShape,_that.errorMessage);case _:
  return null;

}
}

}

/// @nodoc


class _BodyMeasurementsState implements BodyMeasurementsState {
  const _BodyMeasurementsState({this.status = BodyMeasurementsStatus.initial, this.height, this.weight, this.shoulder, this.bust, this.waist, this.hip, this.heightUnit, this.weightUnit, this.shoulderUnit, this.bustUnit, this.waistUnit, this.hipUnit, this.bodyShape, this.errorMessage});
  

@override@JsonKey() final  BodyMeasurementsStatus status;
@override final  double? height;
@override final  double? weight;
@override final  double? shoulder;
@override final  double? bust;
@override final  double? waist;
@override final  double? hip;
@override final  String? heightUnit;
@override final  String? weightUnit;
@override final  String? shoulderUnit;
@override final  String? bustUnit;
@override final  String? waistUnit;
@override final  String? hipUnit;
@override final  String? bodyShape;
@override final  String? errorMessage;

/// Create a copy of BodyMeasurementsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BodyMeasurementsStateCopyWith<_BodyMeasurementsState> get copyWith => __$BodyMeasurementsStateCopyWithImpl<_BodyMeasurementsState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BodyMeasurementsState&&(identical(other.status, status) || other.status == status)&&(identical(other.height, height) || other.height == height)&&(identical(other.weight, weight) || other.weight == weight)&&(identical(other.shoulder, shoulder) || other.shoulder == shoulder)&&(identical(other.bust, bust) || other.bust == bust)&&(identical(other.waist, waist) || other.waist == waist)&&(identical(other.hip, hip) || other.hip == hip)&&(identical(other.heightUnit, heightUnit) || other.heightUnit == heightUnit)&&(identical(other.weightUnit, weightUnit) || other.weightUnit == weightUnit)&&(identical(other.shoulderUnit, shoulderUnit) || other.shoulderUnit == shoulderUnit)&&(identical(other.bustUnit, bustUnit) || other.bustUnit == bustUnit)&&(identical(other.waistUnit, waistUnit) || other.waistUnit == waistUnit)&&(identical(other.hipUnit, hipUnit) || other.hipUnit == hipUnit)&&(identical(other.bodyShape, bodyShape) || other.bodyShape == bodyShape)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage));
}


@override
int get hashCode => Object.hash(runtimeType,status,height,weight,shoulder,bust,waist,hip,heightUnit,weightUnit,shoulderUnit,bustUnit,waistUnit,hipUnit,bodyShape,errorMessage);

@override
String toString() {
  return 'BodyMeasurementsState(status: $status, height: $height, weight: $weight, shoulder: $shoulder, bust: $bust, waist: $waist, hip: $hip, heightUnit: $heightUnit, weightUnit: $weightUnit, shoulderUnit: $shoulderUnit, bustUnit: $bustUnit, waistUnit: $waistUnit, hipUnit: $hipUnit, bodyShape: $bodyShape, errorMessage: $errorMessage)';
}


}

/// @nodoc
abstract mixin class _$BodyMeasurementsStateCopyWith<$Res> implements $BodyMeasurementsStateCopyWith<$Res> {
  factory _$BodyMeasurementsStateCopyWith(_BodyMeasurementsState value, $Res Function(_BodyMeasurementsState) _then) = __$BodyMeasurementsStateCopyWithImpl;
@override @useResult
$Res call({
 BodyMeasurementsStatus status, double? height, double? weight, double? shoulder, double? bust, double? waist, double? hip, String? heightUnit, String? weightUnit, String? shoulderUnit, String? bustUnit, String? waistUnit, String? hipUnit, String? bodyShape, String? errorMessage
});




}
/// @nodoc
class __$BodyMeasurementsStateCopyWithImpl<$Res>
    implements _$BodyMeasurementsStateCopyWith<$Res> {
  __$BodyMeasurementsStateCopyWithImpl(this._self, this._then);

  final _BodyMeasurementsState _self;
  final $Res Function(_BodyMeasurementsState) _then;

/// Create a copy of BodyMeasurementsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? height = freezed,Object? weight = freezed,Object? shoulder = freezed,Object? bust = freezed,Object? waist = freezed,Object? hip = freezed,Object? heightUnit = freezed,Object? weightUnit = freezed,Object? shoulderUnit = freezed,Object? bustUnit = freezed,Object? waistUnit = freezed,Object? hipUnit = freezed,Object? bodyShape = freezed,Object? errorMessage = freezed,}) {
  return _then(_BodyMeasurementsState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as BodyMeasurementsStatus,height: freezed == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double?,weight: freezed == weight ? _self.weight : weight // ignore: cast_nullable_to_non_nullable
as double?,shoulder: freezed == shoulder ? _self.shoulder : shoulder // ignore: cast_nullable_to_non_nullable
as double?,bust: freezed == bust ? _self.bust : bust // ignore: cast_nullable_to_non_nullable
as double?,waist: freezed == waist ? _self.waist : waist // ignore: cast_nullable_to_non_nullable
as double?,hip: freezed == hip ? _self.hip : hip // ignore: cast_nullable_to_non_nullable
as double?,heightUnit: freezed == heightUnit ? _self.heightUnit : heightUnit // ignore: cast_nullable_to_non_nullable
as String?,weightUnit: freezed == weightUnit ? _self.weightUnit : weightUnit // ignore: cast_nullable_to_non_nullable
as String?,shoulderUnit: freezed == shoulderUnit ? _self.shoulderUnit : shoulderUnit // ignore: cast_nullable_to_non_nullable
as String?,bustUnit: freezed == bustUnit ? _self.bustUnit : bustUnit // ignore: cast_nullable_to_non_nullable
as String?,waistUnit: freezed == waistUnit ? _self.waistUnit : waistUnit // ignore: cast_nullable_to_non_nullable
as String?,hipUnit: freezed == hipUnit ? _self.hipUnit : hipUnit // ignore: cast_nullable_to_non_nullable
as String?,bodyShape: freezed == bodyShape ? _self.bodyShape : bodyShape // ignore: cast_nullable_to_non_nullable
as String?,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on

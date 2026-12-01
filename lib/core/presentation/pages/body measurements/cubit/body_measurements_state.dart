
import 'package:freezed_annotation/freezed_annotation.dart';

part 'body_measurements_state.freezed.dart';

enum BodyMeasurementsStatus {
  initial,
  loading,
  saving,
  success,
  failure,
}

@freezed
abstract class BodyMeasurementsState with _$BodyMeasurementsState {
  const factory BodyMeasurementsState({
    @Default(BodyMeasurementsStatus.initial)
    BodyMeasurementsStatus status,

    double? height,
    double? weight,
    double? shoulder,
    double? bust,
    double? waist,
    double? hip,

    String? heightUnit,
    String? weightUnit,
    String? shoulderUnit,
    String? bustUnit,
    String? waistUnit,
    String? hipUnit,

    String? bodyShape,
    String? errorMessage,
  }) = _BodyMeasurementsState;
}

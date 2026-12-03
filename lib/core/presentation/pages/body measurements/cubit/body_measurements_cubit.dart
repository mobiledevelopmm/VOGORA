
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../data/services/style_profile_service.dart';
import 'body_measurements_state.dart';

class BodyMeasurementsCubit extends Cubit<BodyMeasurementsState> {
  final StyleProfileService _styleProfileService;

  BodyMeasurementsCubit(this._styleProfileService)
      : super(const BodyMeasurementsState());

  double _toCm(double value, String unit) {
    return unit == 'in' ? value * 2.54 : value;
  }

  double? _toDouble(dynamic value) {
    if (value == null) return null;

    final number = value is num
        ? value.toDouble()
        : double.tryParse(value.toString());

    if (number == null || number <= 0) {
      return null;
    }

    return number;
  }


  Future<void> loadSavedMeasurements() async {
    emit(
      state.copyWith(
        status: BodyMeasurementsStatus.loading,
        height: null,
        weight: null,
        shoulder: null,
        bust: null,
        waist: null,
        hip: null,
        heightUnit: null,
        weightUnit: null,
        shoulderUnit: null,
        bustUnit: null,
        waistUnit: null,
        hipUnit: null,
        bodyShape: null,
        errorMessage: null,
      ),
    );

    try {
      final profile = await _styleProfileService.getStyleProfile();

      if (profile == null) {
        emit(
          state.copyWith(
            status: BodyMeasurementsStatus.initial,
          ),
        );
        return;
      }

      final measurements =
      profile['bodyMeasurements'] as Map<String, dynamic>?;

      if (measurements == null) {
        emit(
          state.copyWith(
            status: BodyMeasurementsStatus.initial,
          ),
        );
        return;
      }

      final units =
          measurements['units'] as Map<String, dynamic>? ?? {};

      emit(
        state.copyWith(
          status: BodyMeasurementsStatus.success,
          height: _toDouble(measurements['height']),
          weight: _toDouble(measurements['weight']),
          shoulder: _toDouble(measurements['shoulder']),
          bust: _toDouble(measurements['bust']),
          waist: _toDouble(measurements['waist']),
          hip: _toDouble(measurements['hip']),
          heightUnit: units['height']?.toString() ?? 'cm',
          weightUnit: units['weight']?.toString() ?? 'kg',
          shoulderUnit: units['shoulder']?.toString() ?? 'cm',
          bustUnit: units['bust']?.toString() ?? 'cm',
          waistUnit: units['waist']?.toString() ?? 'cm',
          hipUnit: units['hip']?.toString() ?? 'cm',
          bodyShape: profile['bodyShape']?.toString(),
          errorMessage: null,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: BodyMeasurementsStatus.failure,
          errorMessage: 'Unable to load your saved measurements.',
        ),
      );
    }
  }


  Future<bool> calculateAndSave({
    required String gender,
    required double height,
    required double weight,
    required double shoulder,
    required double bust,
    required double waist,
    required double hip,
    required String heightUnit,
    required String weightUnit,
    required String shoulderUnit,
    required String bustUnit,
    required String waistUnit,
    required String hipUnit,
    required String undertone,
  }) async {
    if (bust <= 0 || waist <= 0 || hip <= 0) {
      emit(
        state.copyWith(
          status: BodyMeasurementsStatus.failure,
          errorMessage: 'Please enter valid body measurements.',
        ),
      );
      return false;
    }

    emit(
      state.copyWith(
        status: BodyMeasurementsStatus.saving,
        errorMessage: null,
      ),
    );

    try {
      final bustCm = _toCm(bust, bustUnit);
      final waistCm = _toCm(waist, waistUnit);
      final hipCm = _toCm(hip, hipUnit);

      final bodyShape = _calculateBodyShape(
        gender: gender,
        bust: bustCm,
        waist: waistCm,
        hip: hipCm,
      );

      await _styleProfileService.saveBodyMeasurements(
        undertone: undertone,
        height: height,
        weight: weight,
        shoulder: shoulder,
        bust: bust,
        waist: waist,
        hip: hip,
        units: {
          'height': heightUnit,
          'weight': weightUnit,
          'shoulder': shoulderUnit,
          'bust': bustUnit,
          'waist': waistUnit,
          'hip': hipUnit,
        },
        bodyShape: bodyShape,
      );

      emit(
        state.copyWith(
          status: BodyMeasurementsStatus.success,
          bodyShape: bodyShape,
          errorMessage: null,
        ),
      );

      return true;
    } catch (error) {
      emit(
        state.copyWith(
          status: BodyMeasurementsStatus.failure,
          errorMessage:
          'Unable to save your measurements. Please try again.',
        ),
      );

      return false;
    }
  }

  String _calculateBodyShape({
    required String gender,
    required double bust,
    required double waist,
    required double hip,
  }) {
    final normalizedGender = gender.trim().toLowerCase();

    if (normalizedGender == 'male') {
      return _calculateMaleBodyShape(
        bust: bust,
        waist: waist,
        hip: hip,
      );
    }

    return _calculateFemaleBodyShape(
      bust: bust,
      waist: waist,
      hip: hip,
    );
  }

  // FEMALE BODY SHAPES
  String _calculateFemaleBodyShape({
    required double bust,
    required double waist,
    required double hip,
  }) {
    final upperLowerDifference =
        (bust - hip).abs() / ((bust + hip) / 2);

    final upperLowerBalanced = upperLowerDifference <= 0.05;

    final definedWaist =
        waist <= bust * 0.75 && waist <= hip * 0.75;

    final prominentWaist =
        waist >= bust * 0.90 && waist >= hip * 0.90;

    if (prominentWaist) {
      return 'Apple';
    }

    if (upperLowerBalanced && definedWaist) {
      return 'Hourglass';
    }

    if (upperLowerBalanced) {
      return 'Rectangle';
    }

    if (hip > bust * 1.05) {
      return 'Pear';
    }

    if (bust > hip * 1.05) {
      return 'Inverted Triangle';
    }

    return 'Rectangle';
  }

  // MALE BODY SHAPES
  String _calculateMaleBodyShape({
    required double bust,
    required double waist,
    required double hip,
  }) {
    if (waist >= bust * 0.95 &&
        waist >= hip * 0.95) {
      return 'Oval';
    }

    if (hip > bust * 1.05 ||
        waist > bust * 1.05) {
      return 'Triangle';
    }

    if (bust > waist * 1.10 &&
        bust > hip * 1.10) {
      return 'Inverted Triangle';
    }

    if (bust > waist * 1.05 &&
        bust >= hip * 0.95) {
      return 'Trapezoid';
    }

    return 'Rectangle';
  }
}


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

  Future<bool> calculateAndSave({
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
      // Convert body shape measurements to cm before calculation.
      final bustCm = _toCm(bust, bustUnit);
      final waistCm = _toCm(waist, waistUnit);
      final hipCm = _toCm(hip, hipUnit);

      final bodyShape = _calculateBodyShape(
        bust: bustCm,
        waist: waistCm,
        hip: hipCm,
      );

      // Save original values with their individual units.
      await _styleProfileService.saveBodyMeasurements(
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
}

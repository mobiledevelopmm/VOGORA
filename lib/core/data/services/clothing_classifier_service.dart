
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class ClothingClassifierService {
  Interpreter? _interpreter;

  static const String _modelPath =
      'assets/models/clothing_model.tflite';

  static const int _imageSize = 224;
  static const double _confidenceThreshold = 0.50;
  Future<void> loadModel() async {
    if (_interpreter != null) return;

    try {
      _interpreter = await Interpreter.fromAsset(_modelPath);

      debugPrint('========== MODEL LOADED ==========');
      debugPrint('Input Shape: ${_interpreter!.getInputTensor(0).shape}');
      debugPrint('Output Shape: ${_interpreter!.getOutputTensor(0).shape}');
    } catch (e) {
      debugPrint('Model loading error: $e');
      rethrow;
    }
  }

  Future<String?> classifyImage(File imageFile) async {
    try {
      await loadModel();

      // Read image
      final bytes = await imageFile.readAsBytes();
      final decodedImage = img.decodeImage(bytes);

      if (decodedImage == null) {
        debugPrint('Image decoding failed.');
        return null;
      }

      // Resize image
      final resizedImage = img.copyResize(
        decodedImage,
        width: _imageSize,
        height: _imageSize,
      );

      // Prepare input: [1, 224, 224, 3]
      final input = [
        List.generate(_imageSize, (y) {
          return List.generate(_imageSize, (x) {
            final pixel = resizedImage.getPixel(x, y);

            return [
              pixel.r.toDouble(),
              pixel.g.toDouble(),
              pixel.b.toDouble(),
            ];
          });
        }),
      ];

      // Prepare output: [1, 2]
      final output = [
        List<double>.filled(2, 0.0),
      ];

      // Run model
      _interpreter!.run(input, output);

      final scores = output[0];

      debugPrint('========== CLOTHING MODEL ==========');
      debugPrint('Raw Output: $scores');
      debugPrint('Pants Score: ${scores[0]}');
      debugPrint('Shirt Score: ${scores[1]}');

      final pantsScore = scores[0];
      final shirtScore = scores[1];

      // Check invalid output
      if (!pantsScore.isFinite || !shirtScore.isFinite) {
        debugPrint('Invalid model output.');
        return null;
      }

      // Convert scores to relative confidence
      final total = pantsScore + shirtScore;

      if (total <= 0) {
        debugPrint('Invalid total score: $total');
        return null;
      }

      final pantsConfidence = pantsScore / total;
      final shirtConfidence = shirtScore / total;

      final maxConfidence = math.max(
        pantsConfidence,
        shirtConfidence,
      );

      debugPrint('Pants Confidence: $pantsConfidence');
      debugPrint('Shirt Confidence: $shirtConfidence');
      debugPrint('Max Confidence: $maxConfidence');

      // Confidence check
      if (maxConfidence < _confidenceThreshold) {
        debugPrint('Result: Cannot recognize clothing.');
        return null;
      }

      final predictedCategory =
      pantsConfidence > shirtConfidence ? 'Pants' : 'Shirt';

      debugPrint('Predicted Category: $predictedCategory');
      debugPrint('===================================');

      return predictedCategory;
    } catch (e, stackTrace) {
      debugPrint('Clothing classification error: $e');
      debugPrintStack(stackTrace: stackTrace);
      return null;
    }
  }

  void dispose() {
    _interpreter?.close();
    _interpreter = null;
  }
}

import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class TfliteService {
  TfliteService._();
  static final instance = TfliteService._();

  Interpreter? _interpreter;
  List<String>? _labels;

  bool get isReady => _interpreter != null;

  Future<void> warmUp(String modelPath) async {
    if (_interpreter != null) return;
    final options = InterpreterOptions()..threads = 2;
    _interpreter = Interpreter.fromFile(File(modelPath), options: options);
    await _loadLabels();
  }

  Future<void> _loadLabels() async {
    if (_labels != null) return;
    try {
      final labelsString = await rootBundle.loadString('assets/labels.txt');
      _labels = labelsString
          .split('\n')
          .where((line) => line.trim().isNotEmpty)
          .toList();
    } catch (e) {
      debugPrint('Error loading labels: $e');
      _labels = [];
    }
  }

  Future<Map<String, double>> classifyImage(String imagePath) async {
    final interpreter = _interpreter;
    if (interpreter == null) return {};

    final file = File(imagePath);
    if (!await file.exists()) return {};

    final bytes = await file.readAsBytes();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return {};

    final resized = img.copyResize(decoded, width: 224, height: 224);

    final input = List.generate(
      1,
      (_) => List.generate(
        224,
        (y) => List.generate(
          224,
          (x) => List.generate(3, (c) {
            final p = resized.getPixel(x, y);
            // Convert to uint8 range (0-255) and clamp values
            final value = c == 0
                ? p.r
                : c == 1
                ? p.g
                : p.b;
            return value.clamp(0, 255);
          }),
        ),
      ),
    );

    final output = List.generate(1, (_) => List<int>.filled(2024, 0));

    interpreter.run(input, output);

    final probs = output[0];
    int maxV = -2147483648; // int.minValue
    int maxI = 0;
    for (int i = 0; i < probs.length; i++) {
      if (probs[i] > maxV) {
        maxV = probs[i];
        maxI = i;
      }
    }

    if (maxV == -2147483648) return {};

    // Convert int score to confidence (0.0 - 1.0)
    final totalScore = probs.reduce((a, b) => a + b);
    final confidence = totalScore > 0
        ? maxV.toDouble() / totalScore.toDouble()
        : 0.0;
    final normalizedConfidence = max(0.0, min(1.0, confidence));
    final label = _getLabel(maxI);
    return {label: normalizedConfidence};
  }

  String _getLabel(int index) {
    if (_labels == null || index < 0 || index >= _labels!.length) {
      return 'Unknown Food #$index';
    }
    return _labels![index];
  }

  Future<void> dispose() async {
    _interpreter?.close();
    _interpreter = null;
  }
}

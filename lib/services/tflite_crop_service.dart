import 'dart:io';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

import '../features/scan/models/scan_result.dart';

class TFLiteCropService {
  TFLiteCropService._();

  static final TFLiteCropService instance = TFLiteCropService._();

  Interpreter? _interpreter;
  List<String> _labels = [];

  Future<void> initialize() async {
    _interpreter = await Interpreter.fromAsset(
      'assets/ml/crop_disease_model.tflite',
    );

    final labelsData = await rootBundle.loadString('assets/ml/labels.txt');

    _labels = labelsData
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    print('TFLite model loaded. Labels: ${_labels.length}');
  }

  Future<ScanResult> analyzeCropImage(
      File imageFile,
      double lat,
      double lng,
      ) async {
    if (_interpreter == null) {
      await initialize();
    }

    final bytes = await imageFile.readAsBytes();
    final image = img.decodeImage(bytes);

    if (image == null) {
      throw Exception('Unable to read image');
    }

    final resizedImage = img.copyResize(
      image,
      width: 224,
      height: 224,
    );

    final input = _imageToInput(resizedImage);

    final output = List.generate(
      1,
          (_) => List.filled(_labels.length, 0),
    );

    _interpreter!.run(input, output);

    final predictions = output[0];

    int maxIndex = 0;
    int maxValue = predictions[0];

    for (int i = 1; i < predictions.length; i++) {
      if (predictions[i] > maxValue) {
        maxValue = predictions[i];
        maxIndex = i;
      }
    }

    final maxConfidence = maxValue / 255.0;

    final label = _labels[maxIndex];

    final parsed = _parseLabel(label);

    final cropType = parsed['crop']!;
    final diseaseName = parsed['disease']!;

    final health = diseaseName.toLowerCase().contains('healthy')
        ? CropHealth.healthy
        : CropHealth.disease;

    final healthScore = maxConfidence.clamp(0.0, 1.0);

    return ScanResult(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      cropType: cropType,
      health: health,
      healthScore: healthScore,
      ndviIndex: 0.0,
      issue: diseaseName,
      recommendation: _getRecommendation(cropType, diseaseName),
      latitude: lat,
      longitude: lng,
      imagePath: imageFile.path,
      scannedAt: DateTime.now(),
    );
  }

  List<List<List<List<int>>>> _imageToInput(img.Image image) {
    return [
      List.generate(224, (y) {
        return List.generate(224, (x) {
          final pixel = image.getPixel(x, y);

          final r = pixel.r.toInt();
          final g = pixel.g.toInt();
          final b = pixel.b.toInt();

          return [r, g, b];
        });
      }),
    ];
  }

  Map<String, String> _parseLabel(String label) {
    // Teachable Machine labels often come like: "0 Healthy"
    final cleanedLabel = label.replaceFirst(RegExp(r'^\d+\s+'), '').trim();

    return {
      'crop': 'Tomato',
      'disease': cleanedLabel.replaceAll('_', ' '),
    };
  }

  String _getRecommendation(String crop, String disease) {
    if (disease.toLowerCase().contains('healthy')) {
      return '$crop appears healthy. Continue regular monitoring.';
    }

    return 'Possible $disease detected in $crop. Consult agriculture expert before applying pesticide or fungicide.';
  }

  void dispose() {
    _interpreter?.close();
  }
}
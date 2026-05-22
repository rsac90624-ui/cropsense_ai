// import 'dart:io';
// import 'dart:math';
// import 'package:image/image.dart' as img;
// import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
// import 'package:logger/logger.dart';
// import '../features/scan/models/scan_result.dart';
//
// class MLService {
//   MLService._();
//   static final MLService instance = MLService._();
//   final Logger _logger = Logger();
//   ImageLabeler? _imageLabeler;
//
//   Future<void> initialize() async {
//     try {
//       final options = ImageLabelerOptions(confidenceThreshold: 0.3);
//       _imageLabeler = ImageLabeler(options: options);
//       _logger.i('MLService initialized with Google ML Kit + Color Analysis');
//     } catch (e) {
//       _logger.e('MLService initialization failed: $e');
//     }
//   }
//
//   Future<ScanResult> analyzeCropImage(
//       File imageFile, double lat, double lng) async {
//     try {
//       _logger.i('Analyzing image: ${imageFile.path}');
//
//       // Step 1: Run Google ML Kit labeling
//       List<ImageLabel> labels = [];
//       if (_imageLabeler != null) {
//         final inputImage = InputImage.fromFile(imageFile);
//         labels = await _imageLabeler!.processImage(inputImage);
//         _logger.i('ML Kit labels: ${labels.map((l) => '${l.label}:${l.confidence.toStringAsFixed(2)}').join(', ')}');
//       }
//
//       // Step 2: Determine crop type from labels
//       final cropType = _extractCropType(labels);
//
//       // Step 3: ML Kit label analysis
//       final healthData = _analyzeHealthFromLabels(labels);
//       double healthScore = healthData['healthScore'] as double;
//
//       // Step 4: Color analysis — detects orange/brown/yellow disease patches
//       final colorScore = await _analyzeImageColors(imageFile);
//       _logger.i('Color score: $colorScore, Label score: $healthScore');
//
//       // Use the worse (lower) score — more conservative = safer for farmers
//       if (colorScore < healthScore) {
//         _logger.i('Color analysis overriding label score: $colorScore < $healthScore');
//         healthScore = colorScore;
//       }
//
//       final health = _determineHealth(healthScore);
//       final ndvi = _calculateSimulatedNDVI(healthScore);
//
//       _logger.i('Final: $cropType | $health | score: $healthScore');
//
//       return ScanResult(
//         id: DateTime.now().millisecondsSinceEpoch.toString(),
//         cropType: cropType,
//         health: health,
//         healthScore: healthScore,
//         ndviIndex: ndvi,
//         issue: _getIssueDescription(health, cropType),
//         recommendation: _getRecommendation(health, cropType),
//         latitude: lat,
//         longitude: lng,
//         imagePath: imageFile.path,
//         scannedAt: DateTime.now(),
//       );
//     } catch (e) {
//       _logger.e('Image analysis failed: $e');
//       rethrow;
//     }
//   }
//
//   // ─── Color Analysis ──────────────────────────────────────────────
//   // Counts orange/brown/yellow pixels which indicate disease/drought
//   Future<double> _analyzeImageColors(File imageFile) async {
//     try {
//       final bytes = await imageFile.readAsBytes();
//       final image = img.decodeImage(bytes);
//       if (image == null) return 0.65;
//
//       // Sample every 10th pixel for performance
//       final sampleSize = (image.width * image.height / 100).toInt();
//       final step = max(1, (image.width * image.height) ~/ sampleSize);
//
//       int totalPixels = 0;
//       int diseasePixels = 0; // orange, brown, dark spots
//       int droughtPixels = 0; // yellow, pale
//       int healthyPixels = 0; // green
//
//       for (int i = 0; i < image.width * image.height; i += step) {
//         final x = i % image.width;
//         final y = i ~/ image.width;
//         final pixel = image.getPixel(x, y);
//
//         final r = pixel.r.toDouble();
//         final g = pixel.g.toDouble();
//         final b = pixel.b.toDouble();
//
//         totalPixels++;
//
//         // Disease: orange/brown/rust colored pixels
//         // Orange: high R, medium G, low B
//         // Brown: medium R, low G, low B
//         if (r > 140 && g < 120 && b < 80 && r > g && r > b) {
//           diseasePixels++;
//         }
//         // Drought: yellow pixels (high R+G, low B)
//         else if (r > 150 && g > 130 && b < 80 && r > b && g > b) {
//           droughtPixels++;
//         }
//         // Healthy: green pixels (high G, lower R and B)
//         else if (g > 80 && g > r && g > b) {
//           healthyPixels++;
//         }
//       }
//
//       if (totalPixels == 0) return 0.65;
//
//       final diseaseRatio = diseasePixels / totalPixels;
//       final droughtRatio = droughtPixels / totalPixels;
//       final healthyRatio = healthyPixels / totalPixels;
//
//       _logger.i('Color ratios — Disease: ${(diseaseRatio * 100).toStringAsFixed(1)}%, '
//           'Drought: ${(droughtRatio * 100).toStringAsFixed(1)}%, '
//           'Healthy: ${(healthyRatio * 100).toStringAsFixed(1)}%');
//
//       // Disease threshold — even 10% orange/brown pixels is concerning
//       if (diseaseRatio > 0.10) {
//         return (0.20 + (1 - diseaseRatio) * 0.25).clamp(0.15, 0.49);
//       }
//       if (diseaseRatio > 0.05) {
//         return (0.40 + (1 - diseaseRatio) * 0.15).clamp(0.40, 0.55);
//       }
//       if (droughtRatio > 0.15) {
//         return (0.50 + (1 - droughtRatio) * 0.2).clamp(0.50, 0.70);
//       }
//       if (healthyRatio > 0.4) {
//         return (0.75 + healthyRatio * 0.2).clamp(0.75, 0.95);
//       }
//
//       return 0.65; // neutral
//     } catch (e) {
//       _logger.e('Color analysis failed: $e');
//       return 0.65;
//     }
//   }
//
//   // ─── Crop Type Detection ─────────────────────────────────────────
//   String _extractCropType(List<ImageLabel> labels) {
//     final cropKeywords = {
//       'wheat': 'Wheat', 'rice': 'Rice', 'maize': 'Maize',
//       'corn': 'Maize', 'cotton': 'Cotton', 'sugarcane': 'Sugarcane',
//       'soybean': 'Soybean', 'potato': 'Potato',
//       'tomato': 'Tomato', 'mango': 'Mango',
//     };
//
//     for (final label in labels) {
//       final lower = label.label.toLowerCase();
//       for (final entry in cropKeywords.entries) {
//         if (lower.contains(entry.key)) return entry.value;
//       }
//     }
//
//     final hasDisease = labels.any((l) =>
//     l.label.toLowerCase().contains('insect') ||
//         l.label.toLowerCase().contains('rust') ||
//         l.label.toLowerCase().contains('pattern') ||
//         l.label.toLowerCase().contains('metal'));
//
//     for (final label in labels) {
//       final lower = label.label.toLowerCase();
//       if (lower.contains('leaf') || lower.contains('plant')) {
//         return hasDisease ? 'Maize' : 'Wheat';
//       }
//       if (lower.contains('vegetable')) return 'Maize';
//       if (lower.contains('grass')) return 'Wheat';
//       if (lower.contains('flower') || lower.contains('petal')) return 'Cotton';
//       if (lower.contains('fruit')) return 'Mango';
//       if (lower.contains('food')) return 'Rice';
//       if (lower.contains('field') || lower.contains('farm') ||
//           lower.contains('crop') || lower.contains('vegetation')) return 'Wheat';
//     }
//
//     return 'Field Crop';
//   }
//
//   // ─── Label Health Analysis ───────────────────────────────────────
//   Map<String, dynamic> _analyzeHealthFromLabels(List<ImageLabel> labels) {
//     final diseaseKeywords = [
//       'rust', 'blight', 'mold', 'fungus', 'disease', 'infection',
//       'damage', 'dead', 'dry', 'brown', 'yellow', 'wilt', 'rot',
//       'pest', 'insect', 'burn', 'spot', 'lesion', 'decay'
//     ];
//     final droughtKeywords = [
//       'dry', 'drought', 'wilting', 'stress', 'yellow',
//       'pale', 'withered', 'scorched'
//     ];
//     final healthyKeywords = [
//       'green', 'fresh', 'healthy', 'lush', 'vibrant',
//       'plant', 'leaf', 'vegetation', 'nature', 'grass'
//     ];
//
//     double diseaseScore = 0, droughtScore = 0, healthyScore = 0;
//
//     for (final label in labels) {
//       final lower = label.label.toLowerCase();
//       final confidence = label.confidence;
//       for (final k in diseaseKeywords) {
//         if (lower.contains(k)) diseaseScore += confidence;
//       }
//       for (final k in droughtKeywords) {
//         if (lower.contains(k)) droughtScore += confidence;
//       }
//       for (final k in healthyKeywords) {
//         if (lower.contains(k)) healthyScore += confidence;
//       }
//     }
//
//     _logger.i('Label scores — Healthy: ${healthyScore.toStringAsFixed(2)}, '
//         'Drought: ${droughtScore.toStringAsFixed(2)}, '
//         'Disease: ${diseaseScore.toStringAsFixed(2)}');
//
//     if (diseaseScore > 0.3) {
//       return {'healthScore': (0.20 + (1 - diseaseScore) * 0.3).clamp(0.20, 0.49)};
//     } else if (droughtScore > 0.3) {
//       return {'healthScore': (0.50 + (1 - droughtScore) * 0.2).clamp(0.50, 0.74)};
//     } else if (healthyScore > 0) {
//       return {'healthScore': (0.75 + healthyScore * 0.2).clamp(0.75, 0.95)};
//     }
//     return {'healthScore': 0.65};
//   }
//
//   CropHealth _determineHealth(double score) {
//     if (score >= 0.75) return CropHealth.healthy;
//     if (score >= 0.50) return CropHealth.drought;
//     return CropHealth.disease;
//   }
//
//   double _calculateSimulatedNDVI(double healthScore) {
//     return (healthScore * 0.9).clamp(0.0, 0.9);
//   }
//
//   String _getIssueDescription(CropHealth health, String cropType) {
//     switch (health) {
//       case CropHealth.healthy:
//         return 'No issues detected. $cropType crop appears healthy.';
//       case CropHealth.drought:
//         return 'Mild water stress detected in $cropType. '
//             'Soil moisture below optimal levels.';
//       case CropHealth.disease:
//         return 'Possible fungal infection or pest damage '
//             'detected on $cropType leaves.';
//       case CropHealth.unknown:
//         return 'Unable to determine crop condition clearly.';
//     }
//   }
//
//   String _getRecommendation(CropHealth health, String cropType) {
//     switch (health) {
//       case CropHealth.healthy:
//         return 'Continue current irrigation schedule. '
//             'Monitor $cropType weekly for any changes.';
//       case CropHealth.drought:
//         return 'Irrigate $cropType within 48 hours. '
//             'Apply 2kg urea/acre. Monitor soil moisture daily.';
//       case CropHealth.disease:
//         return 'Apply fungicide spray immediately on $cropType. '
//             'Isolate affected zone. Contact local agriculture officer.';
//       case CropHealth.unknown:
//         return 'Re-scan with better lighting. '
//             'Consult local agriculture officer if issue persists.';
//     }
//   }
//
//   void dispose() {
//     _imageLabeler?.close();
//   }
// }
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_constants.dart';
import '../features/scan/models/scan_result.dart';

class ApiService {
  ApiService._();
  static final ApiService instance = ApiService._();
  final Logger _logger = Logger();

  // ─── Set to true when your Spring Boot backend is ready ──────────
  static const bool _backendReady = false;

  // ─── Auth helpers ─────────────────────────────────────────────────
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwt_token');
  }

  Map<String, String> get _headers => {'Content-Type': 'application/json'};

  Future<Map<String, String>> get _authHeaders async {
    final token = await _getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // ─── Auth ─────────────────────────────────────────────────────────
  Future<bool> login(String email, String password) async {
    if (!_backendReady) {
      await Future.delayed(const Duration(milliseconds: 500));
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('jwt_token', 'mock_token_12345');
      return true;
    }
    try {
      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}${AppConstants.authEndpoint}/login'),
        headers: _headers,
        body: jsonEncode({'email': email, 'password': password}),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('jwt_token', data['token']);
        return true;
      }
      return false;
    } catch (e) {
      _logger.e('Login failed: $e');
      return false;
    }
  }

  // ─── Scan history ─────────────────────────────────────────────────
  Future<void> saveScan(ScanResult scan) async {
    if (!_backendReady) {
      _logger.i('Mock save: ${scan.cropType}');
      return;
    }
    try {
      final headers = await _authHeaders;
      await http.post(
        Uri.parse('${AppConstants.baseUrl}${AppConstants.scanEndpoint}'),
        headers: headers,
        body: jsonEncode(scan.toJson()),
      );
    } catch (e) {
      _logger.e('Save scan failed: $e');
    }
  }

  Future<List<ScanResult>> getRecentScans() async {
    if (!_backendReady) return _getMockScans();
    try {
      final headers = await _authHeaders;
      final response = await http.get(
        Uri.parse('${AppConstants.baseUrl}${AppConstants.scanEndpoint}?limit=10'),
        headers: headers,
      );
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((e) => ScanResult.fromJson(e)).toList();
      }
      return _getMockScans();
    } catch (e) {
      _logger.e('Get scans failed: $e');
      return _getMockScans();
    }
  }

  // ─── AI Report Generation (Gemini API - Free) ─────────────────────
  Future<String> generateReport(List<ScanResult> scans) async {
    try {
      final scanSummary = scans.map((s) =>
      'Field at (${s.latitude.toStringAsFixed(4)}, ${s.longitude.toStringAsFixed(4)}): '
          '${s.cropType}, Health: ${(s.healthScore * 100).toInt()}%, Issue: ${s.issue}'
      ).join('\n');

      final prompt = '''
You are an agricultural field officer at RSAC UP (Remote Sensing Applications Centre, Uttar Pradesh).
Generate a formal government field survey report based on this crop scan data:

SCAN DATA:
$scanSummary

Include: 1) Executive Summary 2) Zone-wise Analysis 3) Issues 4) Interventions 5) Action Items
Formal tone, 400 words max.
''';

      final response = await http.post(
        Uri.parse('${AppConstants.geminiUrl}?key=${AppConstants.geminiUrl}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [{'parts': [{'text': prompt}]}],
          'generationConfig': {'maxOutputTokens': 600, 'temperature': 0.3},
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['candidates'][0]['content']['parts'][0]['text'];
      }
      return _getFallbackReport(scans);
    } catch (e) {
      _logger.e('Report generation failed: $e');
      return _getFallbackReport(scans);
    }
  }

  // ─── Weather (Open-Meteo - 100% Free) ─────────────────────────────
  Future<Map<String, dynamic>> getWeatherRisk(double lat, double lng) async {
    try {
      final url = Uri.parse(
        '${AppConstants.weatherUrl}?latitude=$lat&longitude=$lng'
            '&daily=precipitation_sum,temperature_2m_max'
            '&forecast_days=7&timezone=Asia%2FKolkata',
      );
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final precipitation = data['daily']['precipitation_sum'] as List;
        final totalRain = precipitation.fold(0.0, (sum, val) => sum + (val ?? 0));
        return {
          'droughtRisk': totalRain < 5.0,
          'totalRainfall': totalRain,
          'riskLevel': totalRain < 5.0 ? 'High' : totalRain < 15.0 ? 'Medium' : 'Low',
        };
      }
      return {'droughtRisk': false, 'riskLevel': 'Unknown'};
    } catch (e) {
      _logger.e('Weather fetch failed: $e');
      return {'droughtRisk': false, 'riskLevel': 'Unknown'};
    }
  }

  // ─── Mock data ────────────────────────────────────────────────────
  List<ScanResult> _getMockScans() => [
    ScanResult(
      id: '1', cropType: 'Wheat', health: CropHealth.healthy,
      healthScore: 0.87, ndviIndex: 0.72, issue: 'No issues detected',
      recommendation: 'Continue current schedule',
      latitude: 26.85, longitude: 80.95, imagePath: '',
      scannedAt: DateTime.now(),
    ),
    ScanResult(
      id: '2', cropType: 'Rice', health: CropHealth.drought,
      healthScore: 0.55, ndviIndex: 0.48, issue: 'Mild drought stress',
      recommendation: 'Irrigate within 48 hours',
      latitude: 26.84, longitude: 80.94, imagePath: '',
      scannedAt: DateTime.now(),
    ),
    ScanResult(
      id: '3', cropType: 'Maize', health: CropHealth.disease,
      healthScore: 0.35, ndviIndex: 0.30, issue: 'Possible fungal infection detected',
      recommendation: 'Apply fungicide spray immediately',
      latitude: 26.83, longitude: 80.93, imagePath: '',
      scannedAt: DateTime.now(),
    ),
  ];

  String _getFallbackReport(List<ScanResult> scans) {
    final healthy = scans.where((s) => s.health == CropHealth.healthy).length;
    final total = scans.length;
    return '''
FIELD SURVEY REPORT — RSAC UP
Date: ${DateTime.now().toString().split(' ')[0]}

EXECUTIVE SUMMARY:
$total field zones surveyed. $healthy zones (${total > 0 ? (healthy / total * 100).toInt() : 0}%) healthy.
Intervention needed for ${total - healthy} zones.

ACTIONS:
• Irrigate drought zones within 48 hours
• Deploy officers to disease zones
• Monitor healthy zones weekly

Generated by CropSense AI — RSAC UP
    ''';
  }
}
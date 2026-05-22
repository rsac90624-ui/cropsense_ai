class AppConstants {
  // API endpoints - replace with your Spring Boot URL
  static const String baseUrl = 'http://your-server.com/api/v1';
  static const String scanEndpoint = '/scans';
  static const String reportsEndpoint = '/reports';
  static const String authEndpoint = '/auth';

  // Gemini API (free alternative to Claude)
   String geminiApiKey = 'AIzaSyCUImg3Mw4phokFKTlkpAQ0DLPgEQdKjs4'; // Free at ai.google.dev
  static const String geminiUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent';

  // Weather API (Open-Meteo - completely free, no key needed)
  static const String weatherUrl = 'https://api.open-meteo.com/v1/forecast';

  // TFLite model asset path
  static const String cropModelPath = 'assets/models/crop_disease_model.tflite';
  static const String cropLabelsPath = 'assets/models/labels.txt';

  // Health score thresholds
  static const double healthyThreshold = 0.75;
  static const double droughtThreshold = 0.50;

  // Map defaults (Lucknow, UP)
  static const double defaultLat = 26.8467;
  static const double defaultLng = 80.9462;
  static const double defaultZoom = 12.0;
}

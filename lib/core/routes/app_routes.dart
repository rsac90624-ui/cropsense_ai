import 'package:flutter/material.dart';

import '../../features/scan/models/scan_result.dart';
import '../theme/home_screen.dart';
import '../theme/map_screen.dart';
import '../theme/report_bloc.dart';
import '../theme/result_screen.dart';
import '../theme/scan_screen.dart';

class AppRoutes {
  static const String home = '/';
  static const String scan = '/scan';
  static const String result = '/result';
  static const String map = '/map';
  static const String report = '/report';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case home:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      case scan:
        return MaterialPageRoute(builder: (_) => const ScanScreen());
      case result:
        final scanResult = settings.arguments as ScanResult;
        return MaterialPageRoute(builder: (_) => ResultScreen(result: scanResult));
      case map:
        return MaterialPageRoute(builder: (_) => const MapScreen());
      case report:
        return MaterialPageRoute(builder: (_) => const ReportScreen());
      default:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
    }
  }
}
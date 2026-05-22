import 'package:cropsense_ai/services/tflite_crop_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/theme/app_theme.dart';
import 'core/routes/app_routes.dart';
import 'core/theme/report_bloc.dart';
import 'features/scan/bloc/scan_bloc.dart';
import 'services/ml_service.dart';
import 'services/api_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize ML service in background — don't block app startup
  TFLiteCropService.instance.initialize(); // no await — runs in background
  runApp(const CropSenseApp());
}

class CropSenseApp extends StatelessWidget {
  const CropSenseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => ScanBloc(TFLiteCropService.instance, ApiService.instance),
        ),
        BlocProvider(
          create: (_) => ReportBloc(ApiService.instance),
        ),
      ],
      child: MaterialApp(
        title: 'CropSense AI',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        initialRoute: AppRoutes.home,
        onGenerateRoute: AppRoutes.generateRoute,
      ),
    );
  }
}
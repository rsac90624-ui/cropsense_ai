import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../services/tflite_crop_service.dart';
import 'scan_event_state.dart';
import '../../../services/ml_service.dart';
import '../../../services/api_service.dart';

class ScanBloc extends Bloc<ScanEvent, ScanState> {
  final TFLiteCropService _mlService;
  final ApiService _apiService;

  ScanBloc(this._mlService, this._apiService) : super(ScanInitial()) {
    on<ScanImageCaptured>(_onImageCaptured);
    on<ScanHistoryRequested>(_onHistoryRequested);
    on<ScanResultSaved>(_onResultSaved);
  }

  Future<void> _onImageCaptured(
      ScanImageCaptured event,
      Emitter<ScanState> emit,
      ) async {
    emit(const ScanLoading(message: 'Running AI analysis...'));
    try {
      final result = await _mlService.analyzeCropImage(
        event.imageFile,
        event.latitude,
        event.longitude,
      );
      emit(ScanSuccess(result));
      // Auto-save to backend
      await _apiService.saveScan(result);
    } catch (e) {
      emit(ScanError('Analysis failed: ${e.toString()}'));
    }
  }

  Future<void> _onHistoryRequested(
      ScanHistoryRequested event,
      Emitter<ScanState> emit,
      ) async {
    emit(const ScanLoading(message: 'Loading scan history...'));
    try {
      final scans = await _apiService.getRecentScans();
      emit(ScanHistoryLoaded(scans));
    } catch (e) {
      emit(ScanError('Failed to load history: ${e.toString()}'));
    }
  }

  Future<void> _onResultSaved(
      ScanResultSaved event,
      Emitter<ScanState> emit,
      ) async {
    await _apiService.saveScan(event.result);
  }
}
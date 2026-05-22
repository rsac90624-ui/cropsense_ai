import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../services/api_service.dart';
import '../../features/scan/bloc/scan_bloc.dart';
import '../../features/scan/bloc/scan_event_state.dart';
import '../../features/scan/models/scan_result.dart';
import 'app_theme.dart';

class ReportBloc extends Cubit<ReportState> {
  final ApiService _apiService;
  ReportBloc(this._apiService) : super(ReportInitial());

  Future<void> generateReport(List<ScanResult> scans) async {
    emit(ReportLoading());
    try {
      final report = await _apiService.generateReport(scans);
      emit(ReportGenerated(report));
    } catch (e) {
      emit(ReportError(e.toString()));
    }
  }
}

abstract class ReportState {}
class ReportInitial extends ReportState {}
class ReportLoading extends ReportState {}
class ReportGenerated extends ReportState {
  final String content;
  ReportGenerated(this.content);
}
class ReportError extends ReportState {
  final String message;
  ReportError(this.message);
}

class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Field Report'),
        actions: [
          IconButton(
            icon: const Icon(Icons.download_outlined, color: Colors.white),
            onPressed: () {}, // Add PDF export
            tooltip: 'Export PDF',
          ),
          IconButton(
            icon: const Icon(Icons.share_outlined, color: Colors.white),
            onPressed: () {}, // Add WhatsApp share
            tooltip: 'Share',
          ),
        ],
      ),
      body: BlocBuilder<ScanBloc, ScanState>(
        builder: (context, scanState) {
          final scans = scanState is ScanHistoryLoaded ? scanState.scans : <ScanResult>[];
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildSummaryCards(scans),
                const SizedBox(height: 16),
                BlocBuilder<ReportBloc, ReportState>(
                  builder: (context, reportState) {
                    if (reportState is ReportInitial) {
                      return _buildGenerateButton(context, scans);
                    }
                    if (reportState is ReportLoading) {
                      return Expanded(
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CircularProgressIndicator(color: AppTheme.primaryGreen),
                              const SizedBox(height: 16),
                              const Text('Generating AI report...'),
                            ],
                          ),
                        ),
                      );
                    }
                    if (reportState is ReportGenerated) {
                      return Expanded(child: _buildReportContent(reportState.content));
                    }
                    if (reportState is ReportError) {
                      return Column(
                        children: [
                          Text('Error: ${reportState.message}',
                              style: const TextStyle(color: Colors.red)),
                          _buildGenerateButton(context, scans),
                        ],
                      );
                    }
                    return const SizedBox();
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSummaryCards(List<ScanResult> scans) {
    final healthy = scans.where((s) => s.health == CropHealth.healthy).length;
    final drought = scans.where((s) => s.health == CropHealth.drought).length;
    final disease = scans.where((s) => s.health == CropHealth.disease).length;
    return Row(
      children: [
        _miniCard('Total', scans.length.toString(), Colors.blue),
        const SizedBox(width: 8),
        _miniCard('Healthy', healthy.toString(), Colors.green),
        const SizedBox(width: 8),
        _miniCard('Drought', drought.toString(), Colors.orange),
        const SizedBox(width: 8),
        _miniCard('Disease', disease.toString(), Colors.red),
      ],
    );
  }

  Widget _miniCard(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: color)),
            Text(label, style: TextStyle(fontSize: 11, color: color.withOpacity(0.8))),
          ],
        ),
      ),
    );
  }

  Widget _buildGenerateButton(BuildContext context, List<ScanResult> scans) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: scans.isEmpty
            ? null
            : () => context.read<ReportBloc>().generateReport(scans),
        icon: const Icon(Icons.auto_awesome),
        label: Text(scans.isEmpty ? 'No scans yet — go scan a crop!' : 'Generate AI Report'),
        style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
      ),
    );
  }

  Widget _buildReportContent(String content) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.auto_awesome, color: AppTheme.primaryGreen, size: 20),
                  const SizedBox(width: 8),
                  Text('AI Generated Report',
                      style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.primaryGreen)),
                ],
              ),
              const Divider(height: 20),
              Text(content, style: const TextStyle(fontSize: 14, height: 1.7)),
            ],
          ),
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/scan/bloc/scan_bloc.dart';
import '../../features/scan/bloc/scan_event_state.dart';
import '../../features/scan/models/scan_result.dart';
import '../../features/scan/widget/quick_action_button.dart';
import '../../features/scan/widget/scan_result_card.dart' hide QuickActionButton;
import '../routes/app_routes.dart';
import 'app_theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ScanBloc>().add(ScanHistoryRequested());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.eco, color: Colors.white),
            SizedBox(width: 8),
            Text('CropSense AI', style: TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined, color: Colors.white),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.person_outline, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          context.read<ScanBloc>().add(ScanHistoryRequested());
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWeatherBanner(),
              const SizedBox(height: 20),
              _buildQuickActions(),
              const SizedBox(height: 24),
              _buildStatsRow(),
              const SizedBox(height: 24),
              const Text(
                'Recent Scans',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              _buildScanHistory(),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.scan),
        backgroundColor: AppTheme.primaryGreen,
        icon: const Icon(Icons.camera_alt, color: Colors.white),
        label: const Text('Scan Crop', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _buildWeatherBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceGreen,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.lightGreen.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.wb_sunny_outlined, color: AppTheme.lightGreen, size: 32),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Lucknow, Uttar Pradesh',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                Text('34°C · Low rainfall expected — Drought risk: Medium',
                    style: TextStyle(fontSize: 12, color: Colors.black54)),
              ],
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pushNamed(context, AppRoutes.map),
            child: const Text('Map', style: TextStyle(color: AppTheme.primaryGreen)),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Row(
      children: [
        Expanded(
          child: QuickActionButton(
            icon: Icons.camera_alt_outlined,
            label: 'Scan Crop',
            color: AppTheme.primaryGreen,
            onTap: () => Navigator.pushNamed(context, AppRoutes.scan),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: QuickActionButton(
            icon: Icons.map_outlined,
            label: 'Field Map',
            color: const Color(0xFF1D9E75),
            onTap: () => Navigator.pushNamed(context, AppRoutes.map),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: QuickActionButton(
            icon: Icons.description_outlined,
            label: 'AI Report',
            color: const Color(0xFF185FA5),
            onTap: () => Navigator.pushNamed(context, AppRoutes.report),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow() {
    return BlocBuilder<ScanBloc, ScanState>(
      builder: (context, state) {
        int healthy = 0, drought = 0, disease = 0;
        if (state is ScanHistoryLoaded) {
          healthy = state.scans.where((s) => s.health == CropHealth.healthy).length;
          drought = state.scans.where((s) => s.health == CropHealth.drought).length;
          disease = state.scans.where((s) => s.health == CropHealth.disease).length;
        }
        return Row(
          children: [
            _statCard('Healthy', healthy.toString(), Colors.green),
            const SizedBox(width: 8),
            _statCard('Drought', drought.toString(), Colors.orange),
            const SizedBox(width: 8),
            _statCard('Disease', disease.toString(), Colors.red),
          ],
        );
      },
    );
  }

  Widget _statCard(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(value,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: color)),
            Text(label, style: TextStyle(fontSize: 12, color: color.withOpacity(0.8))),
          ],
        ),
      ),
    );
  }

  Widget _buildScanHistory() {
    return BlocBuilder<ScanBloc, ScanState>(
      builder: (context, state) {
        if (state is ScanLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is ScanHistoryLoaded) {
          if (state.scans.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Column(
                  children: [
                    Icon(Icons.eco_outlined, size: 48, color: Colors.grey),
                    SizedBox(height: 8),
                    Text('No scans yet. Tap the button to scan your first crop!',
                        textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
            );
          }
          return ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: state.scans.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) => ScanResultCard(result: state.scans[i]),
          );
        }
        return const SizedBox();
      },
    );
  }
}
import 'dart:io';
import 'package:flutter/material.dart';

import '../../features/scan/models/scan_result.dart';
import '../routes/app_routes.dart';
import 'app_theme.dart';


class ResultScreen extends StatelessWidget {
  final ScanResult result;
  const ResultScreen({super.key, required this.result});

  Color get _healthColor {
    switch (result.health) {
      case CropHealth.healthy: return Colors.green;
      case CropHealth.drought: return Colors.orange;
      case CropHealth.disease: return Colors.red;
      case CropHealth.unknown: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analysis Result'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined, color: Colors.white),
            onPressed: () {}, // Add share functionality
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildImageCard(),
            const SizedBox(height: 16),
            _buildHealthScore(),
            const SizedBox(height: 16),
            _buildDetailsCard(),
            const SizedBox(height: 16),
            _buildRecommendationCard(),
            const SizedBox(height: 16),
            _buildLocationCard(),
            const SizedBox(height: 24),
            _buildActionButtons(context),
          ],
        ),
      ),
    );
  }

  Widget _buildImageCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: result.imagePath.isNotEmpty
          ? Image.file(File(result.imagePath),
          width: double.infinity, height: 200, fit: BoxFit.cover)
          : Container(
        height: 200,
        color: AppTheme.surfaceGreen,
        child: const Icon(Icons.eco, size: 60, color: AppTheme.primaryGreen),
      ),
    );
  }

  Widget _buildHealthScore() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            SizedBox(
              width: 72,
              height: 72,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: result.healthScore,
                    strokeWidth: 6,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: AlwaysStoppedAnimation(_healthColor),
                  ),
                  Center(
                    child: Text(
                      '${(result.healthScore * 100).toInt()}%',
                      style: TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 16, color: _healthColor),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(result.healthLabel,
                      style: TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w700, color: _healthColor)),
                  Text(result.cropType,
                      style: const TextStyle(fontSize: 15, color: Colors.black54)),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: _healthColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text('NDVI: ${result.ndviIndex.toStringAsFixed(2)}',
                        style: TextStyle(fontSize: 12, color: _healthColor)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Issue Detected', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _healthColor.withOpacity(0.05),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _healthColor.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: _healthColor, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(result.issue, style: const TextStyle(fontSize: 14)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendationCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.tips_and_updates_outlined, color: AppTheme.primaryGreen),
                SizedBox(width: 8),
                Text('AI Recommendation', style: TextStyle(fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 10),
            Text(result.recommendation,
                style: const TextStyle(fontSize: 14, height: 1.5)),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            const Icon(Icons.location_on_outlined, color: AppTheme.primaryGreen),
            const SizedBox(width: 8),
            Text(
              'Lat: ${result.latitude.toStringAsFixed(4)}, '
                  'Lng: ${result.longitude.toStringAsFixed(4)}',
              style: const TextStyle(fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => Navigator.pushNamed(context, AppRoutes.report),
            icon: const Icon(Icons.description_outlined),
            label: const Text('Generate AI Report'),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => Navigator.pushNamed(context, AppRoutes.map),
            icon: const Icon(Icons.map_outlined),
            label: const Text('View on Map'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.primaryGreen,
              side: const BorderSide(color: AppTheme.primaryGreen),
            ),
          ),
        ),
      ],
    );
  }
}
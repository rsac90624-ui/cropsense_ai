import 'package:flutter/material.dart';
import '../models/scan_result.dart';

class ScanResultCard extends StatelessWidget {
  final ScanResult result;
  const ScanResultCard({super.key, required this.result});

  Color get _color {
    switch (result.health) {
      case CropHealth.healthy: return Colors.green;
      case CropHealth.drought: return Colors.orange;
      case CropHealth.disease: return Colors.red;
      case CropHealth.unknown: return Colors.grey;
    }
  }

  IconData get _icon {
    switch (result.health) {
      case CropHealth.healthy: return Icons.check_circle_outline;
      case CropHealth.drought: return Icons.water_drop_outlined;
      case CropHealth.disease: return Icons.warning_amber_outlined;
      case CropHealth.unknown: return Icons.help_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                color: _color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(_icon, color: _color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(result.cropType,
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  Text(result.issue,
                      style: const TextStyle(fontSize: 12, color: Colors.black54),
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: _color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(result.healthLabel,
                      style: TextStyle(fontSize: 11, color: _color, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(height: 4),
                Text('${(result.healthScore * 100).toInt()}%',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: _color)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
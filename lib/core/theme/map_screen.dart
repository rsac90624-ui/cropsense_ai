import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../core/constants/app_constants.dart';
import '../../features/scan/bloc/scan_bloc.dart';
import '../../features/scan/bloc/scan_event_state.dart';
import '../../features/scan/models/scan_result.dart';


class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  GoogleMapController? _mapController;
  Set<Marker> _markers = {};
  Set<Circle> _circles = {};

  static const LatLng _lucknow = LatLng(
    AppConstants.defaultLat,
    AppConstants.defaultLng,
  );

  @override
  void initState() {
    super.initState();
    context.read<ScanBloc>().add(ScanHistoryRequested());
  }

  void _buildMarkersFromScans(List<ScanResult> scans) {
    final markers = <Marker>{};
    final circles = <Circle>{};

    for (final scan in scans) {
      final position = LatLng(scan.latitude, scan.longitude);
      final color = _markerColor(scan.health);

      markers.add(Marker(
        markerId: MarkerId(scan.id),
        position: position,
        infoWindow: InfoWindow(
          title: '${scan.cropType} — ${scan.healthLabel}',
          snippet: 'Health: ${(scan.healthScore * 100).toInt()}% | NDVI: ${scan.ndviIndex.toStringAsFixed(2)}',
        ),
        icon: BitmapDescriptor.defaultMarkerWithHue(
          scan.health == CropHealth.healthy
              ? BitmapDescriptor.hueGreen
              : scan.health == CropHealth.drought
              ? BitmapDescriptor.hueOrange
              : BitmapDescriptor.hueRed,
        ),
      ));

      circles.add(Circle(
        circleId: CircleId('zone_${scan.id}'),
        center: position,
        radius: 500,
        fillColor: color.withOpacity(0.15),
        strokeColor: color.withOpacity(0.5),
        strokeWidth: 1,
      ));
    }

    setState(() {
      _markers = markers;
      _circles = circles;
    });
  }

  Color _markerColor(CropHealth health) {
    switch (health) {
      case CropHealth.healthy: return Colors.green;
      case CropHealth.drought: return Colors.orange;
      case CropHealth.disease: return Colors.red;
      case CropHealth.unknown: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ScanBloc, ScanState>(
      listener: (context, state) {
        if (state is ScanHistoryLoaded) _buildMarkersFromScans(state.scans);
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Field Map')),
        body: Stack(
          children: [
            GoogleMap(
              initialCameraPosition: CameraPosition(
                target: _lucknow,
                zoom: AppConstants.defaultZoom,
              ),
              onMapCreated: (controller) => _mapController = controller,
              markers: _markers,
              circles: _circles,
              mapType: MapType.hybrid, // Satellite view — perfect for crop monitoring
              myLocationEnabled: true,
              myLocationButtonEnabled: true,
            ),
            Positioned(
              bottom: 16,
              left: 16,
              child: _buildLegend(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegend() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8)],
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Zone Legend', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          SizedBox(height: 8),
          _LegendItem(color: Colors.green, label: 'Healthy'),
          SizedBox(height: 4),
          _LegendItem(color: Colors.orange, label: 'Drought Risk'),
          SizedBox(height: 4),
          _LegendItem(color: Colors.red, label: 'Disease Alert'),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
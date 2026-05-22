import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';

import '../../features/scan/bloc/scan_bloc.dart';
import '../../features/scan/bloc/scan_event_state.dart';
import '../routes/app_routes.dart';
import 'app_theme.dart';


class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  File? _selectedImage;
  final _picker = ImagePicker();
  Position? _currentPosition;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        await Geolocator.requestPermission();
      }
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      setState(() => _currentPosition = pos);
    } catch (e) {
      // Use default Lucknow coords if GPS fails
      _currentPosition = null;
    }
  }

  Future<void> _captureImage(ImageSource source) async {
    final XFile? pickedFile = await _picker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 1024,
    );
    if (pickedFile != null) {
      setState(() => _selectedImage = File(pickedFile.path));
    }
  }

  void _analyzeImage() {
    if (_selectedImage == null) return;
    final lat = _currentPosition?.latitude ?? 26.8467;
    final lng = _currentPosition?.longitude ?? 80.9462;
    context.read<ScanBloc>().add(
      ScanImageCaptured(_selectedImage!, lat, lng),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ScanBloc, ScanState>(
      listener: (context, state) {
        if (state is ScanSuccess) {
          Navigator.pushNamed(context, AppRoutes.result, arguments: state.result);
        }
        if (state is ScanError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Scan Crop')),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildImageArea(),
              const SizedBox(height: 20),
              _buildLocationInfo(),
              const SizedBox(height: 20),
              _buildSourceButtons(),
              const Spacer(),
              _buildAnalyzeButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageArea() {
    return GestureDetector(
      onTap: () => _captureImage(ImageSource.camera),
      child: Container(
        height: 260,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppTheme.surfaceGreen,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.primaryGreen.withOpacity(0.3), width: 1.5),
        ),
        child: _selectedImage != null
            ? ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.file(_selectedImage!, fit: BoxFit.cover),
        )
            : Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.camera_alt_outlined,
                size: 56, color: AppTheme.primaryGreen.withOpacity(0.7)),
            const SizedBox(height: 12),
            Text('Tap to capture crop image',
                style: TextStyle(
                    color: AppTheme.primaryGreen.withOpacity(0.8), fontSize: 16)),
            const SizedBox(height: 4),
            Text('or select from gallery below',
                style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationInfo() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.location_on_outlined,
              size: 18, color: _currentPosition != null ? AppTheme.primaryGreen : Colors.orange),
          const SizedBox(width: 8),
          Text(
            _currentPosition != null
                ? 'GPS: ${_currentPosition!.latitude.toStringAsFixed(4)}, '
                '${_currentPosition!.longitude.toStringAsFixed(4)}'
                : 'Getting GPS location...',
            style: const TextStyle(fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildSourceButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _captureImage(ImageSource.camera),
            icon: const Icon(Icons.camera_alt_outlined),
            label: const Text('Camera'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.primaryGreen,
              side: const BorderSide(color: AppTheme.primaryGreen),
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _captureImage(ImageSource.gallery),
            icon: const Icon(Icons.photo_library_outlined),
            label: const Text('Gallery'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.primaryGreen,
              side: const BorderSide(color: AppTheme.primaryGreen),
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAnalyzeButton() {
    return BlocBuilder<ScanBloc, ScanState>(
      builder: (context, state) {
        final isLoading = state is ScanLoading;
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: (_selectedImage != null && !isLoading) ? _analyzeImage : null,
            icon: isLoading
                ? const SizedBox(
                width: 18, height: 18,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Icon(Icons.analytics_outlined),
            label: Text(isLoading
                ? (state as ScanLoading).message
                : 'Analyze with AI'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              textStyle: const TextStyle(fontSize: 16),
            ),
          ),
        );
      },
    );
  }
}
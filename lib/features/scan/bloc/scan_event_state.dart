import 'package:equatable/equatable.dart';
import 'dart:io';

import '../models/scan_result.dart';

// ─── Events ──────────────────────────────────────────────────────────────────
abstract class ScanEvent extends Equatable {
  const ScanEvent();
  @override
  List<Object?> get props => [];
}

class ScanImageCaptured extends ScanEvent {
  final File imageFile;
  final double latitude;
  final double longitude;
  const ScanImageCaptured(this.imageFile, this.latitude, this.longitude);
  @override
  List<Object?> get props => [imageFile.path, latitude, longitude];
}

class ScanHistoryRequested extends ScanEvent {}

class ScanResultSaved extends ScanEvent {
  final ScanResult result;
  const ScanResultSaved(this.result);
  @override
  List<Object?> get props => [result];
}

// ─── States ──────────────────────────────────────────────────────────────────
abstract class ScanState extends Equatable {
  const ScanState();
  @override
  List<Object?> get props => [];
}

class ScanInitial extends ScanState {}

class ScanLoading extends ScanState {
  final String message;
  const ScanLoading({this.message = 'Analyzing crop...'});
  @override
  List<Object?> get props => [message];
}

class ScanSuccess extends ScanState {
  final ScanResult result;
  const ScanSuccess(this.result);
  @override
  List<Object?> get props => [result];
}

class ScanHistoryLoaded extends ScanState {
  final List<ScanResult> scans;
  const ScanHistoryLoaded(this.scans);
  @override
  List<Object?> get props => [scans];
}

class ScanError extends ScanState {
  final String message;
  const ScanError(this.message);
  @override
  List<Object?> get props => [message];
}
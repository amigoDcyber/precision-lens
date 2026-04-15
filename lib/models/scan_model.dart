import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../utils/scan_type_detector.dart';

class ScanModel {
  final int? id;
  final String content;
  final String type;
  final String scanType;
  final String timestamp;
  final String? notes;
  final int isFavorite;

  ScanModel({
    this.id,
    required this.content,
    required this.type,
    required this.scanType,
    required this.timestamp,
    this.notes,
    this.isFavorite = 0,
  });

  String get formattedDate {
    final DateTime date = DateTime.parse(timestamp);
    return DateFormat('MMM d, HH:mm').format(date);
  }

  String get subtitle {
    return '$scanTypeLabel • $formattedDate';
  }

  String get scanTypeLabel {
    return ScanTypeDetector.contentTypeLabel(
      ScanContentType.values.firstWhere(
        (e) => e.name == scanType,
        orElse: () => ScanContentType.text,
      ),
    );
  }

  IconData get icon {
    return ScanTypeDetector.getIconForType(
      ScanContentType.values.firstWhere(
        (e) => e.name == scanType,
        orElse: () => ScanContentType.text,
      ),
    );
  }

  String get primaryActionLabel {
    return ScanTypeDetector.getPrimaryActionLabel(
      ScanContentType.values.firstWhere(
        (e) => e.name == scanType,
        orElse: () => ScanContentType.text,
      ),
    );
  }

  ScanContentType get contentType {
    return ScanContentType.values.firstWhere(
      (e) => e.name == scanType,
      orElse: () => ScanContentType.text,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'content': content,
      'type': type,
      'scan_type': scanType,
      'timestamp': timestamp,
      'notes': notes,
      'is_favorite': isFavorite,
    };
  }

  factory ScanModel.fromMap(Map<String, dynamic> map) {
    return ScanModel(
      id: map['id'] as int?,
      content: map['content'] as String,
      type: map['type'] as String,
      scanType: map['scan_type'] as String,
      timestamp: map['timestamp'] as String,
      notes: map['notes'] as String?,
      isFavorite: map['is_favorite'] as int? ?? 0,
    );
  }

  ScanModel copyWith({
    int? id,
    String? content,
    String? type,
    String? scanType,
    String? timestamp,
    String? notes,
    int? isFavorite,
  }) {
    return ScanModel(
      id: id ?? this.id,
      content: content ?? this.content,
      type: type ?? this.type,
      scanType: scanType ?? this.scanType,
      timestamp: timestamp ?? this.timestamp,
      notes: notes ?? this.notes,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  @override
  String toString() {
    return 'ScanModel(id: $id, content: $content, type: $type, scanType: $scanType, timestamp: $timestamp)';
  }
}

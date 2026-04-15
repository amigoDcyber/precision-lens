import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

enum ScanContentType {
  url,
  wifi,
  email,
  phone,
  event,
  product,
  text,
}

class ScanTypeDetector {
  static ScanContentType detect(String content) {
    if (content.startsWith('http://') || content.startsWith('https://')) {
      return ScanContentType.url;
    }
    if (content.startsWith('WIFI:') || content.startsWith('wifi:')) {
      return ScanContentType.wifi;
    }
    if (content.startsWith('mailto:')) {
      return ScanContentType.email;
    }
    if (content.startsWith('tel:')) {
      return ScanContentType.phone;
    }
    if (content.startsWith('BEGIN:VEVENT')) {
      return ScanContentType.event;
    }
    // Check for email pattern
    if (RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(content)) {
      return ScanContentType.email;
    }
    // Check for phone number pattern
    if (RegExp(r'^[\+]?[\d\s\-\(\)]{7,}$').hasMatch(content)) {
      return ScanContentType.phone;
    }
    // Check for product barcode (numeric, 8-14 digits)
    if (RegExp(r'^\d{8,14}$').hasMatch(content)) {
      return ScanContentType.product;
    }
    return ScanContentType.text;
  }

  static String formatName(BarcodeFormat format) {
    switch (format) {
      case BarcodeFormat.qrCode:
        return 'QR Code';
      case BarcodeFormat.ean13:
        return 'EAN-13';
      case BarcodeFormat.ean8:
        return 'EAN-8';
      case BarcodeFormat.code128:
        return 'Code 128';
      case BarcodeFormat.upcA:
        return 'UPC-A';
      case BarcodeFormat.upcE:
        return 'UPC-E';
      case BarcodeFormat.code39:
        return 'Code 39';
      case BarcodeFormat.code93:
        return 'Code 93';
      case BarcodeFormat.codabar:
        return 'Codabar';
      case BarcodeFormat.dataMatrix:
        return 'Data Matrix';
      case BarcodeFormat.aztec:
        return 'Aztec';
      case BarcodeFormat.pdf417:
        return 'PDF417';
      default:
        return 'Barcode';
    }
  }

  static String contentTypeLabel(ScanContentType type) {
    switch (type) {
      case ScanContentType.url:
        return 'URL';
      case ScanContentType.wifi:
        return 'WiFi';
      case ScanContentType.email:
        return 'Email';
      case ScanContentType.phone:
        return 'Phone';
      case ScanContentType.event:
        return 'Event';
      case ScanContentType.product:
        return 'Product';
      case ScanContentType.text:
        return 'Text';
    }
  }

  static IconData getIconForType(ScanContentType type) {
    switch (type) {
      case ScanContentType.url:
        return Icons.qr_code_2;
      case ScanContentType.wifi:
        return Icons.wifi;
      case ScanContentType.email:
        return Icons.email;
      case ScanContentType.phone:
        return Icons.phone;
      case ScanContentType.event:
        return Icons.calendar_today;
      case ScanContentType.product:
        return Icons.qr_code_scanner;
      case ScanContentType.text:
        return Icons.text_fields;
    }
  }

  static String getPrimaryActionLabel(ScanContentType type) {
    switch (type) {
      case ScanContentType.url:
        return 'Open Destination';
      case ScanContentType.phone:
        return 'Dial Number';
      case ScanContentType.email:
        return 'Compose Email';
      case ScanContentType.wifi:
        return 'Copy Password';
      case ScanContentType.product:
        return 'Search Product';
      case ScanContentType.event:
        return 'Add to Calendar';
      case ScanContentType.text:
        return 'Copy Content';
    }
  }
}

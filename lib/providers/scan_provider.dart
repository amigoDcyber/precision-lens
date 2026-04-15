import 'package:flutter/material.dart';
import '../models/scan_model.dart';
import '../database/db_helper.dart';

class ScanProvider extends ChangeNotifier {
  final DBHelper _dbHelper = DBHelper();
  List<ScanModel> _allScans = [];
  String _searchQuery = '';
  bool _isLoading = false;

  List<ScanModel> get scans => _searchQuery.isEmpty
      ? _allScans
      : _allScans.where((s) {
          final query = _searchQuery.toLowerCase();
          return s.content.toLowerCase().contains(query) ||
              s.scanType.toLowerCase().contains(query);
        }).toList();

  List<ScanModel> get allScans => _allScans;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  int get count => _allScans.length;

  Future<void> loadScans() async {
    _isLoading = true;
    notifyListeners();

    try {
      _allScans = await _dbHelper.getAllScans();
    } catch (e) {
      debugPrint('Error loading scans: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addScan(ScanModel scan) async {
    try {
      final int id = await _dbHelper.insertScan(scan);
      final newScan = scan.copyWith(id: id);
      _allScans.insert(0, newScan);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding scan: $e');
      rethrow;
    }
  }

  Future<void> deleteScan(int id) async {
    try {
      await _dbHelper.deleteScan(id);
      _allScans.removeWhere((s) => s.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting scan: $e');
      rethrow;
    }
  }

  Future<void> clearAll() async {
    try {
      await _dbHelper.clearAll();
      _allScans.clear();
      notifyListeners();
    } catch (e) {
      debugPrint('Error clearing scans: $e');
      rethrow;
    }
  }

  Future<bool> isDuplicate(String content) async {
    try {
      final existing = await _dbHelper.getScanByContent(
        content,
        within: const Duration(minutes: 5),
      );
      return existing != null;
    } catch (e) {
      debugPrint('Error checking duplicate: $e');
      return false;
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void clearSearch() {
    _searchQuery = '';
    notifyListeners();
  }
}

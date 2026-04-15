import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/scan_model.dart';
import '../providers/scan_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/scan_tile.dart';
import 'detail_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Load scans when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ScanProvider>().loadScans();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? AppTheme.background : AppTheme.backgroundLight,
      appBar: AppBar(
        backgroundColor:
            isDark ? AppTheme.background : AppTheme.backgroundLight,
        elevation: 0,
        iconTheme: IconThemeData(
          color: isDark ? AppTheme.onSurface : AppTheme.onSurfaceLight,
        ),
        title: Text(
          'History',
          style: AppTheme.manropeBold(
            18,
            color: isDark ? AppTheme.onSurface : AppTheme.onSurfaceLight,
          ),
        ),
      ),
      body: Column(
        children: [
          // Editorial header
          _buildEditorialHeader(isDark),
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: TextField(
              controller: _searchController,
              onChanged: (value) =>
                  context.read<ScanProvider>().setSearchQuery(value),
              decoration: InputDecoration(
                filled: true,
                fillColor: isDark ? AppTheme.surface : AppTheme.surfaceLight,
                hintText: 'Search saved scans...',
                hintStyle: AppTheme.interRegular(14, color: AppTheme.slate500),
                prefixIcon: const Icon(Icons.search, color: AppTheme.slate500),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: AppTheme.primary.withAlpha(102),
                    width: 2,
                  ),
                ),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: AppTheme.slate500),
                        onPressed: () {
                          _searchController.clear();
                          context.read<ScanProvider>().clearSearch();
                        },
                      )
                    : null,
              ),
            ),
          ),
          // Scan list
          Expanded(
            child: Consumer<ScanProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (provider.scans.isEmpty) {
                  return _buildEmptyState(isDark);
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: provider.scans.length,
                  itemBuilder: (context, index) {
                    final scan = provider.scans[index];
                    return ScanTile(
                      scan: scan,
                      index: index,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DetailScreen(scan: scan),
                        ),
                      ),
                      onDelete: () async {
                        await provider.deleteScan(scan.id!);
                        _showSuccess('Deleted');
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditorialHeader(bool isDark) {
    final provider = context.watch<ScanProvider>();
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ARCHIVE',
                style: AppTheme.interMedium(11, color: AppTheme.onSurfaceMuted)
                    .copyWith(letterSpacing: 2),
              ),
              const SizedBox(height: 4),
              Text(
                'History',
                style: AppTheme.manropeExtraBold(
                  32,
                  color: isDark ? AppTheme.onSurface : AppTheme.onSurfaceLight,
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppTheme.accent.withAlpha(26),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.accent.withAlpha(51)),
            ),
            child: Text(
              '${provider.count} ${provider.count == 1 ? 'ITEM' : 'ITEMS'}',
              style: AppTheme.interBold(11, color: AppTheme.accent),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.qr_code_scanner,
            size: 64,
            color: AppTheme.onSurfaceMuted.withAlpha(77),
          ),
          const SizedBox(height: 16),
          Text(
            'No scans yet',
            style: AppTheme.manropeBold(20, color: AppTheme.onSurfaceMuted),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap Scan to get started',
            style: AppTheme.interRegular(
              14,
              color: AppTheme.onSurfaceMuted.withAlpha(153),
            ),
          ),
        ],
      ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.accent,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

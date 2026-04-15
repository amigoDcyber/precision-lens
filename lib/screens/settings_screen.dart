import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/scan_provider.dart';
import '../providers/settings_provider.dart';
import '../theme/app_theme.dart';
import '../utils/export_helper.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      backgroundColor: isDark ? AppTheme.background : AppTheme.backgroundLight,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSettingsHeader(isDark),
              const SizedBox(height: 32),
              _buildSection(
                context: context,
                title: 'INTERFACE',
                children: [
                  _buildSettingItem(
                    context: context,
                    icon: Icons.dark_mode,
                    title: 'Dark Mode',
                    subtitle: 'Use dark theme throughout the app',
                    trailing: Switch(
                      value: settings.isDarkMode,
                      onChanged: (value) => settings.setDarkMode(value),
                      activeColor: AppTheme.accent,
                      activeTrackColor: AppTheme.accent.withAlpha(77),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildSection(
                context: context,
                title: 'SCAN FEEDBACK',
                children: [
                  _buildSettingItem(
                    context: context,
                    icon: Icons.vibration,
                    title: 'Vibrate on Scan',
                    subtitle: 'Haptic feedback when scanning',
                    trailing: Switch(
                      value: settings.vibrateOnScan,
                      onChanged: (value) => settings.setVibrateOnScan(value),
                      activeColor: AppTheme.accent,
                      activeTrackColor: AppTheme.accent.withAlpha(77),
                    ),
                  ),
                  Divider(
                    height: 1,
                    color: isDark
                        ? Colors.white.withAlpha(13)
                        : Colors.black.withAlpha(13),
                  ),
                  _buildSettingItem(
                    context: context,
                    icon: Icons.volume_up,
                    title: 'Sound on Scan',
                    subtitle: 'Play sound when scanning',
                    trailing: Switch(
                      value: settings.soundOnScan,
                      onChanged: (value) => settings.setSoundOnScan(value),
                      activeColor: AppTheme.accent,
                      activeTrackColor: AppTheme.accent.withAlpha(77),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildSection(
                context: context,
                title: 'DATA MANAGEMENT',
                children: [
                  _buildSettingItem(
                    context: context,
                    icon: Icons.file_download,
                    title: 'Export Data',
                    subtitle: 'Export scan history as CSV',
                    trailing: Icon(Icons.chevron_right,
                        color: isDark
                            ? AppTheme.onSurfaceMuted
                            : AppTheme.onSurfaceMutedLight),
                    onTap: () => _exportData(context),
                  ),
                  Divider(
                    height: 1,
                    color: isDark
                        ? Colors.white.withAlpha(13)
                        : Colors.black.withAlpha(13),
                  ),
                  _buildSettingItem(
                    context: context,
                    icon: Icons.delete_forever,
                    title: 'Clear History',
                    subtitle: 'Delete all saved scans',
                    trailing: const Icon(Icons.chevron_right,
                        color: AppTheme.errorRed),
                    onTap: () => _showClearHistoryDialog(context),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildSection(
                context: context,
                title: 'SUPPORT & INFO',
                children: [
                  _buildSettingItem(
                    context: context,
                    icon: Icons.help_outline,
                    title: 'Help & Support',
                    trailing: Icon(Icons.open_in_new,
                        color: isDark
                            ? AppTheme.onSurfaceMuted
                            : AppTheme.onSurfaceMutedLight,
                        size: 20),
                    onTap: () async {
                      final url = Uri.parse(
                          'https://github.com/amigoDcyber/precision-lens');
                      if (await canLaunchUrl(url)) {
                        await launchUrl(url,
                            mode: LaunchMode.externalApplication);
                      }
                    },
                  ),
                  Divider(
                    height: 1,
                    color: isDark
                        ? Colors.white.withAlpha(13)
                        : Colors.black.withAlpha(13),
                  ),
                  _buildSettingItem(
                    context: context,
                    icon: Icons.info_outline,
                    title: 'About',
                    trailing: Icon(Icons.chevron_right,
                        color: isDark
                            ? AppTheme.onSurfaceMuted
                            : AppTheme.onSurfaceMutedLight),
                    onTap: () => _showAboutDialog(context),
                  ),
                  Divider(
                    height: 1,
                    color: isDark
                        ? Colors.white.withAlpha(13)
                        : Colors.black.withAlpha(13),
                  ),
                  _buildSettingItem(
                    context: context,
                    icon: Icons.link,
                    title: 'Developer Linktree',
                    subtitle: 'Find me and contact',
                    trailing: Icon(Icons.open_in_new,
                        color: isDark
                            ? AppTheme.onSurfaceMuted
                            : AppTheme.onSurfaceMutedLight,
                        size: 20),
                    onTap: () async {
                      final url = Uri.parse('https://linktr.ee/Amigo.D.Cyber');
                      if (await canLaunchUrl(url)) {
                        await launchUrl(url, mode: LaunchMode.externalApplication);
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 40),
              _buildFooterBadge(isDark),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsHeader(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Settings',
          style: AppTheme.manropeExtraBold(
            36,
            color: isDark ? AppTheme.onSurface : AppTheme.onSurfaceLight,
          ),
        ),
        const SizedBox(height: 8),
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: 'Precision Lens ',
                style: AppTheme.interRegular(14,
                    color: isDark
                        ? AppTheme.onSurfaceMuted
                        : AppTheme.onSurfaceMutedLight),
              ),
              TextSpan(
                text: 'made by D.cyber',
                style: AppTheme.cookieRegular(14, color: AppTheme.indigo400),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSection({
    required BuildContext context,
    required String title,
    required List<Widget> children,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 12),
          child: Text(
            title,
            style: AppTheme.interBold(11, color: AppTheme.indigo400)
                .copyWith(letterSpacing: 1),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: isDark ? AppTheme.surface : AppTheme.surfaceLight,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isDark
                  ? Colors.white.withAlpha(13)
                  : Colors.black.withAlpha(13),
            ),
          ),
          child: Column(
            children: children,
          ),
        ),
      ],
    );
  }

  Widget _buildSettingItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppTheme.indigo400.withAlpha(26),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                icon,
                color: AppTheme.indigo400,
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTheme.manropeBold(
                      15,
                      color: isDark
                          ? AppTheme.onSurface
                          : AppTheme.onSurfaceLight,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppTheme.interRegular(12,
                          color: isDark
                              ? AppTheme.onSurfaceMuted
                              : AppTheme.onSurfaceMutedLight),
                    ),
                  ],
                ],
              ),
            ),
            trailing ??
                Icon(Icons.chevron_right,
                    color: isDark
                        ? AppTheme.onSurfaceMuted
                        : AppTheme.onSurfaceMutedLight),
          ],
        ),
      ),
    );
  }

  Widget _buildFooterBadge(bool isDark) {
    return Center(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  isDark ? AppTheme.surface : AppTheme.surfaceLight,
                  isDark ? const Color(0xFF111827) : const Color(0xFFF1F5F9),
                ],
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isDark
                    ? Colors.white.withAlpha(13)
                    : Colors.black.withAlpha(13),
              ),
            ),
            child: Column(
              children: [
                Text(
                  'D.cyber',
                  style: AppTheme.manropeBold(
                    14,
                    color: isDark
                        ? Colors.white.withAlpha(204)
                        : AppTheme.onSurfaceLight.withAlpha(204),
                  ),
                ),
                Container(
                  height: 4,
                  width: 32,
                  margin: const EdgeInsets.only(top: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.primary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'CURATING DATA WITH PRECISION',
            style: AppTheme.interRegular(10,
                    color: isDark
                        ? AppTheme.slate500
                        : AppTheme.onSurfaceMutedLight)
                .copyWith(letterSpacing: 3),
          ),
        ],
      ),
    );
  }

  Future<void> _exportData(BuildContext context) async {
    final provider = context.read<ScanProvider>();
    if (provider.allScans.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('No scans to export'),
          backgroundColor: Theme.of(context).brightness == Brightness.dark
              ? AppTheme.onSurfaceMuted
              : AppTheme.onSurfaceMutedLight,
        ),
      );
      return;
    }
    await ExportHelper.exportAsCSV(provider.allScans);
  }

  void _showClearHistoryDialog(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: isDark ? AppTheme.surface : AppTheme.surfaceLight,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          'Clear History',
          style: AppTheme.manropeBold(20,
              color: isDark ? AppTheme.onSurface : AppTheme.onSurfaceLight),
        ),
        content: Text(
          'Are you sure you want to delete all scan history? This action cannot be undone.',
          style: AppTheme.interRegular(14,
              color: isDark
                  ? AppTheme.onSurfaceMuted
                  : AppTheme.onSurfaceMutedLight),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              'Cancel',
              style: AppTheme.interMedium(14,
                  color:
                      isDark ? AppTheme.onSurface : AppTheme.onSurfaceLight),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              await context.read<ScanProvider>().clearAll();
              if (!dialogContext.mounted) return;
              Navigator.pop(dialogContext);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('History cleared'),
                  backgroundColor: AppTheme.accent,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorRed,
            ),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: isDark ? AppTheme.surface : AppTheme.surfaceLight,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          'About',
          style: AppTheme.manropeBold(20,
              color: isDark ? AppTheme.onSurface : AppTheme.onSurfaceLight),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Precision Lens',
              style: AppTheme.manropeBold(18, color: AppTheme.accent),
            ),
            const SizedBox(height: 8),
            Text(
              'Version 2.4.0 (Build 92)',
              style: AppTheme.interRegular(14,
                  color: isDark
                      ? AppTheme.onSurfaceMuted
                      : AppTheme.onSurfaceMutedLight),
            ),
            const SizedBox(height: 16),
            Text(
              'A modern QR & Barcode scanner app built with Flutter.',
              style: AppTheme.interRegular(14,
                  color:
                      isDark ? AppTheme.onSurface : AppTheme.onSurfaceLight),
            ),
            const SizedBox(height: 8),
            Text(
              'Made by D.cyber',
              style: AppTheme.cookieRegular(16, color: AppTheme.indigo400),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('OK',
                style: AppTheme.interMedium(14,
                    color: isDark
                        ? AppTheme.onSurface
                        : AppTheme.onSurfaceLight)),
          ),
        ],
      ),
    );
  }
}

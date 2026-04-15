import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/scan_model.dart';
import '../theme/app_theme.dart';
import '../utils/scan_type_detector.dart';

class ScanResultSheet extends StatelessWidget {
  final ScanModel scan;
  final VoidCallback onSave;
  final VoidCallback onDiscard;

  const ScanResultSheet({
    super.key,
    required this.scan,
    required this.onSave,
    required this.onDiscard,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF0b121e).withAlpha(204)
            : AppTheme.surfaceLight,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(32),
          topRight: Radius.circular(32),
        ),
        border: Border.all(
          color:
              isDark ? Colors.white.withAlpha(51) : Colors.black.withAlpha(26),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(128),
            blurRadius: 80,
            offset: const Offset(0, 40),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSuccessHeader(isDark),
              const SizedBox(height: 24),
              _buildInfoGrid(isDark),
              const SizedBox(height: 24),
              _buildActionButtons(context, isDark),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSuccessHeader(bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'CAPTURE SUCCESSFUL',
                style: AppTheme.interMedium(11, color: AppTheme.accentDim)
                    .copyWith(letterSpacing: 1),
              ),
              const SizedBox(height: 4),
              Text(
                'Object Identified',
                style: AppTheme.manropeExtraBold(
                  28,
                  color:
                      isDark ? AppTheme.onSurface : AppTheme.onSurfaceLight,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppTheme.accent.withAlpha(102),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF4edea3).withAlpha(38),
                blurRadius: 40,
              ),
            ],
          ),
          child: const Icon(
            Icons.check_circle,
            color: AppTheme.accentDim,
            size: 28,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoGrid(bool isDark) {
    return Column(
      children: [
        _buildInfoBlock(
          label: 'Encoded Content',
          value: scan.content,
          isDark: isDark,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildMetaBlock(
                icon: Icons.qr_code_2,
                label: 'FORMAT',
                value: scan.type.toUpperCase(),
                isDark: isDark,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildMetaBlock(
                icon: Icons.schedule,
                label: 'TIMESTAMP',
                value: scan.formattedDate,
                isDark: isDark,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInfoBlock({
    required String label,
    required String value,
    required bool isDark,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surfaceContainerLow : AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color:
              isDark ? Colors.white.withAlpha(13) : Colors.black.withAlpha(13),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: AppTheme.interMedium(11, color: AppTheme.onSurfaceMuted)
                .copyWith(letterSpacing: 1),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: AppTheme.manropeBold(
              16,
              color: isDark ? const Color(0xFFc0c1ff) : AppTheme.primaryLight,
            ),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  /// Meta block uses VERTICAL layout (icon on top, text below) to avoid
  /// text being squeezed into a narrow column and rendering character-by-character.
  Widget _buildMetaBlock({
    required IconData icon,
    required String label,
    required String value,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surfaceContainerLow : AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color:
              isDark ? Colors.white.withAlpha(13) : Colors.black.withAlpha(13),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isDark
                  ? AppTheme.surfaceContainerHighest
                  : const Color(0xFFEFF4FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: isDark ? AppTheme.indigo400 : AppTheme.primaryLight,
              size: 20,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: AppTheme.interMedium(11, color: AppTheme.onSurfaceMuted)
                .copyWith(letterSpacing: 0.5),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTheme.manropeBold(
              14,
              color: isDark ? AppTheme.onSurface : AppTheme.onSurfaceLight,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, bool isDark) {
    return Column(
      children: [
        _buildPrimaryButton(context, isDark),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  onSave();
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.archive_outlined),
                label: const Text('Save to History'),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _shareScan(context),
                icon: const Icon(Icons.share_outlined),
                label: const Text('Share'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: () {
            onDiscard();
            Navigator.pop(context);
          },
          icon: const Icon(Icons.close, size: 16),
          label: const Text('Discard result'),
          style: TextButton.styleFrom(
            foregroundColor: isDark
                ? AppTheme.onSurfaceMuted.withAlpha(153)
                : AppTheme.onSurfaceMutedLight.withAlpha(153),
          ),
        ),
      ],
    );
  }

  Widget _buildPrimaryButton(BuildContext context, bool isDark) {
    final label = scan.primaryActionLabel;
    final icon = _getPrimaryIcon();

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primary, AppTheme.primaryEnd],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: ElevatedButton.icon(
        onPressed: () => _performPrimaryAction(context),
        icon: Icon(icon),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 64),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          elevation: 0,
        ),
      ),
    );
  }

  IconData _getPrimaryIcon() {
    switch (scan.contentType) {
      case ScanContentType.url:
        return Icons.open_in_new;
      case ScanContentType.phone:
        return Icons.phone;
      case ScanContentType.email:
        return Icons.email;
      case ScanContentType.wifi:
        return Icons.wifi_password;
      case ScanContentType.text:
      case ScanContentType.product:
        return Icons.content_copy;
      case ScanContentType.event:
        return Icons.event_available;
    }
  }

  void _performPrimaryAction(BuildContext context) async {
    switch (scan.contentType) {
      case ScanContentType.url:
        final uri = Uri.parse(scan.content);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        }
        break;
      case ScanContentType.phone:
        final uri = Uri.parse('tel:${scan.content}');
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri);
        }
        break;
      case ScanContentType.email:
        final uri = Uri.parse('mailto:${scan.content}');
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri);
        }
        break;
      case ScanContentType.wifi:
      case ScanContentType.text:
      case ScanContentType.product:
      case ScanContentType.event:
        await Clipboard.setData(ClipboardData(text: scan.content));
        if (!context.mounted) return;
        _showSnackBar(context, 'Copied to clipboard');
        break;
    }
  }

  void _shareScan(BuildContext context) {
    Share.share(
        'Scanned: ${scan.content}\n\nType: ${scan.scanTypeLabel}\nShared from Precision Lens');
  }

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.accent,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

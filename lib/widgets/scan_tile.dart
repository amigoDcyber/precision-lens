import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/scan_model.dart';
import '../theme/app_theme.dart';
import '../utils/scan_type_detector.dart';

class ScanTile extends StatelessWidget {
  final ScanModel scan;
  final int index;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const ScanTile({
    super.key,
    required this.scan,
    required this.index,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isEven = index % 2 == 0;

    final tileColor = isDark
        ? (isEven ? AppTheme.surface : AppTheme.surfaceLow)
        : (isEven ? AppTheme.surfaceLight : const Color(0xFFEFF4FF));

    return Dismissible(
      key: Key('scan_${scan.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: AppTheme.errorRed,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(
          Icons.delete,
          color: Colors.white,
        ),
      ),
      onDismissed: (_) => onDelete(),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: tileColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark
                ? Colors.white.withAlpha(13)
                : Colors.black.withAlpha(13),
          ),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.all(16),
          leading: CircleAvatar(
            radius: 28,
            backgroundColor: isDark
                ? AppTheme.accent.withAlpha(26)
                : AppTheme.accentLight.withAlpha(26),
            child: Icon(
              scan.icon,
              color: isDark ? AppTheme.accent : AppTheme.accentLight,
            ),
          ),
          title: Text(
            scan.content,
            style: AppTheme.manropeBold(
              15,
              color: isDark ? AppTheme.onSurface : AppTheme.onSurfaceLight,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            scan.subtitle,
            style: AppTheme.interRegular(13,
                color: isDark
                    ? AppTheme.onSurfaceMuted
                    : AppTheme.onSurfaceMutedLight),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: _getContextualIcon(),
                onPressed: () => _performAction(context),
                color: isDark
                    ? AppTheme.onSurfaceMuted
                    : AppTheme.onSurfaceMutedLight,
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: onDelete,
                color: isDark
                    ? AppTheme.onSurfaceMuted
                    : AppTheme.onSurfaceMutedLight,
              ),
            ],
          ),
          onTap: onTap,
        ),
      ),
    );
  }

  Icon _getContextualIcon() {
    switch (scan.contentType) {
      case ScanContentType.url:
        return const Icon(Icons.open_in_new);
      case ScanContentType.product:
        return const Icon(Icons.search);
      case ScanContentType.text:
        return const Icon(Icons.content_copy);
      case ScanContentType.wifi:
        return const Icon(Icons.share);
      case ScanContentType.event:
        return const Icon(Icons.event_available);
      case ScanContentType.email:
        return const Icon(Icons.email);
      case ScanContentType.phone:
        return const Icon(Icons.phone);
    }
  }

  void _performAction(BuildContext context) async {
    switch (scan.contentType) {
      case ScanContentType.url:
        final uri = Uri.parse(scan.content);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        } else {
          if (!context.mounted) return;
          _showError(context, 'Cannot open URL');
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
      case ScanContentType.product:
      case ScanContentType.text:
      case ScanContentType.wifi:
      case ScanContentType.event:
        await Clipboard.setData(ClipboardData(text: scan.content));
        if (!context.mounted) return;
        _showSuccess(context, 'Copied to clipboard');
        break;
    }
  }

  void _showSuccess(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.accent,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.errorRed,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

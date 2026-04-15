import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class TypeBadge extends StatelessWidget {
  final String type;

  const TypeBadge({
    super.key,
    required this.type,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isDark
            ? AppTheme.accent.withAlpha(26)
            : AppTheme.accentLight.withAlpha(26),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        type.toUpperCase(),
        style: AppTheme.interBold(10,
                color: isDark ? AppTheme.accent : AppTheme.accentLight)
            .copyWith(letterSpacing: 0.5),
      ),
    );
  }
}

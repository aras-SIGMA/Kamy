import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class SettingsTile extends StatelessWidget {
  const SettingsTile({
    required super.key,
    this.label,
    this.icon,
    required this.selected,
    required this.onTap,
    this.circle = false,
  });

  final String? label;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final foreground = selected ? colors.textOnPrimary : colors.textPrimary;
    final radius = circle ? AppRadius.pill : AppRadius.medium;

    return Semantics(
      button: true,
      selected: selected,
      label: label ?? 'Pilihan',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: Container(
          width: circle ? 48 : null,
          height: 48,
          padding: circle
              ? null
              : const EdgeInsets.symmetric(horizontal: AppSpace.lg),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? colors.primary : colors.surfaceRaised,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: colors.border),
          ),
          child: icon != null
              ? Icon(icon, size: AppText.subheading, color: foreground)
              : Text(
                label ?? '',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w600,
                ),
              ),
        ),
      ),
    );
  }
}

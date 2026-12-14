import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Permukaan kaca dengan blur terkendali. Pakai hanya pada area persisten,
/// bukan pada setiap item daftar yang digulir.
class FrostedCard extends StatelessWidget {
  const FrostedCard({
    required super.key,
    required this.child,
    this.width,
    this.height,
    this.padding = EdgeInsets.zero,
    this.radius = AppRadius.card,
  });

  final Widget child;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final borderRadius = BorderRadius.all(Radius.circular(radius));

    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: colors.frostBlur,
          sigmaY: colors.frostBlur,
        ),
        child: Container(
          width: width,
          height: height,
          padding: padding,
          decoration: BoxDecoration(
            color: colors.frostOverlay,
            borderRadius: borderRadius,
            border: Border.all(color: colors.border),
          ),
          child: child,
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../core/app_assets.dart';

class BarberAvatar extends StatelessWidget {
  const BarberAvatar({
    super.key,
    this.size = 64,
    this.borderRadius,
  });

  final double size;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? BorderRadius.circular(size * 0.34);

    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: radius,
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1B0C0C).withValues(alpha: 0.10),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Image.asset(
        AppAssets.barberPlaceholder,
        fit: BoxFit.cover,
      ),
    );
  }
}

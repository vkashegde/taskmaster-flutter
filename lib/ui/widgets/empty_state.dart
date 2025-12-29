import 'package:flutter/material.dart';

import '../../constants/colors.dart';
import '../../constants/size_constants.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.title, required this.subtitle, required this.icon});

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: AppSizes.emptyCircleSize,
            height: AppSizes.emptyCircleSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: kNeonCyan),
              boxShadow: const [BoxShadow(color: kNeonCyanShadow, blurRadius: 30, spreadRadius: 2)],
            ),
            child: Icon(icon, color: Colors.white, size: AppSizes.emptyIconSize),
          ),
          const SizedBox(height: AppSizes.spacingXl),
          Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: AppSizes.spacingSm),
          Text(
            subtitle,
            style: theme.textTheme.bodySmall?.copyWith(color: Colors.white70),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

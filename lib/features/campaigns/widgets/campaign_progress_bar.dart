import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

class CampaignProgressBar extends StatelessWidget {
  const CampaignProgressBar({super.key, required this.percent});

  final double percent;

  @override
  Widget build(BuildContext context) {
    final p = percent.clamp(0, 100);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: p),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (_, v, __) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: v / 100,
            minHeight: 8,
            backgroundColor: Colors.grey.shade300,
            color: AppColors.primary,
          ),
        );
      },
    );
  }
}

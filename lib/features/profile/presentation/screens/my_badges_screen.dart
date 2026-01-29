import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';

class MyBadgesScreen extends StatelessWidget {
  const MyBadgesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Badges"),
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left),
          onPressed: () => context.pop(),
        ),
      ),
      body: GridView.count(
        padding: const EdgeInsets.all(20),
        crossAxisCount: 3,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.8,
        children: [
          _BadgeItem(icon: Iconsax.heart, label: "Helper", unlocked: true),
          _BadgeItem(icon: Iconsax.star, label: "Top Rated", unlocked: true),
          _BadgeItem(icon: Iconsax.people, label: "Social", unlocked: true),
          _BadgeItem(
            icon: Iconsax.volume_high,
            label: "Voice",
            unlocked: false,
          ),
          _BadgeItem(icon: Iconsax.verify, label: "Verified", unlocked: false),
          _BadgeItem(
            icon: Iconsax.security,
            label: "Guardian",
            unlocked: false,
          ),
        ],
      ),
    );
  }
}

class _BadgeItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool unlocked;

  const _BadgeItem({
    required this.icon,
    required this.label,
    required this.unlocked,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: unlocked
                  ? AppColors.primaryContainer
                  : Colors.grey.shade200,
              shape: BoxShape.circle,
              boxShadow: unlocked
                  ? [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.2),
                        blurRadius: 10,
                      ),
                    ]
                  : null,
            ),
            child: Center(
              child: Icon(
                icon,
                size: 30,
                color: unlocked ? AppColors.primary : Colors.grey.shade400,
              ),
            ),
          ).animate(target: unlocked ? 1 : 0).scale(),
        ),
        const Gap(8),
        Text(
          label,
          style: TextStyle(
            color: unlocked ? Colors.black : Colors.grey,
            fontWeight: unlocked ? FontWeight.bold : FontWeight.normal,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

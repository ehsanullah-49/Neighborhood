import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';
import '../../../../core/theme/app_colors.dart';

class AboutAppScreen extends StatelessWidget {
  const AboutAppScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("About"),
        
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left),
          onPressed: () => context.pop(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Icon(Iconsax.people, size: 80, color: AppColors.primary),
            const Gap(24),
            Text(
              "Neighborhood Helper",
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const Text("Version 1.0.0", style: TextStyle(color: Colors.grey)),
            const Gap(40),
            const Text(
              "Our mission is to connect neighbors and build stronger, safer, and more helpful communities.",
              textAlign: TextAlign.center,
              style: TextStyle(height: 1.5, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}

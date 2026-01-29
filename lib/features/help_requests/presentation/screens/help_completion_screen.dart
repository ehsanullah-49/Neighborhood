import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/presentation/widgets/primary_button.dart';

class HelpCompletionScreen extends StatelessWidget {
  const HelpCompletionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Icon(Iconsax.like_1, size: 80, color: AppColors.primary)
                .animate().scale(curve: Curves.elasticOut),
              const Gap(24),
              Text(
                "Help Completed!",
                style: Theme.of(context).textTheme.headlineMedium,
              ).animate().fadeIn(),
              const Gap(8),
              const Text("How was your experience with John Doe?"),
              const Gap(32),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) => const Icon(Iconsax.star, size: 40, color: Colors.amber)),
              ),
              
              const Gap(32),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.light ? Colors.grey.shade50 : Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(16), 
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: const TextField(
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: "Write a review (optional)...",
                    border: InputBorder.none,
                  ),
                ),
              ),
              
              const Gap(40),
              PrimaryButton(
                text: "Submit Feedback",
                onPressed: () => context.go('/home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

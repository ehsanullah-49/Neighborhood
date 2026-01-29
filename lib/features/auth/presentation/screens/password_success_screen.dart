import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/presentation/widgets/primary_button.dart';

class PasswordSuccessScreen extends StatelessWidget {
  const PasswordSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 120,
                width: 120,
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Iconsax.tick_circle,
                  size: 60,
                  color: AppColors.success,
                ),
              ).animate().scale(curve: Curves.elasticOut, duration: 800.ms),
              const Gap(32),
              
              Text(
                "Password Reset!",
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium,
              ).animate().fadeIn(delay: 300.ms).moveY(begin: 10, end: 0),
              
              const Gap(16),
              Text(
                "Your password has been successfully reset. click below to log in securely.",
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).hintColor,
                ),
              ).animate().fadeIn(delay: 400.ms),
              
              const Gap(40),
              PrimaryButton(
                text: "Continue to Login",
                onPressed: () => context.go('/login'),
              ).animate().fadeIn(delay: 500.ms).moveY(begin: 20, end: 0),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:neighborhood_app/core/theme/app_colors.dart';
import '../../../../core/presentation/widgets/custom_text_field.dart';
import '../../../../core/presentation/widgets/primary_button.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left),
          onPressed: () => context.pop(),
        ),
        title: const Text("New Password"),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Gap(20),
              Text(
                "Create new password",
                style: Theme.of(context).textTheme.headlineMedium,
              ).animate().fadeIn().moveY(begin: 10, end: 0),
              const Gap(8),
              Text(
                "Your new password must be different from previous used passwords.",
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).hintColor,
                ),
              ).animate().fadeIn(delay: 200.ms),
              const Gap(32),

              CustomTextField(
                hintText: "New Password",
                prefixIcon: Iconsax.lock,
                obscureText: !_isPasswordVisible,
                suffixIcon: IconButton(
                  icon: Icon(
                    _isPasswordVisible ? Iconsax.eye : Iconsax.eye_slash,
                    color: Colors.grey,
                  ),
                  onPressed: () =>
                      setState(() => _isPasswordVisible = !_isPasswordVisible),
                ),
              ).animate().fadeIn(delay: 300.ms),
              const Gap(16),

              CustomTextField(
                hintText: "Confirm Password",
                prefixIcon: Iconsax.lock,
                obscureText: !_isConfirmPasswordVisible,
                suffixIcon: IconButton(
                  icon: Icon(
                    _isConfirmPasswordVisible ? Iconsax.eye : Iconsax.eye_slash,
                    color: Colors.grey,
                  ),
                  onPressed: () => setState(
                    () =>
                        _isConfirmPasswordVisible = !_isConfirmPasswordVisible,
                  ),
                ),
              ).animate().fadeIn(delay: 400.ms),
              const Gap(32),

              PrimaryButton(
                text: "Reset Password",
                onPressed: () => context.push('/password-success'),
              ).animate().fadeIn(delay: 500.ms).moveY(begin: 20, end: 0),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/presentation/widgets/primary_button.dart';

class RequestStatusScreen extends StatelessWidget {
  const RequestStatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        
        title: const Text("Request Status"),
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left_2),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              // Helper Profile Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                  border: Border.all(color: Colors.grey.withOpacity(0.1)),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 30,
                      backgroundImage: AssetImage(
                        'assets/images/user_avatar.png',
                      ), // Placeholder
                    ),
                    const Gap(16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Helper",
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        Text(
                          "John Doe",
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const Row(
                          children: [
                            Icon(Iconsax.star, size: 14, color: Colors.amber),
                            Text(" 4.9"),
                          ],
                        ),
                      ],
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(
                        Iconsax.message,
                        color: AppColors.primary,
                      ),
                      onPressed: () => context.push('/chat'),
                    ),
                    IconButton(
                      icon: const Icon(Iconsax.call, color: AppColors.primary),
                      onPressed: () {},
                    ),
                  ],
                ),
              ).animate().fadeIn().slideY(begin: -0.2, end: 0),

              const Gap(40),
              // Vertical Stepper
              Expanded(
                child: ListView(
                  children: [
                    _StepItem(
                      title: "Request Pending",
                      subtitle: "Waiting for helpers...",
                      isActive: false,
                      isCompleted: true,
                    ),
                    _StepItem(
                      title: "Request Accepted",
                      subtitle: "John Doe accepted your request",
                      isActive: false,
                      isCompleted: true,
                    ),
                    _StepItem(
                      title: "In Progress",
                      subtitle: "Helper is working on it",
                      isActive: true,
                      isCompleted: false,
                    ),
                    _StepItem(
                      title: "Completed",
                      subtitle: "Help completed",
                      isActive: false,
                      isCompleted: false,
                      isLast: true,
                    ),
                  ],
                ),
              ),

              PrimaryButton(
                text: "Mark as Completed",
                onPressed: () => context.push('/completion'),
              ).animate().fadeIn(delay: 500.ms),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepItem extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool isActive;
  final bool isCompleted;
  final bool isLast;

  const _StepItem({
    required this.title,
    required this.subtitle,
    this.isActive = false,
    this.isCompleted = false,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    Color color = isCompleted
        ? AppColors.success
        : (isActive ? AppColors.primary : Colors.grey.shade300);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              height: 24,
              width: 24,
              decoration: BoxDecoration(
                color: isCompleted ? AppColors.success : Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: color, width: 2),
              ),
              child: isCompleted
                  ? const Icon(
                      Iconsax.tick_circle,
                      size: 16,
                      color: Colors.white,
                    )
                  : (isActive
                        ? Center(
                            child: Container(
                              height: 10,
                              width: 10,
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                              ),
                            ),
                          )
                        : null),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 50,
                color: isCompleted ? AppColors.success : Colors.grey.shade300,
              ),
          ],
        ),
        const Gap(16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isActive || isCompleted ? Colors.black : Colors.grey,
                ),
              ),
              const Gap(4),
              Text(
                subtitle,
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
              const Gap(32),
            ],
          ),
        ),
      ],
    );
  }
}

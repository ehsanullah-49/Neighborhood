import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/presentation/widgets/primary_button.dart';

class RequestDetailsScreen extends StatelessWidget {
  const RequestDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Image.asset(
                'assets/images/sample_repair.png', // Placeholder
                fit: BoxFit.cover,
              ),
            ),
            leading: IconButton(
              icon: const Icon(Iconsax.arrow_left, color: Colors.white),
              onPressed: () => context.pop(),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.primaryContainer,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text("Fixing", style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                      ),
                      const Spacer(),
                      const Text("2h ago", style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                  const Gap(16),
                  
                  Text(
                    "Fix Leaking Tap",
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const Gap(24),
                  
                  // Requester Info
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).brightness == Brightness.light ? Colors.grey.shade50 : Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          radius: 24,
                          backgroundImage: AssetImage('assets/images/user_avatar.png'), // Placeholder
                        ),
                        const Gap(16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Sarah Miller", style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                            const Row(
                              children: [
                                Icon(Iconsax.star, size: 14, color: Colors.amber),
                                Gap(4),
                                Text("4.8"),
                              ],
                            ),
                          ],
                        ),
                        const Spacer(),
                        CircleAvatar(
                          backgroundColor: Colors.green.shade100,
                          child: const Icon(Iconsax.verify, color: Colors.green),
                        ),
                      ],
                    ),
                  ),
                  
                  const Gap(24),
                  Text("Description", style: Theme.of(context).textTheme.titleLarge),
                  const Gap(8),
                  Text(
                    "The tap in my kitchen has been leaking for two days. I don't have the right tools to fix it. It's a standard mixer tap. Need someone who knows plumbing basics.",
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5, color: Colors.grey.shade700),
                  ),
                  
                  const Gap(24),
                  Row(
                     children: [
                       const Icon(Iconsax.location, color: AppColors.primary),
                       const Gap(8),
                       Text("Greenwood Ave, Apt 4B", style: Theme.of(context).textTheme.bodyLarge),
                     ],
                  ),
                  
                  const Gap(40),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => context.push('/chat'),
                          child: const Text("Chat"),
                        ),
                      ),
                      const Gap(16),
                      Expanded(
                        child: PrimaryButton(
                          text: "Accept Help",
                          onPressed: () => context.push('/request-status'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/presentation/widgets/primary_button.dart';

class GroupDetailsScreen extends StatelessWidget {
  const GroupDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text("Neighborhood Watch", style: TextStyle(color: Colors.white, fontSize: 16)),
              background: Container(
                color: AppColors.primary,
                child: Center(
                  child: Icon(Iconsax.people, size: 80, color: Colors.white.withOpacity(0.5)),
                ),
              ),
            ),
            leading: IconButton(
              icon: const Icon(Iconsax.arrow_left, color: Colors.white),
              onPressed: () => context.pop(),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text("1.2k members"),
                      const Spacer(),
                      ElevatedButton(
                        onPressed: () {},
                         style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey.shade200,
                          foregroundColor: Colors.black,
                          elevation: 0,
                        ),
                        child: const Text("Joined"),
                      ),
                    ],
                  ),
                  const Gap(20),
                  const Text("Feed", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  const Gap(10),
                  // Mock Feed Item
                   Container(
                    height: 150,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Center(child: Text("Start a discussion...")),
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

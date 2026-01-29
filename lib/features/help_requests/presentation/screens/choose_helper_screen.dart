import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/presentation/widgets/primary_button.dart';

class ChooseHelperScreen extends StatelessWidget {
  const ChooseHelperScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Choose Helper"),
        
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: 3,
        separatorBuilder: (context, index) => const Gap(16),
        itemBuilder: (context, index) {
          return _HelperCard(
            index: index,
          ).animate().fadeIn(delay: Duration(milliseconds: index * 100));
        },
      ),
    );
  }
}

class _HelperCard extends StatelessWidget {
  final int index;
  const _HelperCard({required this.index});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.black.withOpacity(0.2)
                : Colors.grey.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: Colors.blue.shade100,
                child: Text("H$index"),
              ),
              const Gap(16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Helper Name",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Row(
                    children: [
                      const Icon(Iconsax.star, size: 14, color: Colors.amber),
                      Text(" 4.${8 + index} • 1${index}0 Jobs done"),
                    ],
                  ),
                ],
              ),
            ],
          ),
          const Gap(16),
          const Text(
            "Hi, I can help you with this task. I have experience...",
            style: TextStyle(color: Colors.grey),
          ),
          const Gap(16),
          PrimaryButton(
            text: "Select Helper",
            onPressed: () => context.push('/request-status'),
          ),
        ],
      ),
    );
  }
}

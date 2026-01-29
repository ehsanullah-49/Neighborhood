import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';
import 'package:neighborhood_app/core/theme/app_colors.dart';
import '../../../../core/presentation/widgets/custom_text_field.dart';
import '../../../../core/presentation/widgets/primary_button.dart';

class CreatePollScreen extends StatelessWidget {
  const CreatePollScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        
        title: const Text("Create Poll"),
        leading: IconButton(
          icon: const Icon(Iconsax.close_circle),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text("Question"),
            const Gap(8),
            const CustomTextField(hintText: "Ask a question..."),
            const Gap(24),
            const Text("Options"),
            const Gap(8),
            const CustomTextField(hintText: "Option 1"),
            const Gap(12),
            const CustomTextField(hintText: "Option 2"),
            const Gap(12),
            OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Iconsax.add),
              label: const Text("Add Option"),
            ),
            const Gap(40),
            PrimaryButton(text: "Post Poll", onPressed: () => context.pop()),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';

import '../../../../core/providers/service_providers.dart'; // Added
import '../../../../core/services/user_service.dart'; // Added

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProfileAsync = ref.watch(currentUserStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile"),
        actions: [
          IconButton(
            icon: const Icon(Iconsax.setting),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: userProfileAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
        data: (user) {
          if (user == null) return const Center(child: Text("User not found"));

          return SingleChildScrollView(
            child: Column(
              children: [
                const Gap(20),
                // Avatar & Info
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.primary, width: 2),
                      ),
                      child: const CircleAvatar(
                        radius: 50,
                        backgroundImage: AssetImage(
                          'assets/images/user_avatar.png',
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: () => context.push('/edit-profile'),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Iconsax.edit,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                      ),
                    ),
                  ],
                ).animate().scale(),
                const Gap(16),
                Text(
                  user.name,
                  style: Theme.of(context).textTheme.headlineSmall,
                ).animate().fadeIn(),
                Text(
                  user.location?.name ?? 'Unknown Location',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: Colors.grey),
                ),
                const Gap(8),

                // Bio (Optional support later)
                // if (userProfile.bio.isNotEmpty) ...
                const Gap(24),

                // Stats
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _StatItem(label: "Helped", value: "12"),
                    _StatItem(label: "Posted", value: "0"),
                    _StatItem(label: "Groups", value: "3"),
                  ],
                ).animate().fadeIn(delay: 200.ms),

                const Gap(32),
                // Menu
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      _ProfileMenuItem(
                        icon: Iconsax.user,
                        text: "Edit Profile",
                        onTap: () => context.push('/edit-profile'),
                      ),
                      _ProfileMenuItem(
                        icon: Iconsax.medal,
                        text: "My Badges",
                        onTap: () => context.push('/my-badges'),
                      ),
                      _ProfileMenuItem(
                        icon: Iconsax.forbidden_2,
                        text: "Blocked Users",
                        onTap: () => context.push('/blocked-users'),
                      ),
                      _ProfileMenuItem(
                        icon: Iconsax.logout,
                        text: "Logout",
                        textColor: Colors.red,
                        iconColor: Colors.red,
                        onTap: () => context.go('/login'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  const _StatItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
      ],
    );
  }
}

class _ProfileMenuItem extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback onTap;
  final Color? textColor;
  final Color? iconColor;

  const _ProfileMenuItem({
    required this.icon,
    required this.text,
    required this.onTap,
    this.textColor,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: (iconColor ?? AppColors.primary).withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: iconColor ?? AppColors.primary),
      ),
      title: Text(
        text,
        style: TextStyle(
          color: textColor ?? Colors.black87,
          fontWeight: FontWeight.w600,
        ),
      ),
      trailing: const Icon(Iconsax.arrow_right_3, size: 16, color: Colors.grey),
      contentPadding: EdgeInsets.zero,
    );
  }
}

import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';
import '../../../../core/theme/app_colors.dart';

import '../../../../core/providers/theme_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeProvider);
    final isDarkMode = themeMode == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Settings"),
        
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            "General",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const Gap(16),
          SwitchListTile(
            title: const Text("Dark Mode"),
            value: isDarkMode,
            onChanged: (val) => ref.read(themeProvider.notifier).toggleTheme(),
            activeColor: AppColors.primary,
            contentPadding: EdgeInsets.zero,
          ),

          const Gap(24),
          const Text(
            "Account",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const Gap(16),
          ListTile(
            title: const Text("Edit Profile"),
            trailing: const Icon(
              Iconsax.arrow_right_3,
              size: 16,
              color: Colors.grey,
            ),
            onTap: () => context.push('/edit-profile'),
            contentPadding: EdgeInsets.zero,
          ),
          ListTile(
            title: const Text("Change Password"),
            trailing: const Icon(
              Iconsax.arrow_right_3,
              size: 16,
              color: Colors.grey,
            ),
            onTap: () => context.push('/change-password'),
            contentPadding: EdgeInsets.zero,
          ),
          ListTile(
            title: const Text("Terms & Privacy"),
            trailing: const Icon(
              Iconsax.arrow_right_3,
              size: 16,
              color: Colors.grey,
            ),
            onTap: () => context.push('/terms-privacy'),
            contentPadding: EdgeInsets.zero,
          ),
          ListTile(
            title: const Text("About App"),
            trailing: const Icon(
              Iconsax.arrow_right_3,
              size: 16,
              color: Colors.grey,
            ),
            onTap: () => context.push('/about-app'),
            contentPadding: EdgeInsets.zero,
          ),
          ListTile(
            title: const Text("Logout", style: TextStyle(color: Colors.red)),
            leading: const Icon(Iconsax.logout, color: Colors.red),
            onTap: () async {
              await showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text("Logout"),
                  content: const Text("Are you sure you want to logout?"),
                  actions: [
                    TextButton(
                      onPressed: () => context.pop(),
                      child: const Text("Cancel"),
                    ),
                    TextButton(
                      onPressed: () async {
                        context.pop(); // Close dialog
                        await FirebaseAuth.instance.signOut();
                        if (context.mounted) {
                          context.go('/login');
                        }
                      },
                      child: const Text(
                        "Logout",
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              );
            },
            contentPadding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/providers/service_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsStream = ref.watch(adminServiceProvider).getAdminStatsStream();
    const primaryColor = Color(0xFF1E3A8A);
    const secondaryColor = Color(0xFF14B8A6);
    const bgColor = Color(0xF9FAFBFF);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          "Dashboard",
          style: TextStyle(
            color: Color(0xFF111827),
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Iconsax.notification, color: Color(0xFF6B7280)),
            onPressed: () {},
          ),
          const Gap(8),
        ],
      ),
      body: StreamBuilder<Map<String, int>>(
        stream: statsStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: primaryColor),
            );
          }

          final stats = snapshot.data ?? {};
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        title: "Total Users",
                        value: stats['users']?.toString() ?? '0',
                        icon: Iconsax.people,
                        color: primaryColor,
                        onTap: () => _navigateToTab(context, 1),
                      ),
                    ),
                    const Gap(16),
                    Expanded(
                      child: _StatCard(
                        title: "Active Posts",
                        value: stats['posts']?.toString() ?? '0',
                        icon: Iconsax.document_text,
                        color: secondaryColor,
                        onTap: () => _navigateToTab(context, 2),
                      ),
                    ),
                  ],
                ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1),
                const Gap(16),
                Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            title: "Reports",
                            value: stats['reports']?.toString() ?? '0',
                            icon: Iconsax.danger,
                            color: const Color(0xFFEF4444),
                            onTap: () => _navigateToTab(context, 3),
                          ),
                        ),
                        const Gap(16),
                        Expanded(
                          child: _StatCard(
                            title: "Banned Users",
                            value: stats['banned']?.toString() ?? '0',
                            icon: Icons.block,
                            color: const Color(0xFF111827),
                            onTap: () => _navigateToTab(context, 1),
                          ),
                        ),
                      ],
                    )
                    .animate()
                    .fadeIn(duration: 600.ms, delay: 200.ms)
                    .slideY(begin: 0.1),
                const Gap(32),
                const Text(
                  'Quick Actions',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF111827),
                  ),
                ).animate().fadeIn(delay: 400.ms),
                const Gap(16),
                _ActionTile(
                  title: "Review Reports",
                  subtitle: "Moderate reported content and users",
                  icon: Iconsax.info_circle,
                  color: const Color(0xFFEF4444),
                  onTap: () => _navigateToTab(context, 3),
                ).animate().fadeIn(delay: 500.ms).slideX(),
                const Gap(12),
                _ActionTile(
                  title: "User Verification",
                  subtitle: "Approve or reject new users",
                  icon: Iconsax.verify,
                  color: secondaryColor,
                  onTap: () => context.push('/user-verification'),
                ).animate().fadeIn(delay: 600.ms).slideX(),
                const Gap(12),
                _ActionTile(
                  title: "Admin Logs",
                  subtitle: "View recent administrative actions",
                  icon: Iconsax.task_square,
                  color: primaryColor,
                  onTap: () => context.push('/admin-logs'),
                ).animate().fadeIn(delay: 700.ms).slideX(),
              ],
            ),
          );
        },
      ),
    );
  }

  void _navigateToTab(BuildContext context, int index) {
    StatefulNavigationShell.of(context).goBranch(index);
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const Gap(16),
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
            ),
            Text(
              title,
              style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
                const Gap(16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF111827),
                        ),
                      ),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Iconsax.arrow_right_3,
                  size: 16,
                  color: Color(0xFF9CA3AF),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

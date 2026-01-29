import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/providers/service_providers.dart';

class NeighborItem extends ConsumerWidget {
  final Map<String, dynamic> user;
  const NeighborItem({super.key, required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statusAsync = ref.watch(friendStatusStreamProvider(user['uid']));
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      color: isDark
          ? const Color(0xFF121621) // Dark: surface color
          : Colors.white,
      child: ListTile(
        leading: GestureDetector(
          onTap: () {
            context.push('/user-profile/${user['uid']}');
          },
          child: CircleAvatar(
            backgroundImage: user['avatar'] != null
                ? NetworkImage(user['avatar'])
                : null,
            backgroundColor: AppColors.primary.withOpacity(0.1),
            child: user['avatar'] == null
                ? const Icon(Iconsax.user, color: AppColors.primary)
                : null,
          ),
        ),
        title: Text(
          user['name'],
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(user['location']?['name'] ?? "Neighbor"),
        onTap: () {
          context.push('/user-profile/${user['uid']}');
        },
        trailing: statusAsync.when(
          data: (status) {
            if (status == 'friends') {
              return Text(
                "Friends",
                style: TextStyle(
                  color: Colors.green.shade700,
                  fontWeight: FontWeight.bold,
                ),
              );
            } else if (status == 'pending_sent') {
              return TextButton(
                onPressed: null,
                child: Text(
                  "Request Sent",
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              );
            } else if (status == 'pending_received') {
              return const Text(
                "Check Requests",
                style: TextStyle(color: AppColors.primary, fontSize: 12),
              );
            } else {
              return TextButton.icon(
                onPressed: () async {
                  await ref
                      .read(friendServiceProvider)
                      .sendFriendRequest(user['uid']);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Request sent!")),
                    );
                  }
                },
                icon: const Icon(Iconsax.user_add, size: 20),
                label: const Text("Add"),
              );
            }
          },
          loading: () => const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          error: (_, __) => const Icon(Iconsax.info_circle),
        ),
      ),
    );
  }
}

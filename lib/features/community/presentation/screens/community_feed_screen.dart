import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/providers/service_providers.dart';
import '../../services/friend_service.dart';
import '../widgets/neighbor_item.dart';

class CommunityFeedScreen extends ConsumerWidget {
  const CommunityFeedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usersAsync = ref.watch(allUsersStreamProvider);
    final requestsCountAsync = ref.watch(friendRequestsCountProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Neighbors"),
        
      ),
      body: Column(
        children: [
          // Requests Banner
          requestsCountAsync.when(
            data: (count) {
              if (count == 0) return const SizedBox.shrink();
              return Container(
                color: AppColors.primary.withOpacity(0.1),
                child: ListTile(
                  leading: const Icon(
                    Iconsax.user_add,
                    color: AppColors.primary,
                  ),
                  title: Text(
                    "$count Friend Requests",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  trailing: const Icon(
                    Iconsax.arrow_right_3,
                    size: 16,
                    color: AppColors.primary,
                  ),
                  onTap: () => context.push('/friend-requests'),
                ),
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),

          Expanded(
            child: usersAsync.when(
              data: (users) {
                if (users.isEmpty) {
                  return const Center(child: Text("No neighbors found."));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    final user = users[index];
                    return NeighborItem(user: user);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text("Error: $err")),
            ),
          ),
        ],
      ),
    );
  }
}

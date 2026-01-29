import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import '../../../../core/providers/service_providers.dart';
import '../../../../core/theme/app_colors.dart';

class LikersListScreen extends ConsumerWidget {
  final String postId;

  const LikersListScreen({super.key, required this.postId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final likersAsync = ref.watch(postLikersDetailsStreamProvider(postId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Liked by'),
      ),
      body: likersAsync.when(
        data: (likers) {
          if (likers.isEmpty) {
            return const Center(
              child: Text('No likes yet'),
            );
          }
          return ListView.builder(
            itemCount: likers.length,
            itemBuilder: (context, index) {
              final user = likers[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.primary.withOpacity(0.1),
                  backgroundImage: user['avatar'] != null
                      ? NetworkImage(user['avatar'])
                      : null,
                  child: user['avatar'] == null
                      ? const Icon(Iconsax.user, color: AppColors.primary)
                      : null,
                ),
                title: Text(
                  user['name'] ?? 'Neighbor',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                onTap: () => context.push('/user-profile/${user['uid']}'),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }
}

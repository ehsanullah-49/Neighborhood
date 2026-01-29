import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/providers/service_providers.dart';
import '../../services/friend_service.dart';

class FriendRequestsScreen extends ConsumerWidget {
  const FriendRequestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requestsStream = ref.watch(friendRequestsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Friend Requests"),
        
      ),
      body: requestsStream.when(
        data: (requests) {
          if (requests.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Iconsax.user_minus, size: 64, color: Colors.grey),
                  Gap(16),
                  Text(
                    "No pending requests",
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final request = requests[index];
              return _RequestItem(request: request);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text("Error: $err")),
      ),
    );
  }
}

class _RequestItem extends ConsumerWidget {
  final FriendRequest request;

  const _RequestItem({required this.request});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => context.push('/user-profile/${request.uid}'),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundImage: request.avatar != null
                    ? NetworkImage(request.avatar!)
                    : null,
                backgroundColor: AppColors.primary.withOpacity(0.1),
                child: request.avatar == null
                    ? const Icon(Iconsax.user, color: AppColors.primary)
                    : null,
              ),
              const Gap(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      request.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const Text(
                      "wants to be your neighbor",
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  IconButton(
                    onPressed: () async {
                      await ref
                          .read(friendServiceProvider)
                          .acceptFriendRequest(request.uid, request.name);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Request Accepted")),
                        );
                      }
                    },
                    icon: const Icon(
                      Iconsax.tick_circle,
                      color: Colors.green,
                      size: 28,
                    ),
                  ),
                  IconButton(
                    onPressed: () async {
                      await ref
                          .read(friendServiceProvider)
                          .rejectFriendRequest(request.uid);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Request Removed")),
                        );
                      }
                    },
                    icon: const Icon(
                      Iconsax.close_circle,
                      color: Colors.red,
                      size: 28,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Provider for requests
final friendRequestsStreamProvider =
    StreamProvider.autoDispose<List<FriendRequest>>((ref) {
      return ref.watch(friendServiceProvider).getFriendRequestsStream();
    });

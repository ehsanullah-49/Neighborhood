import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../../core/theme/app_colors.dart';
import '../../../messaging/providers/messaging_providers.dart';
import '../../../messaging/data/models/messaging_models.dart';
import '../../../../core/providers/service_providers.dart';
import '../../../../core/services/user_service.dart';

class ChatListScreen extends ConsumerWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chatsAsync = ref.watch(userChatsStreamProvider);
    final currentUser = ref.watch(currentUserStreamProvider).value;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Messages"),
        
      ),
      body: chatsAsync.when(
        data: (chats) {
          if (chats.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    height: 150,
                    width: 150,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      image: const DecorationImage(
                        image: AssetImage(
                          'assets/images/auth_illustration.png',
                        ),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const Gap(24),
                  Text(
                    "No messages yet",
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Gap(8),
                  Text(
                    "Start a conversation with your neighbors!",
                    style: TextStyle(color: Colors.grey.shade400, fontSize: 13),
                  ),
                ],
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: chats.length,
            separatorBuilder: (context, index) => const Gap(16),
            itemBuilder: (context, index) {
              final chat = chats[index];
              return _ConversationItem(
                chat: chat,
                currentUserId: currentUser?.uid ?? '',
              ).animate().fadeIn(delay: Duration(milliseconds: index * 100));
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text("Error: $err")),
      ),
    );
  }
}

class _ConversationItem extends ConsumerWidget {
  final ChatModel chat;
  final String currentUserId;

  const _ConversationItem({required this.chat, required this.currentUserId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Identify other user
    final otherUserId = chat.participants.firstWhere(
      (id) => id != currentUserId,
      orElse: () => '',
    );

    // Fetch other user details (FutureProvider or Stream would be better, but for now just fetch once)
    // Actually, we can use a FutureBuilder or a dedicated provider.
    // Let's assume we can get it from UserService.

    return FutureBuilder<UserModel?>(
      future: ref.read(userServiceProvider).getUserById(otherUserId),
      builder: (context, snapshot) {
        final otherUser = snapshot.data;
        final name = otherUser?.name ?? "User";
        final image = otherUser?.profileImage;

        // Unread count (placeholder logic from model, assuming we track it)
        // For MVP we didn't implement increment logic fully, but UI support is here
        final unreadCount = chat.unreadCounts[currentUserId] ?? 0;
        final isUnread = unreadCount > 0;

        return InkWell(
          onTap: () {
            context.push(
              '/chat',
              extra: {
                'chatId': chat.id,
                'otherUserId': otherUserId,
                'otherUserName': name,
                'otherUserImage': image,
              },
            );
          },
          child: Row(
            children: [
              Stack(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundImage: image != null ? NetworkImage(image) : null,
                    backgroundColor: AppColors.primary.withOpacity(0.1),
                    child: image == null
                        ? Text(
                            name.isNotEmpty ? name[0].toUpperCase() : '?',
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                            ),
                          )
                        : null,
                  ),
                  // Online indicator (could optimize to only show if online)
                  _OnlineIndicator(userId: otherUserId),
                ],
              ),
              const Gap(16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          name,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                fontWeight: isUnread
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                        ),
                      ],
                    ),
                    const Gap(4),
                    Consumer(
                      builder: (context, ref, child) {
                        final typingAsync = ref.watch(
                          typingStatusStreamProvider("${chat.id}|$otherUserId"),
                        );
                        return typingAsync.when(
                          data: (isTyping) {
                            if (isTyping) {
                              return const Text(
                                "Typing...",
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              );
                            }
                            return Text(
                              chat.lastMessage ?? "No messages",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: isUnread ? Colors.black87 : Colors.grey.shade600,
                                fontWeight: isUnread
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                              ),
                            );
                          },
                          loading: () => Text(
                            chat.lastMessage ?? "No messages",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: isUnread ? Colors.black87 : Colors.grey.shade600,
                            ),
                          ),
                          error: (_, __) => Text(
                            chat.lastMessage ?? "No messages",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: isUnread ? Colors.black87 : Colors.grey.shade600,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              if (isUnread) ...[
                const Gap(8),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    unreadCount.toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _OnlineIndicator extends ConsumerWidget {
  final String userId;
  const _OnlineIndicator({required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final presenceAsync = ref.watch(userPresenceStreamProvider(userId));

    return presenceAsync.when(
      data: (data) {
        if (data['status'] == 'online') {
          return Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              height: 14,
              width: 14,
              decoration: BoxDecoration(
                color: Colors.green,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
          );
        }
        return const SizedBox.shrink();
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}

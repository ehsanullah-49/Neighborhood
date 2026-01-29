import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../../core/theme/app_colors.dart';
import '../../../../core/providers/service_providers.dart';
import '../../../../core/services/notification_service.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  IconData _getIconForType(String type) {
    switch (type) {
      case NotificationType.friendRequest:
        return Iconsax.user_add;
      case NotificationType.friendAccepted:
        return Iconsax.people;
      case NotificationType.newPost:
        return Iconsax.document_text;
      case NotificationType.newHelpRequest:
        return Iconsax.heart;
      case NotificationType.postLiked:
        return Iconsax.like_1;
      case NotificationType.postCommented:
        return Iconsax.message_text;
      case NotificationType.commentReplied:
        return Iconsax.message_2;
      case NotificationType.helpOffered:
        return Iconsax.verify;
      case NotificationType.helpCompleted:
        return Iconsax.tick_circle;
      case NotificationType.newMessage:
        return Iconsax.sms;
      default:
        return Iconsax.notification;
    }
  }

  Color _getColorForType(String type) {
    switch (type) {
      case NotificationType.friendRequest:
      case NotificationType.friendAccepted:
        return Colors.blue;
      case NotificationType.newPost:
      case NotificationType.newHelpRequest:
        return AppColors.primary;
      case NotificationType.postLiked:
        return Colors.pink;
      case NotificationType.postCommented:
      case NotificationType.commentReplied:
        return Colors.orange;
      case NotificationType.helpOffered:
        return Colors.teal;
      case NotificationType.helpCompleted:
        return Colors.green;
      case NotificationType.newMessage:
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  Future<void> _handleNotificationTap(
    BuildContext context,
    WidgetRef ref,
    NotificationModel notification,
  ) async {
    // Mark as read
    await ref.read(notificationServiceProvider).markAsRead(notification.id);

    if (!context.mounted) return;

    // Navigate based on type
    switch (notification.type) {
      case NotificationType.friendRequest:
        context.push('/friend-requests');
        break;
      case NotificationType.friendAccepted:
        context.push('/user-profile/${notification.fromUserId}');
        break;
      case NotificationType.newPost:
      case NotificationType.postLiked:
      case NotificationType.postCommented:
      case NotificationType.commentReplied:
        if (notification.relatedId != null) {
          context.push('/post-details/${notification.relatedId}');
        }
        break;
      case NotificationType.newHelpRequest:
      case NotificationType.helpOffered:
      case NotificationType.helpCompleted:
        if (notification.relatedId != null) {
          context.push('/request-details/${notification.relatedId}');
        }
        break;
      case NotificationType.newMessage:
        // Navigate to chat screen
        // We assume relatedId is the chatId
        context.push(
          '/chat',
          extra: {
            'chatId': notification.relatedId,
            'otherUserId': notification.fromUserId,
            'otherUserName': notification.fromUserName,
            'otherUserImage': notification.fromUserAvatar,
          },
        );
        break;
      default:
        // Just mark as read
        break;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationsAsync = ref.watch(notificationsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        
        title: const Text("Notifications"),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Iconsax.more),
            onSelected: (value) async {
              if (value == 'mark_all') {
                await ref.read(notificationServiceProvider).markAllAsRead();
              } else if (value == 'clear_all') {
                await ref
                    .read(notificationServiceProvider)
                    .clearAllNotifications();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'mark_all',
                child: Row(
                  children: [
                    Icon(Iconsax.tick_circle, size: 20),
                    Gap(12),
                    Text('Mark all as read'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'clear_all',
                child: Row(
                  children: [
                    Icon(Iconsax.trash, size: 20, color: Colors.red),
                    Gap(12),
                    Text('Clear all', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: notificationsAsync.when(
        data: (notifications) {
          if (notifications.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Iconsax.notification,
                    size: 64,
                    color: Theme.of(context).disabledColor.withOpacity(0.3),
                  ),
                  const Gap(16),
                  Text(
                    "No notifications yet",
                    style: TextStyle(
                      color: Theme.of(context).hintColor,
                      fontSize: 16,
                    ),
                  ),
                  const Gap(8),
                  Text(
                    "You'll be notified about friend requests,\nlikes, comments, and more",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Theme.of(context).hintColor.withOpacity(0.7),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            );
          }

          // Group notifications by date
          final now = DateTime.now();
          final today = DateTime(now.year, now.month, now.day);
          final yesterday = today.subtract(const Duration(days: 1));

          final todayNotifications = notifications.where((n) {
            final date = DateTime.fromMillisecondsSinceEpoch(n.timestamp);
            return date.isAfter(today);
          }).toList();

          final earlierNotifications = notifications.where((n) {
            final date = DateTime.fromMillisecondsSinceEpoch(n.timestamp);
            return date.isBefore(today);
          }).toList();

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (todayNotifications.isNotEmpty) ...[
                _SectionHeader(title: "Today"),
                const Gap(12),
                ...todayNotifications.asMap().entries.map(
                  (entry) =>
                      _NotificationTile(
                            notification: entry.value,
                            icon: _getIconForType(entry.value.type),
                            color: _getColorForType(entry.value.type),
                            onTap: () => _handleNotificationTap(
                              context,
                              ref,
                              entry.value,
                            ),
                          )
                          .animate()
                          .fadeIn(delay: Duration(milliseconds: 50 * entry.key))
                          .slideX(begin: 0.1, end: 0),
                ),
              ],
              if (earlierNotifications.isNotEmpty) ...[
                if (todayNotifications.isNotEmpty) const Gap(24),
                _SectionHeader(title: "Earlier"),
                const Gap(12),
                ...earlierNotifications.asMap().entries.map(
                  (entry) =>
                      _NotificationTile(
                            notification: entry.value,
                            icon: _getIconForType(entry.value.type),
                            color: _getColorForType(entry.value.type),
                            onTap: () => _handleNotificationTap(
                              context,
                              ref,
                              entry.value,
                            ),
                          )
                          .animate()
                          .fadeIn(delay: Duration(milliseconds: 50 * entry.key))
                          .slideX(begin: 0.1, end: 0),
                ),
              ],
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text("Error: $err")),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.bold,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final NotificationModel notification;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _NotificationTile({
    required this.notification,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: notification.isRead
              ? Theme.of(context).cardColor
              : AppColors.primary.withOpacity(0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Theme.of(context).dividerColor.withOpacity(0.1),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const Gap(16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        timeago.format(
                          DateTime.fromMillisecondsSinceEpoch(
                            notification.timestamp,
                          ),
                        ),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  const Gap(4),
                  Text(
                    notification.message,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).textTheme.bodySmall?.color,
                    ),
                  ),
                ],
              ),
            ),
            if (!notification.isRead) ...[
              const Gap(8),
              Container(
                height: 10,
                width: 10,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

import 'package:firebase_auth/firebase_auth.dart';
import 'package:iconsax/iconsax.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../../core/providers/service_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../features/messaging/providers/messaging_providers.dart';
import '../../services/help_request_service.dart';

class HelpRequestCard extends ConsumerWidget {
  final HelpRequestModel request;

  const HelpRequestCard({super.key, required this.request});

  void _showRequestOptions(BuildContext context, WidgetRef ref) {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;
    final isOwner = currentUserId == request.authorId;
    final isHelper = currentUserId == request.helperId;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            if (isOwner) ...[
              ListTile(
                leading: const Icon(Iconsax.edit),
                title: const Text('Edit Request'),
                onTap: () {
                  Navigator.pop(context);
                  context.push('/edit-request/${request.id}');
                },
              ),
              ListTile(
                leading: const Icon(Iconsax.trash, color: Colors.red),
                title: const Text('Delete Request', style: TextStyle(color: Colors.red)),
                onTap: () async {
                  Navigator.pop(context);
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Delete Help Request'),
                      content: const Text('Are you sure you want to delete this request?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Delete', style: TextStyle(color: Colors.red)),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true) {
                    try {
                      await ref.read(helpRequestServiceProvider).deleteRequest(request.id);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Help request deleted')),
                        );
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error: $e')),
                        );
                      }
                    }
                  }
                },
              ),
              if (request.status == 'in_progress')
                ListTile(
                  leading: const Icon(Iconsax.close_circle, color: Colors.orange),
                  title: const Text('Cancel Helper', style: TextStyle(color: Colors.orange)),
                  onTap: () async {
                    Navigator.pop(context);
                    try {
                      await ref.read(helpRequestServiceProvider).cancelHelp(request.id);
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error: $e')),
                        );
                      }
                    }
                  },
                ),
            ] else if (isHelper) ...[
              ListTile(
                leading: const Icon(Iconsax.close_circle, color: Colors.orange),
                title: const Text('Cancel Help', style: TextStyle(color: Colors.orange)),
                onTap: () async {
                  Navigator.pop(context);
                  try {
                    await ref.read(helpRequestServiceProvider).cancelHelp(request.id);
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error: $e')),
                      );
                    }
                  }
                },
              ),
            ] else ...[
              ListTile(
                leading: const Icon(Iconsax.user),
                title: const Text('View Profile'),
                onTap: () {
                  Navigator.pop(context);
                  context.push('/user-profile/${request.authorId}');
                },
              ),
              ListTile(
                leading: const Icon(Iconsax.flag),
                title: const Text('Report Request'),
                onTap: () {
                  Navigator.pop(context);
                  _showRequestReportDialog(context, ref);
                },
              ),
            ],
            const Gap(8),
          ],
        ),
      ),
    );
  }

  Future<void> _offerHelp(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(helpRequestServiceProvider).offerHelp(request.id);
      
      final currentUser = ref.read(currentUserStreamProvider).value;
      if (currentUser == null) return;

      final repo = ref.read(messagingRepositoryProvider);
      final chatId = await repo.createChat(currentUser.uid, request.authorId);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('You are now helping with this request!')),
        );
        context.push('/chat', extra: {
          'chatId': chatId,
          'otherUserId': request.authorId,
          'otherUserName': request.authorName,
          'otherUserImage': request.authorAvatar,
        });
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _markComplete(BuildContext context, WidgetRef ref) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Mark as Complete'),
        content: const Text('Has your helper successfully assisted you?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Not Yet'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Yes, Complete!'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await ref.read(helpRequestServiceProvider).markCompleted(request.id);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Request marked as complete! Thank you!')),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')),
          );
        }
      }
    }
  }

  void _showRequestReportDialog(BuildContext context, WidgetRef ref) {
    final reasons = ['Spam', 'Harassment', 'Inappropriate Content', 'Misleading', 'Other'];
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Report Request"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: reasons.map((reason) => ListTile(
            title: Text(reason),
            onTap: () async {
              Navigator.pop(context);
              try {
                await ref.read(adminServiceProvider).createReport(
                  contentId: request.id,
                  contentType: 'request',
                  reason: reason,
                );
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Request reported successfully')),
                  );
                }
              } catch (e) {
                 if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error reporting request: $e')),
                  );
                }
              }
            },
          )).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;
    final isOwner = currentUserId == request.authorId;
    final isHelper = currentUserId == request.helperId;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).brightness == Brightness.dark ? Colors.black.withOpacity(0.2) : Colors.grey.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () => context.push('/user-profile/${request.authorId}'),
                child: Container(
                  height: 50,
                  width: 50,
                  decoration: BoxDecoration(
                    color: Theme.of(context).dividerColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                    image: request.authorAvatar != null
                        ? DecorationImage(
                            image: NetworkImage(request.authorAvatar!),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: request.authorAvatar == null
                      ? Icon(Iconsax.user, color: Theme.of(context).hintColor)
                      : null,
                ),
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
                            request.authorName,
                            style: Theme.of(context).textTheme.titleMedium,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          timeago.format(DateTime.fromMillisecondsSinceEpoch(request.timestamp)),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const Gap(4),
                        GestureDetector(
                          onTap: () => _showRequestOptions(context, ref),
                          child: Icon(Iconsax.more, size: 20, color: Theme.of(context).hintColor),
                        ),
                      ],
                    ),
                    const Gap(4),
                    Text(
                      request.title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const Gap(4),
                    Text(
                      request.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const Gap(12),
                    Row(
                      children: [
                        StatusTag(text: request.category, color: AppColors.primary.withOpacity(0.1)),
                        const Gap(8),
                        StatusBadge(status: request.status),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (request.status == 'open' && !isOwner) ...[
            const Gap(16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _offerHelp(context, ref),
                icon: const Icon(Iconsax.heart, size: 18),
                label: const Text('Offer Help'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ] else if (request.status == 'in_progress' && isOwner) ...[
            const Gap(16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _markComplete(context, ref),
                icon: const Icon(Iconsax.tick_circle, size: 18),
                label: const Text('Mark Complete'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ] else if (request.status == 'in_progress' && isHelper) ...[
            const Gap(12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Iconsax.people, size: 18, color: Colors.blue.shade700),
                  const Gap(8),
                  Text(
                    "You're helping with this request",
                    style: TextStyle(color: Colors.blue.shade700, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ] else if (request.status == 'completed') ...[
            const Gap(12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Iconsax.tick_circle, size: 18, color: Colors.green.shade700),
                  const Gap(8),
                  Text(
                    "This request has been completed",
                    style: TextStyle(color: Colors.green.shade700, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color textColor;
    String text;

    switch (status) {
      case 'open':
        bgColor = Colors.green.withOpacity(0.1);
        textColor = Colors.green;
        text = 'Open';
        break;
      case 'in_progress':
        bgColor = Colors.orange.withOpacity(0.1);
        textColor = Colors.orange;
        text = 'In Progress';
        break;
      case 'completed':
        bgColor = Theme.of(context).disabledColor.withOpacity(0.1);
        textColor = Theme.of(context).disabledColor;
        text = 'Completed';
        break;
      default:
        bgColor = Theme.of(context).disabledColor.withOpacity(0.1);
        textColor = Theme.of(context).disabledColor;
        text = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
      ),
    );
  }
}

class StatusTag extends StatelessWidget {
  final String text;
  final Color color;

  const StatusTag({super.key, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

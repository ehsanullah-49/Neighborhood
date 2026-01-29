import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../../core/theme/app_colors.dart';
import '../../../../core/providers/service_providers.dart';
import '../../services/post_service.dart';
import '../../services/comment_service.dart';

class PostDetailsScreen extends ConsumerStatefulWidget {
  final String postId;

  const PostDetailsScreen({super.key, required this.postId});

  @override
  ConsumerState<PostDetailsScreen> createState() => _PostDetailsScreenState();
}

class _PostDetailsScreenState extends ConsumerState<PostDetailsScreen> {
  final TextEditingController _commentController = TextEditingController();
  String? _replyingToCommentId;
  String? _replyingToName;
  bool _isSending = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _sendComment() async {
    final content = _commentController.text.trim();
    if (content.isEmpty) return;

    setState(() => _isSending = true);

    try {
      await ref
          .read(commentServiceProvider)
          .addComment(
            postId: widget.postId,
            content: content,
            parentId: _replyingToCommentId,
          );
      _commentController.clear();
      setState(() {
        _replyingToCommentId = null;
        _replyingToName = null;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  void _startReply(String commentId, String authorName) {
    setState(() {
      _replyingToCommentId = commentId;
      _replyingToName = authorName;
    });
    FocusScope.of(context).requestFocus(FocusNode());
  }

  void _cancelReply() {
    setState(() {
      _replyingToCommentId = null;
      _replyingToName = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final postAsync = ref.watch(postsStreamProvider);
    final commentsAsync = ref.watch(postCommentsStreamProvider(widget.postId));
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      appBar: AppBar(title: const Text("Post")),
      body: Column(
        children: [
          Expanded(
            child: postAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('Error: $err')),
              data: (posts) {
                final post = posts
                    .where((p) => p.id == widget.postId)
                    .firstOrNull;
                if (post == null) {
                  return const Center(child: Text('Post not found'));
                }

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Post Header
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () =>
                                context.push('/user-profile/${post.authorId}'),
                            child: CircleAvatar(
                              backgroundImage: post.authorAvatar != null
                                  ? NetworkImage(post.authorAvatar!)
                                  : null,
                              backgroundColor: AppColors.primary.withOpacity(
                                0.1,
                              ),
                              radius: 20,
                              child: post.authorAvatar == null
                                  ? const Icon(
                                      Iconsax.user,
                                      color: AppColors.primary,
                                    )
                                  : null,
                            ),
                          ),
                          const Gap(12),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => context.push(
                                '/user-profile/${post.authorId}',
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    post.authorName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    timeago.format(
                                      DateTime.fromMillisecondsSinceEpoch(
                                        post.timestamp,
                                      ),
                                    ),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (currentUserId == post.authorId)
                            PopupMenuButton<String>(
                              onSelected: (value) async {
                                if (value == 'edit') {
                                  context.push('/edit-post/${post.id}');
                                } else if (value == 'delete') {
                                  final confirm = await showDialog<bool>(
                                    context: context,
                                    builder: (ctx) => AlertDialog(
                                      title: const Text('Delete Post'),
                                      content: const Text('Are you sure?'),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(ctx, false),
                                          child: const Text('Cancel'),
                                        ),
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(ctx, true),
                                          child: const Text(
                                            'Delete',
                                            style: TextStyle(color: Colors.red),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                  if (confirm == true) {
                                    await ref
                                        .read(postServiceProvider)
                                        .deletePost(post.id);
                                    if (context.mounted) context.pop();
                                  }
                                }
                              },
                              itemBuilder: (context) => [
                                const PopupMenuItem(
                                  value: 'edit',
                                  child: Text('Edit'),
                                ),
                                const PopupMenuItem(
                                  value: 'delete',
                                  child: Text(
                                    'Delete',
                                    style: TextStyle(color: Colors.red),
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                      const Gap(16),
                      // Post Content
                      Text(post.content, style: const TextStyle(fontSize: 16)),
                      if (post.imageUrl != null) ...[
                        const Gap(12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            post.imageUrl!,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ],
                      const Gap(16),
                      // Like/Comment Stats
                      Row(
                        children: [
                          if (post.likeCount > 0) ...[
                            const Icon(
                              Iconsax.heart5,
                              size: 16,
                              color: Colors.red,
                            ),
                            const Gap(4),
                            Text(
                              '${post.likeCount}',
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                            const Gap(16),
                          ],
                          Text(
                            '${post.commentCount} comments',
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                      const Divider(height: 32),
                      // Comments Section
                      const Text(
                        "Comments",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const Gap(16),
                      commentsAsync.when(
                        loading: () =>
                            const Center(child: CircularProgressIndicator()),
                        error: (err, _) => Text('Error loading comments: $err'),
                        data: (comments) {
                          if (comments.isEmpty) {
                            return Padding(
                              padding: const EdgeInsets.all(20),
                              child: Text(
                                'No comments yet. Be the first to comment!',
                                style: TextStyle(
                                  color:
                                      Theme.of(context).brightness ==
                                          Brightness.light
                                      ? Colors.grey.shade50
                                      : Colors.white.withOpacity(0.05),
                                ),
                                textAlign: TextAlign.center,
                              ),
                            );
                          }
                          return Column(
                            children: comments
                                .map(
                                  (comment) => _CommentWidget(
                                    comment: comment,
                                    currentUserId: currentUserId,
                                    onReply: (c) => _startReply(
                                      c.parentId ?? c.id,
                                      c.authorName,
                                    ),
                                    onDelete: (c) => _deleteComment(c),
                                    onEdit: (c) => _editComment(c),
                                  ),
                                )
                                .toList(),
                          );
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          // Reply indicator
          if (_replyingToName != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: Theme.of(context).brightness == Brightness.light
                  ? Colors.grey.shade100
                  : Colors.white.withOpacity(0.05),
              child: Row(
                children: [
                  Text(
                    'Replying to $_replyingToName',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Iconsax.close_circle, size: 18),
                    onPressed: _cancelReply,
                  ),
                ],
              ),
            ),
          // Comment Input
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              border: Border(
                top: BorderSide(color: Theme.of(context).dividerColor),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).brightness == Brightness.light
                          ? Colors.grey.shade100
                          : Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: TextField(
                      controller: _commentController,
                      decoration: InputDecoration(
                        hintText: _replyingToName != null
                            ? 'Write a reply...'
                            : 'Write a comment...',
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),
                const Gap(8),
                IconButton(
                  icon: _isSending
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Iconsax.send_1, color: AppColors.primary),
                  onPressed: _isSending ? null : _sendComment,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteComment(CommentModel comment) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Comment'),
        content: const Text('Are you sure you want to delete this comment?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      try {
        await ref
            .read(commentServiceProvider)
            .deleteComment(
              commentId: comment.id,
              postId: widget.postId,
              isReply: comment.parentId != null,
            );
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error: $e')));
        }
      }
    }
  }

  Future<void> _editComment(CommentModel comment) async {
    final controller = TextEditingController(text: comment.content);
    final newContent = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Comment'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(hintText: 'Edit your comment...'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (newContent != null &&
        newContent.isNotEmpty &&
        newContent != comment.content) {
      try {
        await ref
            .read(commentServiceProvider)
            .updateComment(commentId: comment.id, newContent: newContent);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error: $e')));
        }
      }
    }
  }
}

class _CommentWidget extends ConsumerWidget {
  final CommentModel comment;
  final String? currentUserId;
  final Function(CommentModel) onReply;
  final Function(CommentModel) onDelete;
  final Function(CommentModel) onEdit;

  const _CommentWidget({
    required this.comment,
    required this.currentUserId,
    required this.onReply,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOwner = currentUserId == comment.authorId;
    final repliesAsync = ref.watch(commentRepliesStreamProvider(comment.id));

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () => context.push('/user-profile/${comment.authorId}'),
                child: CircleAvatar(
                  radius: 16,
                  backgroundColor: AppColors.primary.withOpacity(0.1),
                  child: Text(comment.authorName[0].toUpperCase()),
                ),
              ),
              const Gap(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.light
                            ? Colors.grey.shade50
                            : Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GestureDetector(
                            onTap: () => context.push(
                              '/user-profile/${comment.authorId}',
                            ),
                            child: Text(
                              comment.authorName,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          const Gap(4),
                          Text(comment.content),
                        ],
                      ),
                    ),
                    const Gap(4),
                    Row(
                      children: [
                        Text(
                          timeago.format(
                            DateTime.fromMillisecondsSinceEpoch(
                              comment.timestamp,
                            ),
                          ),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const Gap(16),
                        GestureDetector(
                          onTap: () => onReply(comment),
                          child: Text(
                            'Reply',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        if (isOwner) ...[
                          const Gap(16),
                          GestureDetector(
                            onTap: () => onEdit(comment),
                            child: Text(
                              'Edit',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ),
                          const Gap(16),
                          GestureDetector(
                            onTap: () => onDelete(comment),
                            child: const Text(
                              'Delete',
                              style: TextStyle(fontSize: 12, color: Colors.red),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          // Replies
          repliesAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
            data: (replies) {
              if (replies.isEmpty) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(left: 40, top: 12),
                child: Column(
                  children: replies
                      .map(
                        (reply) => _ReplyWidget(
                          reply: reply,
                          currentUserId: currentUserId,
                          onDelete: () => onDelete(reply),
                          onEdit: () => onEdit(reply),
                          onReply: () => onReply(reply),
                        ),
                      )
                      .toList(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ReplyWidget extends StatelessWidget {
  final CommentModel reply;
  final String? currentUserId;
  final VoidCallback onDelete;
  final VoidCallback onEdit;
  final VoidCallback onReply;

  const _ReplyWidget({
    required this.reply,
    required this.currentUserId,
    required this.onDelete,
    required this.onEdit,
    required this.onReply,
  });

  @override
  Widget build(BuildContext context) {
    final isOwner = currentUserId == reply.authorId;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: AppColors.primary.withOpacity(0.1),
            child: Text(
              reply.authorName[0].toUpperCase(),
              style: const TextStyle(fontSize: 10),
            ),
          ),
          const Gap(8),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.light
                    ? Colors.grey.shade100
                    : Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        reply.authorName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        timeago.format(
                          DateTime.fromMillisecondsSinceEpoch(reply.timestamp),
                        ),
                        style: TextStyle(
                          fontSize: 10,
                          color:
                              Theme.of(context).brightness == Brightness.light
                              ? Colors.grey.shade50
                              : Colors.white.withOpacity(0.05),
                        ),
                      ),
                      const Gap(8),
                      // Reply Button
                      GestureDetector(
                        onTap: onReply,
                        child: const Icon(
                          Iconsax.redo,
                          size: 14,
                          color: Colors.grey,
                        ),
                      ),
                      if (isOwner) ...[
                        const Gap(8),
                        GestureDetector(
                          onTap: onEdit,
                          child: const Icon(
                            Iconsax.edit,
                            size: 14,
                            color: Colors.grey,
                          ),
                        ),
                        const Gap(8),
                        GestureDetector(
                          onTap: onDelete,
                          child: const Icon(
                            Iconsax.close_circle,
                            size: 14,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const Gap(4),
                  Text(reply.content, style: const TextStyle(fontSize: 13)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

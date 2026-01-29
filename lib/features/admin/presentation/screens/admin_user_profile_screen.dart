import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/providers/service_providers.dart';
import '../../../../core/services/user_service.dart';
import '../../../community/services/post_service.dart';
import '../../../community/services/comment_service.dart';

class AdminUserProfileScreen extends ConsumerWidget {
  final String userId;
  const AdminUserProfileScreen({super.key, required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userStream = ref.watch(userServiceProvider).getUserStream(userId);
    const primaryColor = Color(0xFF1E3A8A);

    return StreamBuilder<UserModel?>(
      stream: userStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final user = snapshot.data;
        if (user == null) {
          return const Scaffold(body: Center(child: Text("User not found")));
        }

        return DefaultTabController(
          length: 2,
          child: Scaffold(
            appBar: AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              iconTheme: const IconThemeData(color: Color(0xFF111827)),
              title: const Text("User Profile", style: TextStyle(color: Color(0xFF111827), fontWeight: FontWeight.bold)),
              actions: [
                if (!user.isAdmin)
                  PopupMenuButton(
                    icon: const Icon(Iconsax.more, color: Color(0xFF111827)),
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        onTap: () => _confirmBan(context, ref, user),
                        child: Text(user.isBanned ? "Unban User" : "Ban User"),
                      ),
                      PopupMenuItem(
                        onTap: () => _confirmDelete(context, ref, user),
                        child: const Text("Delete User", style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                const Gap(8),
              ],
            ),
            body: Column(
              children: [
                _buildHeader(user),
                const TabBar(
                  labelColor: primaryColor,
                  unselectedLabelColor: Color(0xFF6B7280),
                  indicatorColor: primaryColor,
                  tabs: [
                    Tab(text: "Posts"),
                    Tab(text: "Comments"),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _UserPostsList(userId: userId),
                      _UserCommentsList(userId: userId),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(UserModel user) {
    return Container(
      padding: const EdgeInsets.all(24),
      color: Colors.white,
      child: Row(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundImage: user.profileImage != null ? NetworkImage(user.profileImage!) : null,
            child: user.profileImage == null ? const Icon(Iconsax.user, size: 40) : null,
          ),
          const Gap(20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                Text(user.email, style: const TextStyle(color: Color(0xFF6B7280))),
                const Gap(8),
                Row(
                  children: [
                    _StatusBadge(isBanned: user.isBanned),
                    if (user.isAdmin) ...[
                      const Gap(8),
                      const _AdminBadge(),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _confirmBan(BuildContext context, WidgetRef ref, UserModel user) {
    // Logic similar to UserManagement but in profile context
    // This will be called via popup menu
    Future.delayed(Duration.zero, () {
      final reasonController = TextEditingController();
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(user.isBanned ? "Unban User" : "Ban User"),
          content: user.isBanned 
            ? Text("Are you sure you want to unban ${user.name}?")
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text("Ban ${user.name}?"),
                  const Gap(16),
                  TextField(controller: reasonController, decoration: const InputDecoration(labelText: 'Reason')),
                ],
              ),
          actions: [
            TextButton(onPressed: () => context.pop(), child: const Text("Cancel")),
            TextButton(
              onPressed: () async {
                if (user.isBanned) {
                  await ref.read(adminServiceProvider).unbanUser(user.uid);
                } else {
                  await ref.read(adminServiceProvider).banUser(user.uid, reasonController.text);
                }
                if (!context.mounted) return;
                context.pop();
              },
              child: Text(user.isBanned ? "Unban" : "Ban", style: TextStyle(color: user.isBanned ? Colors.green : Colors.red)),
            ),
          ],
        ),
      );
    });
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, UserModel user) {
    Future.delayed(Duration.zero, () {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("Delete User Permanently?"),
          content: const Text("This will remove all their posts, comments, and reports. This cannot be undone."),
          actions: [
            TextButton(onPressed: () => context.pop(), child: const Text("Cancel")),
            TextButton(
              onPressed: () async {
                await ref.read(adminServiceProvider).deleteUserDeep(user.uid);
                if (!context.mounted) return;
                context.pop();
                context.pop(); // Go back to users list
              },
              child: const Text("Delete", style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      );
    });
  }
}

class _UserPostsList extends ConsumerWidget {
  final String userId;
  const _UserPostsList({required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final postsStream = ref.watch(postServiceProvider).getPostsByUserStream(userId);

    return StreamBuilder<List<PostModel>>(
      stream: postsStream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final posts = snapshot.data!;
        if (posts.isEmpty) return const Center(child: Text("No posts found"));

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: posts.length,
          itemBuilder: (context, index) {
            final post = posts[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                title: Text(post.content, maxLines: 2, overflow: TextOverflow.ellipsis),
                subtitle: Text(DateFormat('MMM dd, HH:mm').format(DateTime.fromMillisecondsSinceEpoch(post.timestamp))),
                trailing: IconButton(
                  icon: const Icon(Iconsax.trash, color: Colors.red, size: 20),
                  onPressed: () => _confirmDeletePost(context, ref, post.id),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _confirmDeletePost(BuildContext context, WidgetRef ref, String postId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Post?"),
        content: const Text("This will also remove all comments and reports for this post."),
        actions: [
          TextButton(onPressed: () => context.pop(), child: const Text("Cancel")),
          TextButton(
            onPressed: () async {
              await ref.read(adminServiceProvider).deletePostDeep(postId);
              if (context.mounted) context.pop();
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _UserCommentsList extends ConsumerWidget {
  final String userId;
  const _UserCommentsList({required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final commentsStream = ref.watch(commentServiceProvider).getCommentsByUserStream(userId);

    return StreamBuilder<List<CommentModel>>(
      stream: commentsStream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final comments = snapshot.data!;
        if (comments.isEmpty) return const Center(child: Text("No comments found"));

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: comments.length,
          itemBuilder: (context, index) {
            final comment = comments[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                title: Text(comment.content, maxLines: 2, overflow: TextOverflow.ellipsis),
                subtitle: Text("Post ID: ${comment.postId}\n${DateFormat('MMM dd, HH:mm').format(DateTime.fromMillisecondsSinceEpoch(comment.timestamp))}"),
                trailing: IconButton(
                  icon: const Icon(Iconsax.trash, color: Colors.red, size: 20),
                  onPressed: () => _confirmDeleteComment(context, ref, comment.id),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _confirmDeleteComment(BuildContext context, WidgetRef ref, String commentId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Comment?"),
        content: const Text("This will permanently remove this comment."),
        actions: [
          TextButton(onPressed: () => context.pop(), child: const Text("Cancel")),
          TextButton(
            onPressed: () async {
              await ref.read(adminServiceProvider).deleteComment(commentId);
              if (context.mounted) context.pop();
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final bool isBanned;
  const _StatusBadge({required this.isBanned});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isBanned ? const Color(0xFFEF4444).withOpacity(0.1) : const Color(0xFF22C55E).withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isBanned ? "Banned" : "Active",
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: isBanned ? const Color(0xFFEF4444) : const Color(0xFF22C55E),
        ),
      ),
    );
  }
}

class _AdminBadge extends StatelessWidget {
  const _AdminBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF1E3A8A).withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Text(
         "Admin",
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Color(0xFF1E3A8A),
        ),
      ),
    );
  }
}

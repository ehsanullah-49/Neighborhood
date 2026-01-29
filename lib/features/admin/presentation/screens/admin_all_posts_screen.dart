import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/providers/service_providers.dart';
import '../../../community/services/post_service.dart';

class AdminAllPostsScreen extends ConsumerWidget {
  const AdminAllPostsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final postsStream = ref.watch(postServiceProvider).getPostsStream();
    const primaryColor = Color(0xFF1E3A8A);
    const bgColor = Color(0xF9FAFBFF);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          "All Posts",
          style: TextStyle(
            color: Color(0xFF111827),
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: StreamBuilder<List<PostModel>>(
        stream: postsStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: primaryColor));
          }
          
          final posts = snapshot.data ?? [];
          if (posts.isEmpty) {
            return _buildEmptyState();
          }

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: posts.length,
            separatorBuilder: (context, index) => const Gap(16),
            itemBuilder: (context, index) {
              final post = posts[index];
              return _AdminPostCard(
                post: post,
                onDelete: () => _confirmDeletePost(context, ref, post),
                onTap: () => context.push('/post-details/${post.id}'),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Iconsax.document_text, size: 64, color: Colors.grey[300]),
          const Gap(16),
          Text(
            "No posts found in the community",
            style: TextStyle(color: Colors.grey[500], fontSize: 16),
          ),
        ],
      ),
    );
  }

  void _confirmDeletePost(BuildContext context, WidgetRef ref, PostModel post) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Post Permanently?"),
        content: const Text("This action will remove the post, all its comments, and associated reports from Firebase."),
        actions: [
          TextButton(onPressed: () => context.pop(), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              await ref.read(adminServiceProvider).deletePostDeep(post.id);
              if (context.mounted) context.pop();
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEF4444), foregroundColor: Colors.white),
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }
}

class _AdminPostCard extends StatelessWidget {
  final PostModel post;
  final VoidCallback onDelete;
  final VoidCallback onTap;

  const _AdminPostCard({
    required this.post,
    required this.onDelete,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('MMM dd, yyyy • HH:mm').format(
      DateTime.fromMillisecondsSinceEpoch(post.timestamp)
    );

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: const Color(0xFFF3F4F6),
                  backgroundImage: post.authorAvatar != null ? NetworkImage(post.authorAvatar!) : null,
                  child: post.authorAvatar == null ? const Icon(Iconsax.user, size: 18, color: Color(0xFF9CA3AF)) : null,
                ),
                const Gap(12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(post.authorName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      Text(dateStr, style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 11)),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Iconsax.trash, color: Color(0xFFEF4444), size: 20),
                  onPressed: onDelete,
                ),
              ],
            ),
          ),
          if (post.imageUrl != null)
            ClipRRect(
              child: Image.network(
                post.imageUrl!,
                width: double.infinity,
                height: 200,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              post.content,
              style: const TextStyle(fontSize: 14, color: Color(0xFF1F2937)),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          InkWell(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: Color(0xFFF3F4F6))),
              ),
              child: const Center(
                child: Text(
                  "View Full Post",
                  style: TextStyle(color: Color(0xFF1E3A8A), fontWeight: FontWeight.w600, fontSize: 13),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/providers/service_providers.dart';
import '../../../../core/services/user_service.dart';

class CreatePostScreen extends ConsumerStatefulWidget {
  const CreatePostScreen({super.key});

  @override
  ConsumerState<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends ConsumerState<CreatePostScreen> {
  final TextEditingController _contentController = TextEditingController();
  bool _hasContent = false;

  @override
  void initState() {
    super.initState();
    _contentController.addListener(() {
      setState(() {
        _hasContent = _contentController.text.trim().isNotEmpty;
      });
    });
  }

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _createPost() async {
    if (!_hasContent) return;

    try {
      await ref
          .read(postServiceProvider)
          .createPost(
            content: _contentController.text.trim(),
            // TODO: Add image support
          );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Post created successfully')),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error creating post: $e")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final userProfileAsync = ref.watch(currentUserStreamProvider);

    return Scaffold(
      appBar: AppBar(
        
        title: const Text("Create Post"),
        leading: IconButton(
          icon: const Icon(Iconsax.close_circle),
          onPressed: () => context.pop(),
        ),
        actions: [
          TextButton(
            onPressed: _hasContent ? _createPost : null,
            child: Text(
              "Post",
              style: TextStyle(
                color: _hasContent
                    ? AppColors.primary
                    : Theme.of(context).disabledColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                userProfileAsync.when(
                  data: (user) {
                    return CircleAvatar(
                      backgroundImage: user?.profileImage != null
                          ? NetworkImage(user!.profileImage!)
                          : null,
                      radius: 20,
                      backgroundColor: AppColors.primary.withOpacity(0.1),
                      child: user?.profileImage == null
                          ? const Icon(Iconsax.user, color: AppColors.primary)
                          : null,
                    );
                  },
                  loading: () => const CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.grey,
                  ),
                  error: (_, __) => const CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.grey,
                  ),
                ),
                const Gap(12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    userProfileAsync.when(
                      data: (user) {
                        return Text(
                          user?.name ?? 'Neighbor',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        );
                      },
                      loading: () => const Text("Loading..."),
                      error: (_, __) => const Text("Neighbor"),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: Theme.of(context).dividerColor,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Text(
                            "Public",
                            style: TextStyle(
                              fontSize: 12,
                              color: Theme.of(context).hintColor,
                            ),
                          ),
                          Icon(
                            Iconsax.arrow_down_1,
                            size: 16,
                            color: Theme.of(context).hintColor,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const Gap(20),
            Expanded(
              child: TextField(
                controller: _contentController,
                maxLines: null,
                minLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                autofocus: false,
                decoration: const InputDecoration(
                  hintText: "What's happening in the neighborhood?",
                  border: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  filled: false,
                  fillColor: Colors.transparent,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
            // Session info
            // Session info removed
            const Gap(12),
            const Gap(12),
            const Divider(),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Iconsax.gallery, color: AppColors.primary),
                  onPressed: () {},
                ),
                IconButton(
                  icon: const Icon(Iconsax.camera, color: AppColors.primary),
                  onPressed: () {},
                ),
                IconButton(
                  icon: const Icon(Iconsax.chart, color: AppColors.primary),
                  onPressed: () {},
                ),
                IconButton(
                  icon: const Icon(Iconsax.location, color: AppColors.primary),
                  onPressed: () {},
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

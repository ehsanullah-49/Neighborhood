import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:neighborhood_app/core/providers/service_providers.dart';
import 'package:neighborhood_app/features/community/presentation/widgets/post_card.dart';
import 'package:neighborhood_app/features/help_requests/presentation/widgets/help_request_card.dart';
import '../../../../core/theme/app_colors.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedTab = 0; // 0: Feed, 1: Help Requests

  @override
  Widget build(BuildContext context) {
    final userProfileAsync = ref.watch(currentUserStreamProvider);
    final postsAsync = ref.watch(postsStreamProvider);
    final helpRequestsAsync = ref.watch(helpRequestsStreamProvider);
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;
    final friendIdsAsync = ref
        .watch(friendServiceProvider)
        .getFriendIdsStream(currentUserId ?? '');
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(backgroundColor: AppColors.background, toolbarHeight: 0),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Top Bar (Location & Icons)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        userProfileAsync.when(
                          data: (user) {
                            final locationName =
                                (user as dynamic)?.location?.name ??
                                'Unknown Location';
                            final shortLocation = locationName.length > 25
                                ? '${locationName.substring(0, 22)}...'
                                : locationName;

                            return Row(
                              children: [
                                const Icon(
                                  Iconsax.location,
                                  color: AppColors.primary,
                                ),
                                const Gap(8),
                                Text(
                                  shortLocation,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                              ],
                            );
                          },
                          loading: () => const SizedBox(
                            width: 100,
                            height: 20,
                            child: LinearProgressIndicator(),
                          ),
                          error: (_, __) => const Text('Location Error'),
                        ),
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Iconsax.search_normal),
                              onPressed: () => context.push('/search'),
                            ),
                            Stack(
                              children: [
                                IconButton(
                                  icon: const Icon(Iconsax.notification),
                                  onPressed: () =>
                                      context.push('/notifications'),
                                ),
                                Consumer(
                                  builder: (context, ref, child) {
                                    final unreadCountAsync = ref.watch(
                                      unreadNotificationsCountProvider,
                                    );
                                    return unreadCountAsync.when(
                                      data: (count) {
                                        if (count == 0) {
                                          return const SizedBox.shrink();
                                        }
                                        return Positioned(
                                          right: 8,
                                          top: 8,
                                          child: Container(
                                            width: 10,
                                            height: 10,
                                            decoration: const BoxDecoration(
                                              color: Colors.red,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                        );
                                      },
                                      loading: () => const SizedBox.shrink(),
                                      error: (_, __) => const SizedBox.shrink(),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),

                    const Gap(16),

                    // "What's on your mind?" Input
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color:
                                Theme.of(context).brightness == Brightness.light
                                ? Colors.grey.withOpacity(0.05)
                                : Colors.black.withOpacity(0.2),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          // Avatar - tap to go to profile
                          GestureDetector(
                            onTap: () {
                              final user = userProfileAsync.value;
                              if (user != null) {
                                context.push('/user-profile/${user.uid}');
                              }
                            },
                            child: userProfileAsync.when(
                              data: (user) => CircleAvatar(
                                radius: 20,
                                backgroundColor: AppColors.primary.withOpacity(
                                  0.1,
                                ),
                                backgroundImage: user?.profileImage != null
                                    ? NetworkImage(user!.profileImage!)
                                    : null,
                                child: user?.profileImage == null
                                    ? const Icon(
                                        Iconsax.user,
                                        color: AppColors.primary,
                                      )
                                    : null,
                              ),
                              loading: () => const CircleAvatar(
                                radius: 20,
                                backgroundColor: Colors.grey,
                              ),
                              error: (_, __) => const CircleAvatar(
                                radius: 20,
                                backgroundColor: Colors.grey,
                              ),
                            ),
                          ),
                          const Gap(12),
                          // Text area - tap to create post
                          Expanded(
                            child: GestureDetector(
                              onTap: () => _selectedTab == 0
                                  ? context.push('/create-post')
                                  : context.push('/create-request'),
                              child: Text(
                                _selectedTab == 0
                                    ? "What's happening nearby?"
                                    : "Need help from neighbors?",
                                style: TextStyle(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => _selectedTab == 0
                                ? context.push('/create-post')
                                : context.push('/create-request'),
                            child: Icon(
                              _selectedTab == 0
                                  ? Iconsax.gallery
                                  : Iconsax.heart,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const Gap(24),

                    // Toggle Tabs
                    Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.all(4),
                      child: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _selectedTab = 0),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: _selectedTab == 0
                                      ? (Theme.of(context).brightness ==
                                                Brightness.light
                                            ? AppColors.primary
                                            : AppColors.primary)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(10),
                                  boxShadow: _selectedTab == 0
                                      ? [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(
                                              0.05,
                                            ),
                                            blurRadius: 4,
                                          ),
                                        ]
                                      : null,
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  "Community Feed",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: _selectedTab == 0
                                        ? (Theme.of(context).brightness ==
                                                  Brightness.light
                                              ? Colors.white
                                              : Colors.white)
                                        : Colors.grey.shade600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _selectedTab = 1),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: _selectedTab == 1
                                      ? (Theme.of(context).brightness ==
                                                Brightness.light
                                            ? AppColors.primary
                                            : AppColors.primary)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(10),
                                  boxShadow: _selectedTab == 1
                                      ? [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(
                                              0.05,
                                            ),
                                            blurRadius: 4,
                                          ),
                                        ]
                                      : null,
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  "Help Requests",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: _selectedTab == 1
                                        ? (Theme.of(context).brightness ==
                                                  Brightness.light
                                              ? Colors.white
                                              : Colors.white)
                                        : Colors.grey.shade600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Content Stream
            if (_selectedTab == 0)
              // FEED VIEW
              postsAsync.when(
                data: (posts) {
                  if (posts.isEmpty) {
                    return SliverToBoxAdapter(
                      child: _EmptyState(
                        imageAsset: "assets/images/onboarding1.png",
                        icon: Iconsax.document_text,
                        message: "No posts yet. Be the first!",
                        onAction: () => context.push('/create-post'),
                      ),
                    );
                  }
                  return SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        return PostCard(post: posts[index])
                            .animate()
                            .fadeIn(delay: Duration(milliseconds: 100 * index))
                            .slideY(begin: 0.1, end: 0);
                      }, childCount: posts.length),
                    ),
                  );
                },
                loading: () => const SliverToBoxAdapter(
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (err, stack) =>
                    SliverToBoxAdapter(child: Text("Error: $err")),
              )
            else
              // HELP REQUESTS VIEW (Friends Only)
              StreamBuilder(
                stream: friendIdsAsync,
                builder: (context, snapshot) {
                  // While loading friends, show loading
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const SliverToBoxAdapter(
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  final friendIds = snapshot.data ?? [];

                  return helpRequestsAsync.when(
                    data: (requests) {
                      // FILTER: Show only if author is Me or Friend
                      final filteredRequests = requests.where((req) {
                        final isMe = req.authorId == currentUserId;
                        final isFriend = friendIds.contains(req.authorId);
                        return isMe || isFriend;
                      }).toList();

                      if (filteredRequests.isEmpty) {
                        return SliverToBoxAdapter(
                          child: _EmptyState(
                            imageAsset: "assets/images/onboarding2.png",
                            icon: Iconsax.heart,
                            message: "No help requests from friends yet.",
                            subMessage: "Requests are only visible to friends.",
                            onAction: () => context.push('/create-request'),
                            actionLabel: "Ask for Help",
                          ),
                        );
                      }

                      return SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate((
                            context,
                            index,
                          ) {
                            final req = filteredRequests[index];
                            return HelpRequestCard(request: req);
                          }, childCount: filteredRequests.length),
                        ),
                      );
                    },
                    loading: () => const SliverToBoxAdapter(
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    error: (err, _) =>
                        SliverToBoxAdapter(child: Text("Error: $err")),
                  );
                },
              ),

            const SliverGap(80), // Bottom padding
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String? imageAsset;
  final String message;
  final String? subMessage;
  final VoidCallback onAction;
  final String actionLabel;

  const _EmptyState({
    required this.icon,
    this.imageAsset,
    required this.message,
    this.subMessage,
    required this.onAction,
    this.actionLabel = "Create Post",
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          if (imageAsset != null)
            Container(
              height: 120,
              width: 120,
              margin: const EdgeInsets.only(bottom: 24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                image: DecorationImage(
                  image: AssetImage(imageAsset!),
                  fit: BoxFit.cover,
                ),
              ),
            )
          else
            Icon(icon, size: 60, color: Colors.grey.shade300),
          const Gap(16),
          Text(
            message,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (subMessage != null) ...[
            const Gap(4),
            Text(
              subMessage!,
              style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
          const Gap(16),
          TextButton(onPressed: onAction, child: Text(actionLabel)),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 140,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.4),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
          gradient: LinearGradient(
            colors: [color, color.withOpacity(0.8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

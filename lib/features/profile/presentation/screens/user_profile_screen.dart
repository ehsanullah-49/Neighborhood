import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/providers/service_providers.dart';
import '../../../../core/services/user_service.dart';
import '../../../community/presentation/widgets/post_card.dart';
import '../../../messaging/providers/messaging_providers.dart';
import '../../../community/services/friend_service.dart';
import '../../../help_requests/services/help_request_service.dart';

// Define a local or duplicate provider until we refactor to a shared location
final friendStatusStreamProviderLocal = StreamProvider.family
    .autoDispose<String, String>((ref, targetUid) {
      return ref.watch(friendServiceProvider).checkFriendStatus(targetUid);
    });

final friendsDetailsStreamProviderLocal = StreamProvider.family
    .autoDispose<List<Map<String, dynamic>>, String>((ref, uid) {
      return ref.watch(friendServiceProvider).getFriendsDetailsStream(uid);
    });

class UserProfileScreen extends ConsumerStatefulWidget {
  final String userId;

  const UserProfileScreen({super.key, required this.userId});

  @override
  ConsumerState<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends ConsumerState<UserProfileScreen>
    with SingleTickerProviderStateMixin {
  UserModel? _user;
  bool _isLoading = true;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadUser();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadUser() async {
    final userService = ref.read(userServiceProvider);
    final user = await userService.getUserById(widget.userId);
    if (mounted) {
      setState(() {
        _user = user;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final userPostsAsync = ref.watch(userPostsStreamProvider(widget.userId));
    final userRequestsAsync = ref.watch(
      userHelpRequestsStreamProvider(widget.userId),
    );
    final userHelpedAsync = ref.watch(
      userHelpedRequestsStreamProvider(widget.userId),
    );
    final currentUserAsync = ref.watch(currentUserStreamProvider);
    final isOwnProfile = currentUserAsync.value?.uid == widget.userId;

    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text("Profile")),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Profile")),
        body: const Center(child: Text("User not found")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_user!.name),
        actions: [
          if (!isOwnProfile)
            IconButton(
              icon: const Icon(Iconsax.messages_1),
              onPressed: () async {
                final currentUser = ref.read(currentUserStreamProvider).value;
                if (currentUser == null) return;

                final repo = ref.read(messagingRepositoryProvider);
                final chatId = await repo.createChat(
                  currentUser.uid,
                  widget.userId,
                );

                if (context.mounted) {
                  context.push(
                    '/chat',
                    extra: {
                      'chatId': chatId,
                      'otherUserId': widget.userId,
                      'otherUserName': _user?.name,
                      'otherUserImage': _user?.profileImage,
                    },
                  );
                }
              },
            ),
          if (isOwnProfile)
            IconButton(
              icon: const Icon(Iconsax.edit),
              onPressed: () => context.push('/edit-profile'),
            ),
        ],
      ),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Avatar
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.primary, width: 2),
                    ),
                    child: CircleAvatar(
                      radius: 50,
                      backgroundImage: _user!.profileImage != null
                          ? NetworkImage(_user!.profileImage!)
                          : null,
                      backgroundColor: AppColors.primary.withOpacity(0.1),
                      child: _user!.profileImage == null
                          ? const Icon(
                              Iconsax.user,
                              size: 40,
                              color: AppColors.primary,
                            )
                          : null,
                    ),
                  ).animate().scale(),
                  const Gap(16),
                  // Name
                  Text(
                    _user!.name,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ).animate().fadeIn(),
                  // Location
                  if (_user!.location != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Iconsax.location,
                            size: 16,
                            color: Colors.grey.shade600,
                          ),
                          const Gap(4),
                          Text(
                            _user!.location!.name,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                    ),

                  const Gap(16),

                  // Friends Section
                  Consumer(
                    builder: (context, ref, _) {
                      final friendsAsync = ref.watch(
                        friendsDetailsStreamProviderLocal(widget.userId),
                      );
                      return friendsAsync.when(
                        data: (friends) {
                          if (friends.isEmpty) return const SizedBox.shrink();
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4.0,
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "Friends (${friends.length})",
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Gap(8),
                              SizedBox(
                                height: 90,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: friends.length,
                                  separatorBuilder: (context, index) =>
                                      const Gap(12),
                                  itemBuilder: (context, index) {
                                    final friend = friends[index];
                                    return GestureDetector(
                                      onTap: () => context.push(
                                        '/user-profile/${friend['uid']}',
                                      ),
                                      child: Column(
                                        children: [
                                          CircleAvatar(
                                            radius: 28,
                                            backgroundImage:
                                                friend['avatar'] != null
                                                ? NetworkImage(friend['avatar'])
                                                : null,
                                            child: friend['avatar'] == null
                                                ? const Icon(Iconsax.user)
                                                : null,
                                          ),
                                          const Gap(4),
                                          SizedBox(
                                            width: 60,
                                            child: Text(
                                              friend['name'],
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 12,
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const Gap(16),
                            ],
                          );
                        },
                        loading: () => const SizedBox.shrink(),
                        error: (_, __) => const SizedBox.shrink(),
                      );
                    },
                  ),

                  // Friend Request / Status Action Buttons
                  if (!isOwnProfile)
                    Consumer(
                      builder: (context, ref, child) {
                        final statusAsync = ref.watch(
                          friendStatusStreamProviderLocal(widget.userId),
                        );

                        return statusAsync.when(
                          data: (status) {
                            if (status == 'friends') {
                              return Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  PopupMenuButton<String>(
                                    onSelected: (value) async {
                                      if (value == 'unfriend') {
                                        await ref
                                            .read(friendServiceProvider)
                                            .unfriend(widget.userId);
                                      }
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        border: Border.all(color: Colors.green),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(
                                            Iconsax.tick_circle,
                                            size: 16,
                                            color: Colors.green,
                                          ),
                                          const Gap(6),
                                          Text(
                                            "Friends",
                                            style: TextStyle(
                                              color: Colors.green.shade700,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const Icon(
                                            Iconsax.arrow_down_1,
                                            color: Colors.green,
                                          ),
                                        ],
                                      ),
                                    ),
                                    itemBuilder: (context) => [
                                      const PopupMenuItem(
                                        value: 'unfriend',
                                        child: Row(
                                          children: [
                                            Icon(
                                              Iconsax.user_minus,
                                              color: Colors.red,
                                            ),
                                            Gap(8),
                                            Text(
                                              "Unfriend",
                                              style: TextStyle(
                                                color: Colors.red,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),

                                  const Gap(12),
                                  ElevatedButton.icon(
                                    onPressed: () async {
                                      final currentUser = ref
                                          .read(currentUserStreamProvider)
                                          .value;
                                      if (currentUser == null) return;
                                      final repo = ref.read(
                                        messagingRepositoryProvider,
                                      );
                                      final chatId = await repo.createChat(
                                        currentUser.uid,
                                        widget.userId,
                                      );
                                      if (context.mounted) {
                                        context.push(
                                          '/chat',
                                          extra: {
                                            'chatId': chatId,
                                            'otherUserId': widget.userId,
                                            'otherUserName': _user?.name,
                                            'otherUserImage':
                                                _user?.profileImage,
                                          },
                                        );
                                      }
                                    },
                                    icon: const Icon(
                                      Iconsax.messages_1,
                                      size: 18,
                                    ),
                                    label: const Text("Message"),
                                    style: ElevatedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 10,
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            } else if (status == 'pending_received') {
                              return Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  ElevatedButton(
                                    onPressed: () async {
                                      await ref
                                          .read(friendServiceProvider)
                                          .acceptFriendRequest(
                                            widget.userId,
                                            _user!.name,
                                          );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                      foregroundColor: Colors.white,
                                    ),
                                    child: const Text("Accept Request"),
                                  ),
                                  const Gap(12),
                                  OutlinedButton(
                                    onPressed: () async {
                                      await ref
                                          .read(friendServiceProvider)
                                          .rejectFriendRequest(widget.userId);
                                    },
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.red,
                                    ),
                                    child: const Text("Reject"),
                                  ),
                                ],
                              );
                            } else if (status == 'pending_sent') {
                              return OutlinedButton.icon(
                                onPressed: null,
                                icon: const Icon(Iconsax.timer_1),
                                label: const Text("Request Sent"),
                              );
                            } else {
                              return ElevatedButton.icon(
                                onPressed: () async {
                                  await ref
                                      .read(friendServiceProvider)
                                      .sendFriendRequest(widget.userId);
                                },
                                icon: const Icon(Iconsax.user_add),
                                label: const Text("Add Friend"),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                ),
                              );
                            }
                          },
                          loading: () => const SizedBox.shrink(),
                          error: (_, __) => const SizedBox.shrink(),
                        );
                      },
                    ),

                  const Gap(24),

                  // Stats
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      userPostsAsync.when(
                        data: (posts) => _StatItem(
                          label: "Posts",
                          value: posts.length.toString(),
                        ),
                        loading: () =>
                            const _StatItem(label: "Posts", value: "-"),
                        error: (_, __) =>
                            const _StatItem(label: "Posts", value: "0"),
                      ),
                      userRequestsAsync.when(
                        data: (requests) => _StatItem(
                          label: "Requests",
                          value: requests.length.toString(),
                        ),
                        loading: () =>
                            const _StatItem(label: "Requests", value: "-"),
                        error: (_, __) =>
                            const _StatItem(label: "Requests", value: "0"),
                      ),
                      userHelpedAsync.when(
                        data: (helped) => _StatItem(
                          label: "Helped",
                          value: helped.length.toString(),
                        ),
                        loading: () =>
                            const _StatItem(label: "Helped", value: "-"),
                        error: (_, __) =>
                            const _StatItem(label: "Helped", value: "0"),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // Tab Bar
          SliverPersistentHeader(
            pinned: true,
            delegate: _SliverAppBarDelegate(
              TabBar(
                controller: _tabController,
                indicatorColor: AppColors.primary,
                labelColor: AppColors.primary,
                unselectedLabelColor: Colors.grey,
                tabs: const [
                  Tab(
                    text: "Posts",
                    icon: Icon(Iconsax.document_text, size: 20),
                  ),
                  Tab(text: "Requests", icon: Icon(Iconsax.heart, size: 20)),
                  Tab(text: "Helped", icon: Icon(Iconsax.people, size: 20)),
                ],
              ),
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabController,
          children: [
            // Posts Tab
            _PostsTab(userPostsAsync: userPostsAsync),
            // Help Requests Tab
            _HelpRequestsTab(
              userRequestsAsync: userRequestsAsync,
              isOwnProfile: isOwnProfile,
            ),
            // Helped Tab
            _HelpedTab(userHelpedAsync: userHelpedAsync),
          ],
        ),
      ),
    );
  }
}

class _PostsTab extends StatelessWidget {
  final AsyncValue<List<dynamic>> userPostsAsync;

  const _PostsTab({required this.userPostsAsync});

  @override
  Widget build(BuildContext context) {
    return userPostsAsync.when(
      data: (posts) {
        if (posts.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Iconsax.document_text,
                  size: 48,
                  color: Colors.grey.shade300,
                ),
                const Gap(12),
                Text(
                  "No posts yet",
                  style: TextStyle(
                    color: Theme.of(context).brightness == Brightness.light
                        ? Colors.grey.shade50
                        : Colors.white.withOpacity(0.05),
                  ),
                ),
              ],
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: posts.length,
          itemBuilder: (context, index) {
            return PostCard(post: posts[index])
                .animate()
                .fadeIn(delay: Duration(milliseconds: 100 * index))
                .slideY(begin: 0.1, end: 0);
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text("Error: $err")),
    );
  }
}

class _HelpRequestsTab extends ConsumerWidget {
  final AsyncValue<List<HelpRequestModel>> userRequestsAsync;
  final bool isOwnProfile;

  const _HelpRequestsTab({
    required this.userRequestsAsync,
    required this.isOwnProfile,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return userRequestsAsync.when(
      data: (requests) {
        if (requests.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Iconsax.heart, size: 48, color: Colors.grey.shade300),
                const Gap(12),
                Text(
                  "No help requests yet",
                  style: TextStyle(
                    color: Theme.of(context).brightness == Brightness.light
                        ? Colors.grey.shade50
                        : Colors.white.withOpacity(0.05),
                  ),
                ),
              ],
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          itemCount: requests.length,
          itemBuilder: (context, index) {
            final request = requests[index];
            return _HelpRequestCard(
                  request: request,
                  isOwnProfile: isOwnProfile,
                )
                .animate()
                .fadeIn(delay: Duration(milliseconds: 100 * index))
                .slideY(begin: 0.1, end: 0);
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text("Error: $err")),
    );
  }
}

class _HelpRequestCard extends ConsumerWidget {
  final HelpRequestModel request;
  final bool isOwnProfile;

  const _HelpRequestCard({required this.request, required this.isOwnProfile});

  void _showRequestOptions(BuildContext context, WidgetRef ref) {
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
            if (isOwnProfile) ...[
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
                title: const Text(
                  'Delete Request',
                  style: TextStyle(color: Colors.red),
                ),
                onTap: () async {
                  Navigator.pop(context);
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Delete Help Request'),
                      content: const Text(
                        'Are you sure you want to delete this request?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text(
                            'Delete',
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true) {
                    try {
                      await ref
                          .read(helpRequestServiceProvider)
                          .deleteRequest(request.id);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Help request deleted')),
                        );
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(SnackBar(content: Text('Error: $e')));
                      }
                    }
                  }
                },
              ),
            ],
            const Gap(8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  request.category,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
              Row(
                children: [
                  Text(
                    timeago.format(
                      DateTime.fromMillisecondsSinceEpoch(request.timestamp),
                    ),
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).brightness == Brightness.light
                          ? Colors.grey.shade50
                          : Colors.white.withOpacity(0.05),
                    ),
                  ),
                  if (isOwnProfile) ...[
                    const Gap(8),
                    GestureDetector(
                      onTap: () => _showRequestOptions(context, ref),
                      child: const Icon(
                        Iconsax.more,
                        size: 20,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
          const Gap(12),
          Text(
            request.title,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const Gap(8),
          Text(
            request.description,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: Colors.grey.shade700),
          ),
          const Gap(12),
          Row(
            children: [
              Icon(
                Iconsax.location,
                size: 16,
                color: Theme.of(context).brightness == Brightness.light
                    ? Colors.grey.shade50
                    : Colors.white.withOpacity(0.05),
              ),
              const Gap(4),
              Expanded(
                child: Text(
                  request.location,
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).brightness == Brightness.light
                        ? Colors.grey.shade50
                        : Colors.white.withOpacity(0.05),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: request.status == 'open'
                      ? Colors.green.shade50
                      : request.status == 'in_progress'
                      ? Colors.orange.shade50
                      : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  request.status == 'open'
                      ? 'Open'
                      : request.status == 'in_progress'
                      ? 'In Progress'
                      : 'Completed',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: request.status == 'open'
                        ? Colors.green.shade700
                        : request.status == 'in_progress'
                        ? Colors.orange.shade700
                        : Colors.grey.shade600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;

  const _StatItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
      ],
    );
  }
}

class _HelpedTab extends StatelessWidget {
  final AsyncValue<List<HelpRequestModel>> userHelpedAsync;

  const _HelpedTab({required this.userHelpedAsync});

  @override
  Widget build(BuildContext context) {
    return userHelpedAsync.when(
      data: (requests) {
        if (requests.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Iconsax.people, size: 48, color: Colors.grey.shade300),
                const Gap(12),
                Text(
                  "No help completed yet",
                  style: TextStyle(
                    color: Theme.of(context).brightness == Brightness.light
                        ? Colors.grey.shade50
                        : Colors.white.withOpacity(0.05),
                  ),
                ),
                const Gap(4),
                Text(
                  "Help your neighbors and it will show here!",
                  style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
                ),
              ],
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          itemCount: requests.length,
          itemBuilder: (context, index) {
            final request = requests[index];
            return _CompletedHelpCard(request: request)
                .animate()
                .fadeIn(delay: Duration(milliseconds: 100 * index))
                .slideY(begin: 0.1, end: 0);
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text("Error: $err")),
    );
  }
}

class _CompletedHelpCard extends StatelessWidget {
  final HelpRequestModel request;

  const _CompletedHelpCard({required this.request});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.green.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Iconsax.tick_circle,
                      size: 14,
                      color: Colors.green.shade700,
                    ),
                    const Gap(4),
                    Text(
                      "Helped",
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.green.shade700,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  request.category,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const Gap(12),
          Text(
            request.title,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const Gap(4),
          Text(
            request.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: Colors.grey.shade600),
          ),
          const Gap(12),
          Row(
            children: [
              CircleAvatar(
                radius: 12,
                backgroundImage: request.authorAvatar != null
                    ? NetworkImage(request.authorAvatar!)
                    : null,
                child: request.authorAvatar == null
                    ? const Icon(Iconsax.user, size: 12)
                    : null,
              ),
              const Gap(8),
              Text(
                "Helped ${request.authorName}",
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
              const Spacer(),
              Text(
                timeago.format(
                  DateTime.fromMillisecondsSinceEpoch(request.timestamp),
                ),
                style: TextStyle(
                  fontSize: 11,
                  color: Theme.of(context).brightness == Brightness.light
                      ? Colors.grey.shade50
                      : Colors.white.withOpacity(0.05),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar _tabBar;

  _SliverAppBarDelegate(this._tabBar);

  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(color: Colors.white, child: _tabBar);
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}

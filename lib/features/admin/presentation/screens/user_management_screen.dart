import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';
import '../../../../core/providers/service_providers.dart';
import '../../../../core/services/user_service.dart';

class UserManagementScreen extends ConsumerStatefulWidget {
  const UserManagementScreen({super.key});

  @override
  ConsumerState<UserManagementScreen> createState() =>
      _UserManagementScreenState();
}

class _UserManagementScreenState extends ConsumerState<UserManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("User Management"),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: "Active Users"),
            Tab(text: "Deleted Users"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildActiveUsersList(), _buildDeletedUsersList()],
      ),
    );
  }

  Widget _buildActiveUsersList() {
    final usersStream = ref.watch(adminServiceProvider).getAllUsersStream();

    return StreamBuilder<List<UserModel>>(
      stream: usersStream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final users = snapshot.data!.where((user) => !user.isDeleted).toList();

        if (users.isEmpty) {
          return const Center(child: Text("No active users found"));
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: users.length,
          separatorBuilder: (context, index) => const Divider(),
          itemBuilder: (context, index) {
            final user = users[index];
            return _UserListTile(
              user: user,
              isDeleted: false,
              onDelete: () => _confirmSoftDelete(context, ref, user),
              onTap: () => _showUserDetails(context, user),
            );
          },
        );
      },
    );
  }

  Widget _buildDeletedUsersList() {
    final deletedUsersStream = ref
        .watch(adminServiceProvider)
        .getDeletedUsersStream();

    return StreamBuilder<List<UserModel>>(
      stream: deletedUsersStream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final users = snapshot.data!;

        if (users.isEmpty) {
          return const Center(child: Text("No deleted users found"));
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: users.length,
          separatorBuilder: (context, index) => const Divider(),
          itemBuilder: (context, index) {
            final user = users[index];
            return _UserListTile(
              user: user,
              isDeleted: true,
              onDelete: null, // Cannot delete already deleted users
              onTap: () => _showUserDetails(context, user),
            );
          },
        );
      },
    );
  }

  void _confirmSoftDelete(BuildContext context, WidgetRef ref, UserModel user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete User"),
        content: Text(
          "Are you sure you want to delete ${user.name}? "
          "This will mark their account and all content as deleted, "
          "but they won't be able to log in anymore.",
        ),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              await ref.read(adminServiceProvider).softDeleteUser(user.uid);
              if (context.mounted) {
                context.pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("User deleted successfully"),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showUserDetails(BuildContext context, UserModel user) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (_, scrollController) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: _UserDetailsSheet(user: user, scrollController: scrollController),
        ),
      ),
    );
  }
}

class _UserListTile extends StatelessWidget {
  final UserModel user;
  final bool isDeleted;
  final VoidCallback? onDelete;
  final VoidCallback onTap;

  const _UserListTile({
    required this.user,
    required this.isDeleted,
    this.onDelete,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Stack(
        children: [
          CircleAvatar(
            backgroundImage: user.profileImage != null
                ? NetworkImage(user.profileImage!)
                : null,
            child: user.profileImage == null ? const Icon(Iconsax.user) : null,
          ),
          if (isDeleted)
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: 20,
                height: 20,
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Iconsax.forbidden_2, color: Colors.white, size: 12),
              ),
            ),
        ],
      ),
      title: Text(
        user.name,
        style: TextStyle(
          decoration: isDeleted ? TextDecoration.lineThrough : null,
          color: isDeleted ? Colors.grey : null,
        ),
      ),
      subtitle: Text(
        user.email,
        style: TextStyle(color: isDeleted ? Colors.grey : null),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (user.isAdmin)
            Chip(
              label: const Text("Admin"),
              padding: EdgeInsets.zero,
              backgroundColor: isDeleted ? Colors.grey : null,
            ),
          if (isDeleted)
            Chip(
              label: const Text("Deleted"),
              backgroundColor: Colors.red.withOpacity(0.1),
              labelStyle: const TextStyle(color: Colors.red),
            ),
          if (onDelete != null)
            IconButton(
              icon: const Icon(Iconsax.trash, color: Colors.red),
              onPressed: onDelete,
            ),
        ],
      ),
      onTap: onTap,
    );
  }
}

class _UserDetailsSheet extends StatelessWidget {
  final UserModel user;
  final ScrollController scrollController;

  const _UserDetailsSheet({required this.user, required this.scrollController});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundImage: user.profileImage != null
                    ? NetworkImage(user.profileImage!)
                    : null,
                child: user.profileImage == null
                    ? const Icon(Iconsax.user, size: 30)
                    : null,
              ),
              const Gap(16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.name,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(user.email),
                    if (user.isDeleted)
                      const Chip(
                        label: Text("Deleted User"),
                        backgroundColor: Colors.red,
                        labelStyle: TextStyle(color: Colors.white),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const Gap(20),
          const Divider(),
          const Gap(20),
          Expanded(
            child: ListView(
              controller: scrollController,
              children: [
                _DetailItem(title: "User ID", value: user.uid),
                _DetailItem(title: "Email", value: user.email),
                _DetailItem(
                  title: "Phone",
                  value: user.phoneNumber ?? "Not provided",
                ),
                _DetailItem(
                  title: "Admin Status",
                  value: user.isAdmin ? "Yes" : "No",
                ),
                _DetailItem(
                  title: "Account Status",
                  value: user.isDeleted ? "Deleted" : "Active",
                ),
                if (user.isDeleted)
                  _DetailItem(
                    title: "Deleted At",
                    value: user.deletedAt != null
                        ? DateTime.fromMillisecondsSinceEpoch(
                            user.deletedAt!,
                          ).toString()
                        : "Unknown",
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailItem extends StatelessWidget {
  final String title;
  final String value;

  const _DetailItem({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const Gap(4),
          Text(value, style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }
}

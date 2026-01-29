import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/providers/service_providers.dart';
import '../../../../core/services/user_service.dart';

class AdminActiveUsersScreen extends ConsumerStatefulWidget {
  const AdminActiveUsersScreen({super.key});

  @override
  ConsumerState<AdminActiveUsersScreen> createState() =>
      _AdminActiveUsersScreenState();
}

class _AdminActiveUsersScreenState
    extends ConsumerState<AdminActiveUsersScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final usersStream = ref.watch(adminServiceProvider).getAllUsersStream();
    const primaryColor = Color(0xFF1E3A8A);
    const bgColor = Color(0xF9FAFBFF);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          "Active Users",
          style: TextStyle(
            color: Color(0xFF111827),
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          _buildSearchBar(context),
          Expanded(
            child: StreamBuilder<List<UserModel>>(
              stream: usersStream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: primaryColor),
                  );
                }

                var users = snapshot.data ?? [];
                if (_searchQuery.isNotEmpty) {
                  users = users
                      .where(
                        (u) =>
                            u.name.toLowerCase().contains(
                              _searchQuery.toLowerCase(),
                            ) ||
                            u.email.toLowerCase().contains(
                              _searchQuery.toLowerCase(),
                            ),
                      )
                      .toList();
                }

                if (users.isEmpty) {
                  return _buildEmptyState();
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    final user = users[index];
                    return _UserCard(
                      user: user,
                      onTap: () => context.push('/user-profile/${user.uid}'),
                      onBan: () => _confirmBan(context, ref, user),
                      onDelete: () => _confirmDelete(context, ref, user),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      color: Colors.white,
      child: TextField(
        controller: _searchController,
        onChanged: (value) => setState(() => _searchQuery = value),
        decoration: InputDecoration(
          hintText: 'Search users by name or email...',
          prefixIcon: const Icon(Iconsax.search_normal, size: 20),
          filled: true,
          fillColor: const Color(0xFFF3F4F6),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Iconsax.user_search, size: 64, color: Colors.grey[300]),
          const Gap(16),
          Text(
            _searchQuery.isEmpty
                ? "No users found"
                : "No results for '$_searchQuery'",
            style: TextStyle(color: Colors.grey[500], fontSize: 16),
          ),
        ],
      ),
    );
  }

  void _confirmBan(BuildContext context, WidgetRef ref, UserModel user) {
    if (user.isAdmin) return;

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
                  Text(
                    "Are you sure you want to ban ${user.name}? They will not be able to log in.",
                  ),
                  const Gap(16),
                  TextField(
                    controller: reasonController,
                    decoration: const InputDecoration(
                      labelText: 'Reason for ban',
                      hintText: 'e.g. Inappropriate behavior',
                    ),
                  ),
                ],
              ),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              if (user.isBanned) {
                await ref.read(adminServiceProvider).unbanUser(user.uid);
              } else {
                await ref
                    .read(adminServiceProvider)
                    .banUser(user.uid, reasonController.text);
              }
              if (context.mounted) context.pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: user.isBanned ? Colors.green : Colors.red,
              foregroundColor: Colors.white,
            ),
            child: Text(user.isBanned ? "Unban" : "Ban"),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, UserModel user) {
    if (user.isAdmin) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Permanent Delete"),
        content: Text(
          "Are you sure you want to PERMANENTLY delete ${user.name} and all their data? This action cannot be undone.",
        ),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              await ref.read(adminServiceProvider).deleteUserDeep(user.uid);
              if (context.mounted) context.pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  final UserModel user;
  final VoidCallback onTap;
  final VoidCallback onBan;
  final VoidCallback onDelete;

  const _UserCard({
    required this.user,
    required this.onTap,
    required this.onBan,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final joinDate = DateFormat('MMM dd, yyyy').format(
      DateTime.fromMillisecondsSinceEpoch(0), // Default if no join date
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: const Color(0xFFF3F4F6),
                  backgroundImage: user.profileImage != null
                      ? NetworkImage(user.profileImage!)
                      : null,
                  child: user.profileImage == null
                      ? const Icon(Iconsax.user, color: Color(0xFF9CA3AF))
                      : null,
                ),
                const Gap(16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            user.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          if (user.isAdmin) ...[
                            const Gap(8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1E3A8A).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                "Admin",
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Color(0xFF1E3A8A),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      Text(
                        user.email,
                        style: TextStyle(color: Colors.grey[600], fontSize: 13),
                      ),
                      const Gap(4),
                      Row(
                        children: [
                          _StatusBadge(isBanned: user.isBanned),
                          const Gap(8),
                          Text(
                            joinDate,
                            style: TextStyle(
                              color: Colors.grey[400],
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (!user.isAdmin) ...[
                  IconButton(
                    icon: Icon(
                      user.isBanned ? Iconsax.user_tick : Icons.block,
                      color: user.isBanned
                          ? Colors.green
                          : const Color(0xFF6B7280),
                      size: 20,
                    ),
                    onPressed: onBan,
                  ),
                  IconButton(
                    icon: const Icon(
                      Iconsax.trash,
                      color: Color(0xFFEF4444),
                      size: 20,
                    ),
                    onPressed: onDelete,
                  ),
                ],
              ],
            ),
          ),
        ),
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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: isBanned
            ? const Color(0xFFEF4444).withOpacity(0.1)
            : const Color(0xFF22C55E).withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isBanned ? "Banned" : "Active",
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: isBanned ? const Color(0xFFEF4444) : const Color(0xFF22C55E),
        ),
      ),
    );
  }
}

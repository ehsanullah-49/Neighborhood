import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/providers/service_providers.dart';
import '../../../community/presentation/widgets/neighbor_item.dart';
import '../../../community/presentation/widgets/post_card.dart';
import '../../../help_requests/presentation/widgets/help_request_card.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Initialize with current provider value if any
    _searchController.text = ref.read(searchQueryProvider);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(searchQueryProvider);
    final resultsAsync = ref.watch(searchResultsProvider);

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Column(
          children: [
            // Search Bar Header
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Iconsax.arrow_left_2),
                    onPressed: () => context.pop(),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 40,
                      minHeight: 40,
                    ),
                  ),
                  const Gap(8),
                  Expanded(
                    child: Container(
                      height: 50,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: Row(
                        children: [
                          const Gap(16),
                          const Icon(Iconsax.search_normal, color: Colors.grey, size: 20),
                          const Gap(10),
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              autofocus: true,
                              decoration: const InputDecoration(
                                hintText: "Search neighbors, posts, help...",
                                border: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                errorBorder: InputBorder.none,
                                disabledBorder: InputBorder.none,
                                filled: true,
                                fillColor: Colors.transparent,
                                isCollapsed: true,
                              ),
                              onChanged: (value) {
                                ref.read(searchQueryProvider.notifier).state =
                                    value;
                              },
                              onTapOutside: (_) =>
                                  FocusScope.of(context).unfocus(),
                            ),
                          ),
                          if (query.isNotEmpty)
                            IconButton(
                              icon: const Icon(
                                Iconsax.close_circle,
                                size: 20,
                                color: Colors.grey,
                              ),
                              onPressed: () {
                                _searchController.clear();
                                ref.read(searchQueryProvider.notifier).state =
                                    '';
                              },
                            ),
                          const Gap(8),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Results or Suggestions
            Expanded(
              child: query.isEmpty
                  ? _buildDefaultSuggestions()
                  : resultsAsync.when(
                      data: (results) => _buildSearchResults(results),
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (err, _) => Center(child: Text("Error: $err")),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchResults(Map<String, List<dynamic>> results) {
    final users = results['users'] ?? [];
    final posts = results['posts'] ?? [];
    final requests = results['requests'] ?? [];

    if (users.isEmpty && posts.isEmpty && requests.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Iconsax.search_status, size: 64, color: Theme.of(context).disabledColor.withOpacity(0.3)),
            const Gap(16),
            Text(
              "No results found for \"${ref.read(searchQueryProvider)}\"",
              style: TextStyle(
                color: Theme.of(context).textTheme.titleMedium?.color,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Gap(4),
            Text(
              "Try searching for something else",
              style: TextStyle(color: Theme.of(context).hintColor),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      children: [
        if (users.isNotEmpty) ...[
          _buildSectionHeader("Neighbors"),
          ...users.map((u) => NeighborItem(user: u)),
          const Gap(16),
        ],
        if (requests.isNotEmpty) ...[
          _buildSectionHeader("Help Requests"),
          ...requests.map((r) => HelpRequestCard(request: r)),
          const Gap(16),
        ],
        if (posts.isNotEmpty) ...[
          _buildSectionHeader("Posts"),
          ...posts.map((p) => PostCard(post: p)),
          const Gap(16),
        ],
        const Gap(40), // Bottom padding
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 16,
          color: AppColors.primary,
        ),
      ),
    );
  }

  Widget _buildDefaultSuggestions() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(spacing: 10, runSpacing: 10).animate().fadeIn(delay: 200.ms),
          const Gap(32),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final IconData icon;

  const _CategoryChip({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(icon, size: 18, color: AppColors.primary),
      label: Text(label),
      backgroundColor: AppColors.primary.withOpacity(0.05),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      onPressed: () {
        // In a real app, this would set the search query
      },
    );
  }
}

class _RecentSearchItem extends StatelessWidget {
  final String text;

  const _RecentSearchItem({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: SizedBox(
        height: 40,
        child: Row(
          children: [
            const Icon(Iconsax.clock, size: 20, color: Colors.grey),
            const Gap(16),
            Expanded(
              child: Text(
                text,
                style: Theme.of(context).textTheme.bodyLarge,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Icon(Iconsax.close_circle, size: 18, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}

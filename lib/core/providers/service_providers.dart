import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:neighborhood_app/core/services/location_service.dart';
import 'package:neighborhood_app/core/services/user_service.dart';
import 'package:neighborhood_app/core/services/notification_service.dart';
import 'package:neighborhood_app/features/community/services/comment_service.dart';
import 'package:neighborhood_app/features/community/services/friend_service.dart';
import 'package:neighborhood_app/features/community/services/post_service.dart';
import '../../features/help_requests/services/help_request_service.dart';

import 'package:neighborhood_app/features/admin/services/admin_service.dart';

final locationServiceProvider = Provider((ref) => LocationService());
final userServiceProvider = Provider((ref) => UserService());
final postServiceProvider = Provider((ref) => PostService());
final friendServiceProvider = Provider((ref) => FriendService());
final commentServiceProvider = Provider((ref) => CommentService());
final helpRequestServiceProvider = Provider((ref) => HelpRequestService());
final notificationServiceProvider = Provider((ref) => NotificationService());
final adminServiceProvider = Provider((ref) => AdminService());

/// Provider for current Firebase Auth user - this updates immediately on auth state changes
final firebaseAuthUserProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});

/// Stream of the current logged‐in user's profile data
/// This properly responds to auth state changes by watching the auth provider
final currentUserStreamProvider = StreamProvider<UserModel?>((ref) {
  final authUser = ref.watch(firebaseAuthUserProvider);

  return authUser.when(
    data: (user) {
      if (user == null) return Stream.value(null);
      return ref.read(userServiceProvider).getUserStream(user.uid);
    },
    loading: () => Stream.value(null),
    error: (_, __) => Stream.value(null),
  );
});

/// Posts stream - watches auth to refresh on user change
final postsStreamProvider = StreamProvider<List<PostModel>>((ref) {
  // Watch auth to refresh posts when user changes (for isLikedByMe)
  ref.watch(firebaseAuthUserProvider);
  return ref.read(postServiceProvider).getPostsStream();
});

/// Help Requests Stream
final helpRequestsStreamProvider = StreamProvider<List<HelpRequestModel>>((
  ref,
) {
  ref.watch(firebaseAuthUserProvider);
  return ref.read(helpRequestServiceProvider).getHelpRequestsStream();
});

/// Help Requests by a specific user (family provider)
final userHelpRequestsStreamProvider =
    StreamProvider.family<List<HelpRequestModel>, String>((ref, userId) {
      ref.watch(firebaseAuthUserProvider);
      return ref
          .read(helpRequestServiceProvider)
          .getHelpRequestsStream()
          .map(
            (requests) => requests.where((r) => r.authorId == userId).toList(),
          );
    });

/// Help Requests where user is the helper (helped by this user)
final userHelpedRequestsStreamProvider =
    StreamProvider.family<List<HelpRequestModel>, String>((ref, userId) {
      ref.watch(firebaseAuthUserProvider);
      return ref
          .read(helpRequestServiceProvider)
          .getHelpRequestsStream()
          .map(
            (requests) => requests
                .where((r) => r.helperId == userId && r.status == 'completed')
                .toList(),
          );
    });

/// Stream of posts by a specific user (family provider)
final userPostsStreamProvider = StreamProvider.family<List<PostModel>, String>((
  ref,
  userId,
) {
  ref.watch(firebaseAuthUserProvider);
  return ref.read(postServiceProvider).getPostsByUserStream(userId);
});

/// Stream of comments for a specific post
final postCommentsStreamProvider =
    StreamProvider.family<List<CommentModel>, String>((ref, postId) {
      return ref.read(commentServiceProvider).getCommentsStream(postId);
    });

/// Stream of replies for a specific comment
final commentRepliesStreamProvider =
    StreamProvider.family<List<CommentModel>, String>((ref, parentCommentId) {
      return ref.read(commentServiceProvider).getRepliesStream(parentCommentId);
    });

/// Notifications stream for current user
final notificationsStreamProvider = StreamProvider<List<NotificationModel>>((
  ref,
) {
  ref.watch(firebaseAuthUserProvider);
  return ref.read(notificationServiceProvider).getNotificationsStream();
});

/// Unread notifications count
final unreadNotificationsCountProvider = StreamProvider<int>((ref) {
  ref.watch(firebaseAuthUserProvider);
  return ref.read(notificationServiceProvider).getUnreadCountStream();
});

/// Neighbors Stream
final allUsersStreamProvider = StreamProvider.autoDispose((ref) {
  return ref.watch(friendServiceProvider).getAllUsersStream();
});

/// Friend Requests Count
final friendRequestsCountProvider = StreamProvider.autoDispose((ref) {
  return ref
      .watch(friendServiceProvider)
      .getFriendRequestsStream()
      .map((l) => l.length);
});

/// Friend status family provider
final friendStatusStreamProvider = StreamProvider.family
    .autoDispose<String, String>((ref, targetUid) {
      return ref.watch(friendServiceProvider).checkFriendStatus(targetUid);
    });

/// Friend IDs Stream
final friendIdsStreamProvider = StreamProvider.family
    .autoDispose<List<String>, String>((ref, userId) {
      return ref.watch(friendServiceProvider).getFriendIdsStream(userId);
    });

/// Search Query Provider
final searchQueryProvider = StateProvider<String>((ref) => '');

/// Aggregated Search Results Provider
final searchResultsProvider = Provider<AsyncValue<Map<String, List<dynamic>>>>((
  ref,
) {
  final query = ref.watch(searchQueryProvider).trim().toLowerCase();

  if (query.isEmpty) {
    return const AsyncValue.data({'users': [], 'posts': [], 'requests': []});
  }

  final usersAsync = ref.watch(allUsersStreamProvider);
  final postsAsync = ref.watch(postsStreamProvider);
  final requestsAsync = ref.watch(helpRequestsStreamProvider);
  final currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';
  final friendIdsAsync = ref.watch(friendIdsStreamProvider(currentUserId));

  // Wait for all data to be ready
  if (usersAsync is AsyncLoading ||
      postsAsync is AsyncLoading ||
      requestsAsync is AsyncLoading ||
      friendIdsAsync is AsyncLoading) {
    return const AsyncValue.loading();
  }

  if (usersAsync is AsyncError)
    return AsyncValue.error(usersAsync.error!, usersAsync.stackTrace!);
  if (postsAsync is AsyncError)
    return AsyncValue.error(postsAsync.error!, postsAsync.stackTrace!);
  if (requestsAsync is AsyncError)
    return AsyncValue.error(requestsAsync.error!, requestsAsync.stackTrace!);
  if (friendIdsAsync is AsyncError)
    return AsyncValue.error(friendIdsAsync.error!, friendIdsAsync.stackTrace!);

  final allUsers = usersAsync.value ?? [];
  final allPosts = postsAsync.value ?? [];
  final allRequests = requestsAsync.value ?? [];
  final friendIds = friendIdsAsync.value ?? [];

  // Filter Users
  final filteredUsers = allUsers.where((u) {
    final name = (u['name'] as String).toLowerCase();
    final email = (u['email'] as String).toLowerCase();
    return name.contains(query) || email.contains(query);
  }).toList();

  // Filter Posts
  final filteredPosts = allPosts.where((p) {
    final content = p.content.toLowerCase();
    final author = p.authorName.toLowerCase();
    return content.contains(query) || author.contains(query);
  }).toList();

  // Filter Help Requests (Friend-only Privacy)
  final filteredRequests = allRequests.where((r) {
    final isMe = r.authorId == currentUserId;
    final isFriend = friendIds.contains(r.authorId);
    if (!isMe && !isFriend) return false;

    final title = r.title.toLowerCase();
    final desc = r.description.toLowerCase();
    final cat = r.category.toLowerCase();
    return title.contains(query) || desc.contains(query) || cat.contains(query);
  }).toList();

  return AsyncValue.data({
    'users': filteredUsers,
    'posts': filteredPosts,
    'requests': filteredRequests,
  });
});

/// Stream of user IDs who liked a specific post
final postLikerIdsStreamProvider =
    StreamProvider.family<List<String>, String>((ref, postId) {
      return ref.read(postServiceProvider).getPostLikerIdsStream(postId);
    });

/// Stream of full user details for likers of a specific post
final postLikersDetailsStreamProvider =
    StreamProvider.family<List<Map<String, dynamic>>, String>((ref, postId) {
      final likerIdsAsync = ref.watch(postLikerIdsStreamProvider(postId));
      final allUsersAsync = ref.watch(allUsersStreamProvider);
      final currentUserAsync = ref.watch(currentUserStreamProvider);

      if (likerIdsAsync is AsyncLoading || 
          allUsersAsync is AsyncLoading || 
          currentUserAsync is AsyncLoading) {
        return const Stream.empty();
      }

      final likerIds = likerIdsAsync.value ?? [];
      final allUsers = allUsersAsync.value ?? [];
      final currentUser = currentUserAsync.value;

      final List<Map<String, dynamic>> likersDetails = allUsers
          .where((u) => likerIds.contains(u['uid']))
          .toList();

      // Check if current user liked the post and add them manually
      if (currentUser != null && likerIds.contains(currentUser.uid)) {
        // Find if they are already in (shouldn't be, but safe check)
        final alreadyIn = likersDetails.any((u) => u['uid'] == currentUser.uid);
        if (!alreadyIn) {
          likersDetails.add({
            'uid': currentUser.uid,
            'name': currentUser.name,
            'email': currentUser.email,
            'avatar': currentUser.profileImage,
          });
        }
      }

      return Stream.value(likersDetails);
    });

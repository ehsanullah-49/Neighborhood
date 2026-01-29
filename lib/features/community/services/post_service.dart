import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/services/notification_service.dart';

class PostModel {
  final String id;
  final String authorId;
  final String authorName;
  final String? authorAvatar;
  final String content;
  final String? imageUrl;
  final int timestamp;
  final int likeCount;
  final int commentCount;
  final bool isLikedByMe;

  PostModel({
    required this.id,
    required this.authorId,
    required this.authorName,
    this.authorAvatar,
    required this.content,
    this.imageUrl,
    required this.timestamp,
    this.likeCount = 0,
    this.commentCount = 0,
    this.isLikedByMe = false,
  });

  factory PostModel.fromMap(String id, Map<dynamic, dynamic> map, String currentUserId) {
    final likes = map['likes'] as Map<dynamic, dynamic>? ?? {};
    // commentCount is stored directly on the post when comments are added
    final commentCount = map['commentCount'] as int? ?? 0;
    return PostModel(
      id: id,
      authorId: map['authorId'] ?? '',
      authorName: map['authorName'] ?? 'Neighbor',
      authorAvatar: map['authorAvatar'],
      content: map['content'] ?? '',
      imageUrl: map['imageUrl'],
      timestamp: map['timestamp'] ?? 0,
      likeCount: likes.length,
      commentCount: commentCount,
      isLikedByMe: likes.containsKey(currentUserId),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'authorId': authorId,
      'authorName': authorName,
      'authorAvatar': authorAvatar,
      'content': content,
      'imageUrl': imageUrl,
      'timestamp': ServerValue.timestamp,
    };
  }
}

class PostService {
  final DatabaseReference _db = FirebaseDatabase.instance.ref();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Stream of all posts
  Stream<List<PostModel>> getPostsStream() {
    return _db.child('posts').orderByChild('timestamp').onValue.map((event) {
      if (event.snapshot.value == null) return [];
      
      final currentUserId = _auth.currentUser?.uid ?? '';
      final Map<dynamic, dynamic> data = event.snapshot.value as Map;
      
      final List<PostModel> posts = [];
      data.forEach((key, value) {
        posts.add(PostModel.fromMap(key, value, currentUserId));
      });

      // Sort by newest first
      posts.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return posts;
    });
  }

  // Create a new post
  Future<void> createPost({required String content, String? imageUrl}) async {
    final user = _auth.currentUser;
    if (user == null) return;

    // Fetch user details for the post (denormalization for speed)
    final userSnapshot = await _db.child('users/${user.uid}').get();
    final userData = userSnapshot.value as Map?;
    
    final newPostRef = _db.child('posts').push();
    
    final post = PostModel(
      id: newPostRef.key!,
      authorId: user.uid,
      authorName: userData?['name'] ?? 'Neighbor',
      authorAvatar: null, // TODO: Add avatar support
      content: content,
      imageUrl: imageUrl,
      timestamp: 0, // ServerValue used in toJson
    );

    await newPostRef.set(post.toJson());

    // Notify friends about new post
    final friendsMap = userData?['friends'] as Map?;
    if (friendsMap != null) {
      final notificationService = NotificationService();
      final authorName = userData?['name'] ?? 'Someone';
      for (final friendId in friendsMap.keys) {
        await notificationService.createNotification(
          type: NotificationType.newPost,
          targetUserId: friendId,
          title: 'New Post',
          message: '$authorName shared a new post',
          relatedId: newPostRef.key!,
        );
      }
    }
  }

  // Toggle Like
  Future<void> toggleLike(String postId, bool currentLikeStatus) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final likeRef = _db.child('posts/$postId/likes/${user.uid}');
    
    if (currentLikeStatus) {
      await likeRef.remove();
    } else {
      await likeRef.set(true);

      // Send notification to post author (only when liking, not unliking)
      final postSnapshot = await _db.child('posts/$postId').get();
      if (postSnapshot.exists) {
        final postData = postSnapshot.value as Map;
        final authorId = postData['authorId'];
        if (authorId != null && authorId != user.uid) {
          await NotificationService().createNotification(
            type: NotificationType.postLiked,
            targetUserId: authorId,
            title: 'New Like',
            message: 'Someone liked your post',
            relatedId: postId,
          );
        }
      }
    }
  }

  /// Stream of posts by a specific user
  Stream<List<PostModel>> getPostsByUserStream(String userId) {
    return _db
        .child('posts')
        .orderByChild('authorId')
        .equalTo(userId)
        .onValue
        .map((event) {
      if (event.snapshot.value == null) return [];

      final currentUserId = _auth.currentUser?.uid ?? '';
      final Map<dynamic, dynamic> data = event.snapshot.value as Map;

      final List<PostModel> posts = [];
      data.forEach((key, value) {
        posts.add(PostModel.fromMap(key, value, currentUserId));
      });

      // Sort by newest first
      posts.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return posts;
    });
  }

  /// Get a single post by ID
  Future<PostModel?> getPostById(String postId) async {
    final snapshot = await _db.child('posts/$postId').get();
    if (!snapshot.exists) return null;

    final currentUserId = _auth.currentUser?.uid ?? '';
    final data = snapshot.value as Map;
    return PostModel.fromMap(postId, data, currentUserId);
  }

  /// Update a post (owner only)
  Future<void> updatePost({
    required String postId,
    required String newContent,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    // Verify ownership
    final postSnapshot = await _db.child('posts/$postId').get();
    if (!postSnapshot.exists) throw Exception('Post not found');

    final postData = postSnapshot.value as Map;
    if (postData['authorId'] != user.uid) {
      throw Exception('You can only edit your own posts');
    }

    await _db.child('posts/$postId').update({
      'content': newContent,
      'editedAt': ServerValue.timestamp,
    });
  }

  /// Delete a post (owner only)
  Future<void> deletePost(String postId) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    // Verify ownership
    final postSnapshot = await _db.child('posts/$postId').get();
    if (!postSnapshot.exists) throw Exception('Post not found');

    final postData = postSnapshot.value as Map;
    if (postData['authorId'] != user.uid) {
      throw Exception('You can only delete your own posts');
    }

    // Delete the post
    await _db.child('posts/$postId').remove();

    // Also delete all comments for this post
    final commentsSnapshot = await _db
        .child('comments')
        .orderByChild('postId')
        .equalTo(postId)
        .get();

    if (commentsSnapshot.exists) {
      final commentsData = commentsSnapshot.value as Map;
      for (final commentId in commentsData.keys) {
        await _db.child('comments/$commentId').remove();
      }
    }
  }

  /// Check if current user owns the post
  bool isOwner(String authorId) {
    return _auth.currentUser?.uid == authorId;
  }

  /// Stream of user IDs who liked a specific post
  Stream<List<String>> getPostLikerIdsStream(String postId) {
    return _db.child('posts/$postId/likes').onValue.map((event) {
      if (event.snapshot.value == null) return [];
      final data = event.snapshot.value as Map;
      return data.keys.cast<String>().toList();
    });
  }

  /// Update author name on all posts by user (for profile name change)
  Future<void> updateAuthorNameOnPosts(String userId, String newName) async {
    final snapshot = await _db
        .child('posts')
        .orderByChild('authorId')
        .equalTo(userId)
        .get();

    if (!snapshot.exists) return;

    final data = snapshot.value as Map;
    final updates = <String, dynamic>{};

    data.forEach((key, value) {
      updates['posts/$key/authorName'] = newName;
    });

    if (updates.isNotEmpty) {
      await _db.update(updates);
    }
  }
}

import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../../../core/services/notification_service.dart';

class CommentModel {
  final String id;
  final String postId;
  final String authorId;
  final String authorName;
  final String? authorAvatar;
  final String content;
  final int timestamp;
  final String? parentId; // For replies - null means top-level comment
  final int replyCount;

  CommentModel({
    required this.id,
    required this.postId,
    required this.authorId,
    required this.authorName,
    this.authorAvatar,
    required this.content,
    required this.timestamp,
    this.parentId,
    this.replyCount = 0,
  });

  factory CommentModel.fromMap(String id, Map<dynamic, dynamic> map) {
    final replies = map['replies'] as Map<dynamic, dynamic>? ?? {};
    return CommentModel(
      id: id,
      postId: map['postId'] ?? '',
      authorId: map['authorId'] ?? '',
      authorName: map['authorName'] ?? 'Neighbor',
      authorAvatar: map['authorAvatar'],
      content: map['content'] ?? '',
      timestamp: map['timestamp'] ?? 0,
      parentId: map['parentId'],
      replyCount: replies.length,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'postId': postId,
      'authorId': authorId,
      'authorName': authorName,
      'authorAvatar': authorAvatar,
      'content': content,
      'timestamp': ServerValue.timestamp,
      'parentId': parentId,
    };
  }
}

class CommentService {
  final DatabaseReference _db = FirebaseDatabase.instance.ref();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Stream of comments for a specific post (top-level comments only)
  Stream<List<CommentModel>> getCommentsStream(String postId) {
    return _db
        .child('comments')
        .orderByChild('postId')
        .equalTo(postId)
        .onValue
        .map((event) {
      if (event.snapshot.value == null) return [];

      final Map<dynamic, dynamic> data = event.snapshot.value as Map;
      final List<CommentModel> comments = [];

      data.forEach((key, value) {
        final comment = CommentModel.fromMap(key, value);
        // Only include top-level comments (no parentId)
        if (comment.parentId == null) {
          comments.add(comment);
        }
      });

      // Sort by newest first
      comments.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return comments;
    });
  }

  /// Stream of replies for a specific comment
  Stream<List<CommentModel>> getRepliesStream(String parentCommentId) {
    return _db
        .child('comments')
        .orderByChild('parentId')
        .equalTo(parentCommentId)
        .onValue
        .map((event) {
      if (event.snapshot.value == null) return [];

      final Map<dynamic, dynamic> data = event.snapshot.value as Map;
      final List<CommentModel> replies = [];

      data.forEach((key, value) {
        replies.add(CommentModel.fromMap(key, value));
      });

      // Sort by oldest first for replies
      replies.sort((a, b) => a.timestamp.compareTo(b.timestamp));
      return replies;
    });
  }

  /// Stream of comments by a specific user
  Stream<List<CommentModel>> getCommentsByUserStream(String userId) {
    return _db
        .child('comments')
        .orderByChild('authorId')
        .equalTo(userId)
        .onValue
        .map((event) {
      if (event.snapshot.value == null) return [];

      final Map<dynamic, dynamic> data = event.snapshot.value as Map;
      final List<CommentModel> comments = [];

      data.forEach((key, value) {
        comments.add(CommentModel.fromMap(key, value));
      });

      // Sort by newest first
      comments.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return comments;
    });
  }

  /// Add a new comment or reply
  Future<void> addComment({
    required String postId,
    required String content,
    String? parentId, // If provided, this is a reply
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    // Fetch user details for the comment
    final userSnapshot = await _db.child('users/${user.uid}').get();
    final userData = userSnapshot.value as Map?;

    final newCommentRef = _db.child('comments').push();

    final comment = CommentModel(
      id: newCommentRef.key!,
      postId: postId,
      authorId: user.uid,
      authorName: userData?['name'] ?? 'Neighbor',
      authorAvatar: userData?['profileImage'],
      content: content,
      timestamp: 0, // ServerValue used in toJson
      parentId: parentId,
    );

    await newCommentRef.set(comment.toJson());

    // Update comment count on post
    if (parentId == null) {
      // Only increment post comment count for top-level comments
      final postCommentsRef = _db.child('posts/$postId/commentCount');
      await postCommentsRef.set(ServerValue.increment(1));

      // Send notification to post author
      final postSnapshot = await _db.child('posts/$postId').get();
      if (postSnapshot.exists) {
        final postData = postSnapshot.value as Map;
        final authorId = postData['authorId'];
        if (authorId != null && authorId != user.uid) {
          await NotificationService().createNotification(
            type: NotificationType.postCommented,
            targetUserId: authorId,
            title: 'New Comment',
            message: '${userData?['name'] ?? 'Someone'} commented on your post',
            relatedId: postId,
          );
        }
      }
    } else {
      // This is a reply - notify the parent comment author
      final parentCommentSnapshot = await _db.child('comments/$parentId').get();
      if (parentCommentSnapshot.exists) {
        final parentData = parentCommentSnapshot.value as Map;
        final parentAuthorId = parentData['authorId'];
        if (parentAuthorId != null && parentAuthorId != user.uid) {
          await NotificationService().createNotification(
            type: NotificationType.commentReplied,
            targetUserId: parentAuthorId,
            title: 'New Reply',
            message: '${userData?['name'] ?? 'Someone'} replied to your comment',
            relatedId: postId,
          );
        }
      }
    }
  }

  /// Update a comment (owner only)
  Future<void> updateComment({
    required String commentId,
    required String newContent,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    // Verify ownership
    final commentSnapshot = await _db.child('comments/$commentId').get();
    if (!commentSnapshot.exists) throw Exception('Comment not found');

    final commentData = commentSnapshot.value as Map;
    if (commentData['authorId'] != user.uid) {
      throw Exception('You can only edit your own comments');
    }

    await _db.child('comments/$commentId').update({
      'content': newContent,
      'editedAt': ServerValue.timestamp,
    });
  }

  /// Delete a comment (owner only)
  Future<void> deleteComment({
    required String commentId,
    required String postId,
    bool isReply = false,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    // Verify ownership
    final commentSnapshot = await _db.child('comments/$commentId').get();
    if (!commentSnapshot.exists) throw Exception('Comment not found');

    final commentData = commentSnapshot.value as Map;
    if (commentData['authorId'] != user.uid) {
      throw Exception('You can only delete your own comments');
    }

    // Delete the comment
    await _db.child('comments/$commentId').remove();

    // Decrement comment count on post (only for top-level comments)
    if (!isReply) {
      final postCommentsRef = _db.child('posts/$postId/commentCount');
      await postCommentsRef.set(ServerValue.increment(-1));
    }

    // If this is a parent comment, also delete all replies
    if (!isReply) {
      final repliesSnapshot = await _db
          .child('comments')
          .orderByChild('parentId')
          .equalTo(commentId)
          .get();
      
      if (repliesSnapshot.exists) {
        final repliesData = repliesSnapshot.value as Map;
        for (final replyId in repliesData.keys) {
          await _db.child('comments/$replyId').remove();
        }
      }
    }
  }

  /// Check if current user owns the comment
  bool isOwner(String authorId) {
    return _auth.currentUser?.uid == authorId;
  }

  /// Update author name on all comments by user (for profile name change)
  /// This version fetches all comments and filters client-side to avoid index requirement
  Future<void> updateAuthorNameOnComments(String userId, String newName) async {
    debugPrint('Updating comments for user: $userId with new name: $newName');
    
    try {
      // Fetch ALL comments (no orderByChild to avoid index requirement)
      final snapshot = await _db.child('comments').get();

      if (!snapshot.exists) {
        debugPrint('No comments exist in database');
        return;
      }

      final data = snapshot.value as Map;
      final updates = <String, dynamic>{};

      // Filter client-side for comments by this user
      data.forEach((key, value) {
        if (value is Map && value['authorId'] == userId) {
          updates['comments/$key/authorName'] = newName;
        }
      });

      debugPrint('Found ${updates.length} comments to update for user $userId');

      if (updates.isNotEmpty) {
        await _db.update(updates);
        debugPrint('Successfully updated ${updates.length} comment author names');
      }
    } catch (e) {
      debugPrint('Error updating comment author names: $e');
      rethrow;
    }
  }
}


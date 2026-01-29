import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Notification types
class NotificationType {
  static const String friendRequest = 'friend_request';
  static const String friendAccepted = 'friend_accepted';
  static const String newPost = 'new_post';
  static const String newHelpRequest = 'new_help_request';
  static const String postLiked = 'post_liked';
  static const String postCommented = 'post_commented';
  static const String commentReplied = 'comment_replied';
  static const String helpOffered = 'help_offered';
  static const String helpCompleted = 'help_completed';
  static const String newMessage = 'new_message';
}

class NotificationModel {
  final String id;
  final String type;
  final String targetUserId; // Who receives the notification
  final String fromUserId;
  final String fromUserName;
  final String? fromUserAvatar;
  final String title;
  final String message;
  final String? relatedId; // postId, requestId, commentId, etc.
  final int timestamp;
  final bool isRead;

  NotificationModel({
    required this.id,
    required this.type,
    required this.targetUserId,
    required this.fromUserId,
    required this.fromUserName,
    this.fromUserAvatar,
    required this.title,
    required this.message,
    this.relatedId,
    required this.timestamp,
    this.isRead = false,
  });

  factory NotificationModel.fromMap(String id, Map<dynamic, dynamic> map) {
    return NotificationModel(
      id: id,
      type: map['type'] ?? '',
      targetUserId: map['targetUserId'] ?? '',
      fromUserId: map['fromUserId'] ?? '',
      fromUserName: map['fromUserName'] ?? 'Someone',
      fromUserAvatar: map['fromUserAvatar'],
      title: map['title'] ?? '',
      message: map['message'] ?? '',
      relatedId: map['relatedId'],
      timestamp: map['timestamp'] ?? 0,
      isRead: map['isRead'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'targetUserId': targetUserId,
      'fromUserId': fromUserId,
      'fromUserName': fromUserName,
      'fromUserAvatar': fromUserAvatar,
      'title': title,
      'message': message,
      'relatedId': relatedId,
      'timestamp': ServerValue.timestamp,
      'isRead': isRead,
    };
  }
}

class NotificationService {
  final DatabaseReference _db = FirebaseDatabase.instance.ref();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Get notifications stream for current user
  Stream<List<NotificationModel>> getNotificationsStream() {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return Stream.value([]);

    return _db
        .child('notifications')
        .orderByChild('targetUserId')
        .equalTo(userId)
        .onValue
        .map((event) {
      if (event.snapshot.value == null) return [];

      final Map<dynamic, dynamic> data = event.snapshot.value as Map;
      final List<NotificationModel> notifications = [];

      data.forEach((key, value) {
        notifications.add(NotificationModel.fromMap(key, value));
      });

      // Sort by newest first
      notifications.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return notifications;
    });
  }

  /// Get unread count stream
  Stream<int> getUnreadCountStream() {
    return getNotificationsStream().map(
      (notifications) => notifications.where((n) => !n.isRead).length,
    );
  }

  /// Create a notification
  Future<void> createNotification({
    required String type,
    required String targetUserId,
    required String title,
    required String message,
    String? relatedId,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return;

    // Don't notify yourself
    if (targetUserId == user.uid) return;

    // Fetch sender's user details
    final userSnapshot = await _db.child('users/${user.uid}').get();
    final userData = userSnapshot.value as Map?;

    final newRef = _db.child('notifications').push();

    final notification = NotificationModel(
      id: newRef.key!,
      type: type,
      targetUserId: targetUserId,
      fromUserId: user.uid,
      fromUserName: userData?['name'] ?? 'Someone',
      fromUserAvatar: userData?['profileImage'],
      title: title,
      message: message,
      relatedId: relatedId,
      timestamp: 0, // ServerValue used in toJson
    );

    await newRef.set(notification.toJson());
  }

  /// Mark a notification as read
  Future<void> markAsRead(String notificationId) async {
    await _db.child('notifications/$notificationId').update({'isRead': true});
  }

  /// Mark all notifications as read for current user
  Future<void> markAllAsRead() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    final snapshot = await _db
        .child('notifications')
        .orderByChild('targetUserId')
        .equalTo(userId)
        .get();

    if (snapshot.exists) {
      final data = snapshot.value as Map;
      for (final key in data.keys) {
        if (data[key]['isRead'] == false) {
          await _db.child('notifications/$key').update({'isRead': true});
        }
      }
    }
  }

  /// Delete a notification
  Future<void> deleteNotification(String notificationId) async {
    await _db.child('notifications/$notificationId').remove();
  }

  /// Clear all notifications for current user
  Future<void> clearAllNotifications() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    final snapshot = await _db
        .child('notifications')
        .orderByChild('targetUserId')
        .equalTo(userId)
        .get();

    if (snapshot.exists) {
      final data = snapshot.value as Map;
      for (final key in data.keys) {
        await _db.child('notifications/$key').remove();
      }
    }
  }
}

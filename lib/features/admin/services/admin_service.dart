import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/report_model.dart';
import '../../../core/services/user_service.dart';

class AdminService {
  final DatabaseReference _db = FirebaseDatabase.instance.ref();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Get summary of stats for the admin dashboard
  Stream<Map<String, int>> getAdminStatsStream() {
    return _db.onValue.map((event) {
      if (event.snapshot.value == null) return {};
      final data = event.snapshot.value as Map;

      final usersMap = (data['users'] as Map?) ?? {};
      int bannedCount = 0;
      usersMap.forEach((key, value) {
        if (value is Map && value['isBanned'] == true) {
          bannedCount++;
        }
      });

      return {
        'users': usersMap.length,
        'posts': (data['posts'] as Map?)?.length ?? 0,
        'reports': (data['reports'] as Map?)?.length ?? 0,
        'banned': bannedCount,
      };
    });
  }

  /// Ban user
  Future<void> banUser(String uid, String reason) async {
    await _db.child('users/$uid').update({
      'isBanned': true,
      'banReason': reason,
    });
    await logAdminAction('ban_user', 'Banned user $uid for: $reason');
  }

  /// Unban user
  Future<void> unbanUser(String uid) async {
    await _db.child('users/$uid').update({
      'isBanned': false,
      'banReason': null,
    });
    await logAdminAction('unban_user', 'Unbanned user $uid');
  }

  /// Deep delete user (Permanent removal)
  Future<void> deleteUserDeep(String uid) async {
    // 1. Delete all user posts and their related content
    final postsSnapshot = await _db
        .child('posts')
        .orderByChild('authorId')
        .equalTo(uid)
        .get();
    if (postsSnapshot.exists) {
      final posts = postsSnapshot.value as Map;
      for (final postId in posts.keys) {
        await deletePostDeep(postId.toString());
      }
    }

    // 2. Delete all user comments
    final commentsSnapshot = await _db
        .child('comments')
        .orderByChild('authorId')
        .equalTo(uid)
        .get();
    if (commentsSnapshot.exists) {
      final comments = commentsSnapshot.value as Map;
      for (final commentId in comments.keys) {
        await _db.child('comments/$commentId').remove();
      }
    }

    // 3. Delete all reports by this user
    final reportsBySnapshot = await _db
        .child('reports')
        .orderByChild('reporterId')
        .equalTo(uid)
        .get();
    if (reportsBySnapshot.exists) {
      final reports = reportsBySnapshot.value as Map;
      for (final reportId in reports.keys) {
        await _db.child('reports/$reportId').remove();
      }
    }

    // 4. Delete the user record
    await _db.child('users/$uid').remove();

    await logAdminAction('delete_user', 'Permanently deleted user $uid');
  }

  /// Deep delete post (Permanent removal)
  Future<void> deletePostDeep(String postId) async {
    // 1. Delete all comments for this post
    final commentsSnapshot = await _db
        .child('comments')
        .orderByChild('postId')
        .equalTo(postId)
        .get();
    if (commentsSnapshot.exists) {
      final comments = commentsSnapshot.value as Map;
      for (final commentId in comments.keys) {
        await _db.child('comments/$commentId').remove();
      }
    }

    // 2. Delete all reports for this post
    final reportsSnapshot = await _db
        .child('reports')
        .orderByChild('contentId')
        .equalTo(postId)
        .get();
    if (reportsSnapshot.exists) {
      final reports = reportsSnapshot.value as Map;
      for (final reportId in reports.keys) {
        await _db.child('reports/$reportId').remove();
      }
    }

    // 3. Delete the post itself
    await _db.child('posts/$postId').remove();

    await logAdminAction('delete_post', 'Permanently deleted post $postId');
  }

  /// Delete individual comment
  Future<void> deleteComment(String commentId) async {
    // Also delete reports related to this comment
    final reportsSnapshot = await _db
        .child('reports')
        .orderByChild('contentId')
        .equalTo(commentId)
        .get();
    if (reportsSnapshot.exists) {
      final reports = reportsSnapshot.value as Map;
      for (final reportId in reports.keys) {
        await _db.child('reports/$reportId').remove();
      }
    }

    await _db.child('comments/$commentId').remove();
    await logAdminAction(
      'delete_comment',
      'Permanently deleted comment $commentId',
    );
  }

  /// Delete content based on type (Routes to deep deletion methods)
  Future<void> deleteContent(String contentId, String contentType) async {
    switch (contentType.toLowerCase()) {
      case 'post':
        await deletePostDeep(contentId);
        break;
      case 'comment':
        await deleteComment(contentId);
        break;
      case 'user':
        await deleteUserDeep(contentId);
        break;
      default:
        // Try generic removal if type is unknown but ID exists
        await _db.child('${contentType}s/$contentId').remove();
        await logAdminAction(
          'delete_unknown_content',
          'Deleted unknown content type: $contentType, ID: $contentId',
        );
    }
  }

  /// Soft delete user (Marks as deleted but keeps record)
  Future<void> softDeleteUser(String uid) async {
    await _db.child('users/$uid').update({
      'isDeleted': true,
      'deletedAt': ServerValue.timestamp,
      'deletedBy': _auth.currentUser?.uid ?? 'admin',
    });
    await logAdminAction('soft_delete_user', 'Soft deleted user $uid');
  }

  /// Get deleted users stream
  Stream<List<UserModel>> getDeletedUsersStream() {
    return _db.child('users').onValue.map((event) {
      if (event.snapshot.value == null) return [];
      final data = event.snapshot.value as Map;
      final List<UserModel> users = [];
      data.forEach((key, value) {
        if (value is Map) {
          final user = UserModel.fromMap(value);
          if (user.isDeleted) {
            users.add(user);
          }
        }
      });
      return users;
    });
  }

  /// Log admin action
  Future<void> logAdminAction(String action, String details) async {
    final adminUid = _auth.currentUser?.uid ?? 'unknown';
    await _db.child('admin_logs').push().set({
      'adminUid': adminUid,
      'action': action,
      'details': details,
      'timestamp': ServerValue.timestamp,
    });
  }

  /// Update Admin Password
  Future<void> updateAdminPassword(String newPassword) async {
    final user = _auth.currentUser;
    if (user != null) {
      await user.updatePassword(newPassword);
      await logAdminAction('change_password', 'Admin changed password');
    } else {
      throw Exception('No admin user logged in');
    }
  }

  /// Update user verification status
  Future<void> updateUserVerification(String uid, bool isVerified) async {
    await _db.child('users/$uid').update({'isVerified': isVerified});
    await logAdminAction(
      'verify_user',
      'Updated verification for $uid to $isVerified',
    );
  }

  /// Resolve a report
  Future<void> resolveReport(String reportId, String status) async {
    await _db.child('reports/$reportId').update({'status': status});
    await logAdminAction(
      'resolve_report',
      'Resolved report $reportId with status $status',
    );
  }

  /// Get all users stream
  Stream<List<UserModel>> getAllUsersStream() {
    return _db.child('users').onValue.map((event) {
      if (event.snapshot.value == null) return [];
      final data = event.snapshot.value as Map;
      final List<UserModel> users = [];
      data.forEach((key, value) {
        if (value is Map) {
          users.add(UserModel.fromMap(value));
        }
      });
      return users;
    });
  }

  /// Get unverified users stream
  Stream<List<UserModel>> getUnverifiedUsersStream() {
    return getAllUsersStream().map(
      (users) => users.where((u) => u.isAdmin != true).toList(),
    );
  }

  /// Get reports stream
  Stream<List<ReportModel>> getReportsStream() {
    return _db.child('reports').onValue.map((event) {
      if (event.snapshot.value == null) return [];
      final data = event.snapshot.value as Map;
      final List<ReportModel> reports = [];
      data.forEach((key, value) {
        reports.add(ReportModel.fromMap(key, value as Map));
      });
      reports.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return reports;
    });
  }

  /// Create a report
  Future<void> createReport({
    required String contentId,
    required String contentType,
    required String reason,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final userSnapshot = await _db.child('users/${user.uid}').get();
    final userData = userSnapshot.value as Map?;

    final newReportRef = _db.child('reports').push();
    final report = ReportModel(
      id: newReportRef.key!,
      contentId: contentId,
      contentType: contentType,
      reason: reason,
      reporterId: user.uid,
      reporterName: userData?['name'] ?? 'Neighbor',
      timestamp: DateTime.now().millisecondsSinceEpoch,
    );

    await newReportRef.set(report.toJson());
  }
}

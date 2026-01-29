import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/services/notification_service.dart';

class HelpRequestModel {
  final String id;
  final String authorId;
  final String authorName;
  final String? authorAvatar;
  final String title;
  final String description;
  final String category;
  final String location;
  final int timestamp;
  final String status; // 'open', 'in_progress', 'completed'
  final String? helperId;

  HelpRequestModel({
    required this.id,
    required this.authorId,
    required this.authorName,
    this.authorAvatar,
    required this.title,
    required this.description,
    required this.category,
    required this.location,
    required this.timestamp,
    this.status = 'open',
    this.helperId,
  });

  factory HelpRequestModel.fromMap(String id, Map<dynamic, dynamic> map) {
    return HelpRequestModel(
      id: id,
      authorId: map['authorId'] ?? '',
      authorName: map['authorName'] ?? 'Neighbor',
      authorAvatar: map['authorAvatar'],
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      category: map['category'] ?? 'General',
      location: map['location'] ?? '',
      timestamp: map['timestamp'] ?? 0,
      status: map['status'] ?? 'open',
      helperId: map['helperId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'authorId': authorId,
      'authorName': authorName,
      'authorAvatar': authorAvatar,
      'title': title,
      'description': description,
      'category': category,
      'location': location,
      'timestamp': ServerValue.timestamp,
      'status': status,
      'helperId': helperId,
    };
  }
}

class HelpRequestService {
  final DatabaseReference _db = FirebaseDatabase.instance.ref();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Stream of all requests (Filtering will happen in UI based on friends)
  Stream<List<HelpRequestModel>> getHelpRequestsStream() {
    return _db.child('help_requests').orderByChild('timestamp').onValue.map((event) {
      if (event.snapshot.value == null) return [];
      
      final Map<dynamic, dynamic> data = event.snapshot.value as Map;
      final List<HelpRequestModel> requests = [];
      
      data.forEach((key, value) {
        requests.add(HelpRequestModel.fromMap(key, value));
      });

      // Sort by newest first
      requests.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return requests;
    });
  }

  // Create a new request
  Future<void> createRequest({
    required String title,
    required String description,
    required String category,
    required String location,
    String? imageUrl, // For future use
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    // Fetch user details
    final userSnapshot = await _db.child('users/${user.uid}').get();
    final userData = userSnapshot.value as Map?;

    final newRef = _db.child('help_requests').push();

    final request = HelpRequestModel(
      id: newRef.key!,
      authorId: user.uid,
      authorName: userData?['name'] ?? 'Neighbor',
      authorAvatar: userData?['profileImage'],
      title: title,
      description: description,
      category: category,
      location: location,
      timestamp: 0, // ServerValue used in toJson
    );

    await newRef.set(request.toJson());

    // Notify friends about new help request
    final friendsMap = userData?['friends'] as Map?;
    if (friendsMap != null) {
      final notificationService = NotificationService();
      final authorName = userData?['name'] ?? 'Someone';
      for (final friendId in friendsMap.keys) {
        await notificationService.createNotification(
          type: NotificationType.newHelpRequest,
          targetUserId: friendId,
          title: 'Help Needed',
          message: '$authorName needs help with $category',
          relatedId: newRef.key!,
        );
      }
    }
  }

  /// Get a single help request by ID
  Future<HelpRequestModel?> getRequestById(String requestId) async {
    final snapshot = await _db.child('help_requests/$requestId').get();
    if (!snapshot.exists) return null;

    final data = snapshot.value as Map;
    return HelpRequestModel.fromMap(requestId, data);
  }

  /// Update a help request (owner only)
  Future<void> updateRequest({
    required String requestId,
    required String title,
    required String description,
    required String category,
    required String location,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    // Verify ownership
    final requestSnapshot = await _db.child('help_requests/$requestId').get();
    if (!requestSnapshot.exists) throw Exception('Help request not found');

    final requestData = requestSnapshot.value as Map;
    if (requestData['authorId'] != user.uid) {
      throw Exception('You can only edit your own help requests');
    }

    await _db.child('help_requests/$requestId').update({
      'title': title,
      'description': description,
      'category': category,
      'location': location,
      'editedAt': ServerValue.timestamp,
    });
  }

  /// Delete a help request (owner only)
  Future<void> deleteRequest(String requestId) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    // Verify ownership
    final requestSnapshot = await _db.child('help_requests/$requestId').get();
    if (!requestSnapshot.exists) throw Exception('Help request not found');

    final requestData = requestSnapshot.value as Map;
    if (requestData['authorId'] != user.uid) {
      throw Exception('You can only delete your own help requests');
    }

    // Delete the help request
    await _db.child('help_requests/$requestId').remove();
  }

  /// Check if current user owns the request
  bool isOwner(String authorId) {
    return _auth.currentUser?.uid == authorId;
  }

  /// Offer to help on a request (sets current user as helper)
  Future<void> offerHelp(String requestId) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    final requestSnapshot = await _db.child('help_requests/$requestId').get();
    if (!requestSnapshot.exists) throw Exception('Help request not found');

    final requestData = requestSnapshot.value as Map;
    
    // Can't help on own request
    if (requestData['authorId'] == user.uid) {
      throw Exception('You cannot help on your own request');
    }

    // Can't help if already has a helper
    if (requestData['status'] != 'open') {
      throw Exception('This request already has a helper');
    }

    await _db.child('help_requests/$requestId').update({
      'helperId': user.uid,
      'status': 'in_progress',
    });

    // Notify request author that someone offered to help
    final authorId = requestData['authorId'];
    if (authorId != null) {
      await NotificationService().createNotification(
        type: NotificationType.helpOffered,
        targetUserId: authorId,
        title: 'Help Offered!',
        message: 'Someone offered to help with your request',
        relatedId: requestId,
      );
    }
  }

  /// Mark a help request as completed (owner only)
  Future<void> markCompleted(String requestId) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    final requestSnapshot = await _db.child('help_requests/$requestId').get();
    if (!requestSnapshot.exists) throw Exception('Help request not found');

    final requestData = requestSnapshot.value as Map;
    
    // Only owner can mark as complete
    if (requestData['authorId'] != user.uid) {
      throw Exception('Only the request owner can mark it as complete');
    }

    // Must be in progress to complete
    if (requestData['status'] != 'in_progress') {
      throw Exception('Request must be in progress to mark as complete');
    }

    await _db.child('help_requests/$requestId').update({
      'status': 'completed',
      'completedAt': ServerValue.timestamp,
    });

    // Notify helper that the request was marked complete
    final helperId = requestData['helperId'];
    if (helperId != null) {
      await NotificationService().createNotification(
        type: NotificationType.helpCompleted,
        targetUserId: helperId,
        title: 'Help Completed!',
        message: 'Your help was marked as complete. Thank you!',
        relatedId: requestId,
      );
    }
  }

  /// Cancel help offer (owner or helper can cancel)
  Future<void> cancelHelp(String requestId) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    final requestSnapshot = await _db.child('help_requests/$requestId').get();
    if (!requestSnapshot.exists) throw Exception('Help request not found');

    final requestData = requestSnapshot.value as Map;
    
    // Only owner or current helper can cancel
    final isOwner = requestData['authorId'] == user.uid;
    final isHelper = requestData['helperId'] == user.uid;
    
    if (!isOwner && !isHelper) {
      throw Exception('Only the owner or helper can cancel');
    }

    await _db.child('help_requests/$requestId').update({
      'helperId': null,
      'status': 'open',
    });
  }
}


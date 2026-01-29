import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/services/notification_service.dart';

class FriendRequest {
  final String uid;
  final String name;
  final String? avatar;
  final int timestamp;

  FriendRequest({
    required this.uid,
    required this.name,
    this.avatar,
    required this.timestamp,
  });

  factory FriendRequest.fromMap(String key, Map<dynamic, dynamic> map) {
    // Safely parse timestamp
    final timestampVal = map['timestamp'];
    int timestamp = 0;
    if (timestampVal is int) {
      timestamp = timestampVal;
    } else if (timestampVal is double) {
      timestamp = timestampVal.toInt();
    } else if (timestampVal is String) {
      timestamp = int.tryParse(timestampVal) ?? 0;
    }

    return FriendRequest(
      uid: key,
      name: map['name'] ?? 'Neighbor',
      avatar: map['avatar'],
      timestamp: timestamp,
    );
  }
}

class FriendService {
  final DatabaseReference _db = FirebaseDatabase.instance.ref();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Send a Friend Request
  Future<void> sendFriendRequest(String targetUid) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return;

    // Get current user info
    final userSnapshot = await _db.child('users/${currentUser.uid}').get();
    final userData = userSnapshot.value as Map?;
    if (userData == null) return;

    // Add to target's "friendRequests"
    await _db.child('users/$targetUid/friendRequests/${currentUser.uid}').set({
      'name': userData['name'],
      'avatar': userData['profileImage'],
      'timestamp': ServerValue.timestamp,
    });

    // Send notification
    await NotificationService().createNotification(
      type: NotificationType.friendRequest,
      targetUserId: targetUid,
      title: 'New Friend Request',
      message: '${userData['name'] ?? 'Someone'} wants to be your friend',
      relatedId: currentUser.uid,
    );
  }

  // Accept a Friend Request
  Future<void> acceptFriendRequest(String requesterUid, String requesterName) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return;

    // 1. Add requester to my friends
    await _db.child('users/${currentUser.uid}/friends/$requesterUid').set(true);

    // 2. Add me to requester's friends
    await _db.child('users/$requesterUid/friends/${currentUser.uid}').set(true);

    // 3. Remove the request
    await _db.child('users/${currentUser.uid}/friendRequests/$requesterUid').remove();

    // Get current user's name for notification
    final userSnapshot = await _db.child('users/${currentUser.uid}').get();
    final userData = userSnapshot.value as Map?;

    // Send notification to requester
    await NotificationService().createNotification(
      type: NotificationType.friendAccepted,
      targetUserId: requesterUid,
      title: 'Friend Request Accepted',
      message: '${userData?['name'] ?? 'Someone'} accepted your friend request!',
      relatedId: currentUser.uid,
    );
  }

  // Reject a Friend Request
  Future<void> rejectFriendRequest(String requesterUid) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return;

    await _db.child('users/${currentUser.uid}/friendRequests/$requesterUid').remove();
  }

  // Get stream of friend requests
  Stream<List<FriendRequest>> getFriendRequestsStream() {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return Stream.value([]);

    return _db.child('users/${currentUser.uid}/friendRequests').onValue.map((event) {
      if (event.snapshot.value == null) return [];
      
      final Map<dynamic, dynamic> data = event.snapshot.value as Map;
      final List<FriendRequest> requests = [];
      
      data.forEach((key, value) {
        requests.add(FriendRequest.fromMap(key, value as Map));
      });
      
      // Sort by timestamp descending
      requests.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return requests;
    });
  }

  // Check friendship status: 'none', 'pending_sent', 'pending_received', 'friends'
  Stream<String> checkFriendStatus(String targetUid) {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return Stream.value('none');
    
    // This is a bit complex as we need to listen to multiple paths. 
    // For simplicity/MVP, we can listen to "friends" path and "friendRequests" path.
    // Ideally we combine streams or use a dedicated method.
    
    return _db.child('users/${currentUser.uid}').onValue.map((event) {
       if (event.snapshot.value == null) return 'none';
       final data = event.snapshot.value as Map;
       
       final friends = data['friends'] as Map?;
       if (friends != null && friends.containsKey(targetUid)) {
         return 'friends';
       }
       
       final requests = data['friendRequests'] as Map?;
       if (requests != null && requests.containsKey(targetUid)) {
         return 'pending_received';
       }
       
       // We also need to know if I sent a request. 
       // We can't easily check target's data without querying it. 
       // For now, let's assume valid 'pending_received' and 'friends'.
       // 'pending_sent' requires querying the target's friendRequests.
       // We'll skip 'pending_sent' real-time stream optimization for this specific simpler stream 
       // and implement a specific check or separate stream if needed.
       return 'none'; 
    });
  }
  
  // Method to check if request is sent (One-time or separate stream)
  Stream<bool> isRequestSentStream(String targetUid) {
     return _db.child('users/$targetUid/friendRequests/${_auth.currentUser?.uid}').onValue.map((event) {
       return event.snapshot.exists;
     });
  }

  // Get list of all users excluding self
  Stream<List<Map<String, dynamic>>> getAllUsersStream() {
    final currentUid = _auth.currentUser?.uid;
    
    return _db.child('users').onValue.map((event) {
      if (event.snapshot.value == null) return [];
      
      final Map<dynamic, dynamic> data = event.snapshot.value as Map;
      final List<Map<String, dynamic>> users = [];
      final Set<String> seenUids = {};
      final Set<String> seenEmails = {};
      
      data.forEach((key, value) {
        if (value is Map && value['isDeleted'] != true) {
          final internalUid = value['uid']?.toString() ?? key.toString();
          final email = value['email']?.toString().toLowerCase();
          
          if (internalUid != currentUid) {
            bool isDuplicate = false;
            if (seenUids.contains(internalUid)) isDuplicate = true;
            if (email != null && email.isNotEmpty && seenEmails.contains(email)) {
              isDuplicate = true;
            }
            
            if (!isDuplicate) {
              seenUids.add(internalUid);
              if (email != null && email.isNotEmpty) {
                seenEmails.add(email);
              }
              
              users.add({
                'uid': internalUid,
                'name': value['name'] ?? 'Neighbor',
                'email': value['email'] ?? '',
                'avatar': value['profileImage'],
                'location': value['location'], // Pass location data
              });
            }
          }
        }
      });
      
      return users;
    });
  }

  // Unfriend a user
  Future<void> unfriend(String targetUid) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return;

    // Remove from my friends
    await _db.child('users/${currentUser.uid}/friends/$targetUid').remove();

    // Remove from target's friends
    await _db.child('users/$targetUid/friends/${currentUser.uid}').remove();
  }

  // Get full details of friends for a specific user
  Stream<List<Map<String, dynamic>>> getFriendsDetailsStream(String targetUid) {
    // This is a bit inefficient (N+1), but simple for Firebase Realtime DB without Cloud Functions
    // We listen to the friends list, then map key to user streams.
    
    return _db.child('users').onValue.map((event) {
        if (event.snapshot.value == null) return [];
        final allUsersMap = event.snapshot.value as Map<dynamic, dynamic>;
        
        final targetUserData = allUsersMap[targetUid];
        if (targetUserData == null || targetUserData['friends'] == null) return [];
        
        final friendsMap = targetUserData['friends'] as Map<dynamic, dynamic>;
        final List<Map<String, dynamic>> friendsList = [];
        
        friendsMap.forEach((key, _) {
           final userMap = allUsersMap[key];
           if (userMap != null) {
              friendsList.add({
                'uid': key,
                'name': userMap['name'] ?? 'Neighbor',
                'avatar': userMap['profileImage'],
              });
           }
        });
        
        return friendsList;
    });
  }

  Stream<List<String>> getFriendIdsStream(String targetUid) {
    return _db.child('users/$targetUid/friends').onValue.map((event) {
      if (event.snapshot.value == null) return [];
      final Map<dynamic, dynamic> data = event.snapshot.value as Map;
      return data.keys.cast<String>().toList();
    });
  }
}


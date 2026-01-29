import 'package:firebase_database/firebase_database.dart';
import 'package:neighborhood_app/features/messaging/data/models/messaging_models.dart';
import 'package:neighborhood_app/core/services/notification_service.dart';

class MessagingRepository {
  final FirebaseDatabase _db = FirebaseDatabase.instance;

  // Get user chats stream
  Stream<List<ChatModel>> getUserChats(String userId) {
    // In Realtime DB, we often store a list of chat IDs under users/userId/chats
    // But for simplicity in this MVP, we can query the 'chats' node where 'participants' contains userId.
    // However, Realtime DB query capabilities are limited. 
    // A better structure is:
    // /user_chats/{userId}/{chatId} = true
    // /chats/{chatId} = { ...chatData }
    
    // For now, let's assume we fetch all chats and filter client side or restructure if needed.
    // To make it scalable, we'll use "/user_chats/$userId" which contains chat keys.
    
    return _db.ref().child('user_chats/$userId').onValue.asyncMap((event) async {
      if (event.snapshot.value == null) return [];
      
      final Map<dynamic, dynamic> chatMap = event.snapshot.value as Map<dynamic, dynamic>;
      final List<ChatModel> chats = [];
      
      for (var chatId in chatMap.keys) {
        final chatSnapshot = await _db.ref().child('chats/$chatId').get();
        if (chatSnapshot.exists) {
          chats.add(ChatModel.fromSnapshot(chatSnapshot));
        }
      }
      
      // Sort by last message time
      chats.sort((a, b) => b.lastMessageTime.compareTo(a.lastMessageTime));
      return chats;
    });
  }

  // Get messages stream for a chat
  Stream<List<MessageModel>> getMessages(String chatId) {
    return _db.ref().child('messages/$chatId').orderByChild('timestamp').onValue.map((event) {
      if (event.snapshot.value == null) return [];
      
      final Map<dynamic, dynamic> messagesMap = event.snapshot.value as Map<dynamic, dynamic>;
      final List<MessageModel> messages = messagesMap.entries.map((e) {
         // Create a snapshot-like object or adjust model to accept map + key
         // Reusing fromSnapshot for consistency, creating a DataSnapshot mock is hard, 
         // so let's adjust the logic slightly or just Map it manually here.
         // Actually, let's use the provided model which expects Snapshot.
         // Wait, onValue gives a Snapshot of the whole list.
         // The children are the messages.
         return MessageModel(
           id: e.key,
           senderId: e.value['senderId'],
           text: e.value['text'],
           imageUrl: e.value['imageUrl'],
           timestamp: e.value['timestamp'],
           type: e.value['type'],
           status: e.value['status'] ?? 'sent',
         );
      }).toList();
      
      messages.sort((a, b) => a.timestamp.compareTo(b.timestamp)); // Oldest first
      return messages;
    });
  }

  // Send a message
  Future<void> sendMessage(String chatId, String senderId, String text, {String? imageUrl}) async {
    final messageRef = _db.ref().child('messages/$chatId').push();
    final timestamp = ServerValue.timestamp;
    
    final message = {
      'senderId': senderId,
      'text': text,
      'imageUrl': imageUrl,
      'timestamp': timestamp,
      'type': imageUrl != null ? 'image' : 'text',
      'status': 'sent',
    };

    await messageRef.set(message);

    // Update Chat metadata
    await _db.ref().child('chats/$chatId').update({
      'lastMessage': imageUrl != null ? '📷 Image' : text,
      'lastMessageTime': timestamp,
    });
    
    // Get chat participants and notify the other user
    final chatSnapshot = await _db.ref().child('chats/$chatId').get();
    if (chatSnapshot.exists) {
      final chatData = chatSnapshot.value as Map;
      final participants = chatData['participants'] as List?;
      if (participants != null) {
        for (final participantId in participants) {
          if (participantId != senderId) {
            // Get sender's name
            final senderSnapshot = await _db.ref().child('users/$senderId').get();
            final senderData = senderSnapshot.value as Map?;
            final senderName = senderData?['name'] ?? 'Someone';

            await NotificationService().createNotification(
              type: NotificationType.newMessage,
              targetUserId: participantId,
              title: 'New Message',
              message: '$senderName: ${imageUrl != null ? '📷 Image' : text}',
              relatedId: chatId,
            );
          }
        }
      }
    }
  }

  // Create or get existing chat
  Future<String> createChat(String currentUserId, String otherUserId) async {
    // Check if chat exists
    // We can store specific direct chat key at /direct_chats/{uid1_uid2} = chatId
    // Ensure sorted UIDs to always generate same key
    final List<String> ids = [currentUserId, otherUserId]..sort();
    final String key = "${ids[0]}_${ids[1]}";
    
    final directChatRef = _db.ref().child('direct_chats/$key');
    final snapshot = await directChatRef.get();
    
    if (snapshot.exists) {
      return snapshot.value as String;
    }
    
    // Create new chat
    final newChatRef = _db.ref().child('chats').push();
    final String chatId = newChatRef.key!;
    
    final chatData = {
      'participants': [currentUserId, otherUserId],
      'lastMessage': '',
      'lastMessageTime': ServerValue.timestamp,
      'unreadCounts': {
        currentUserId: 0,
        otherUserId: 0,
      },
      'isGroup': false,
    };
    
    await newChatRef.set(chatData);
    
    // Link users to chat
    await _db.ref().child('user_chats/$currentUserId/$chatId').set(true);
    await _db.ref().child('user_chats/$otherUserId/$chatId').set(true);
    
    // Store direct chat mapping
    await directChatRef.set(chatId);
    
    return chatId;
  }

  // Presence
  Future<void> setUserPresence(String userId, bool isOnline) async {
    final presenceRef = _db.ref().child('presence/$userId');
    if (isOnline) {
      await presenceRef.set({
        'status': 'online',
        'lastSeen': ServerValue.timestamp,
      });
      // Handle disconnect
      await presenceRef.onDisconnect().update({
        'status': 'offline',
        'lastSeen': ServerValue.timestamp,
      });
    } else {
      await presenceRef.update({
        'status': 'offline',
        'lastSeen': ServerValue.timestamp,
      });
    }
  }

  Stream<Map<String, dynamic>> getUserPresence(String userId) {
    return _db.ref().child('presence/$userId').onValue.map((event) {
      if (event.snapshot.value == null) return {'status': 'offline', 'lastSeen': 0};
      return Map<String, dynamic>.from(event.snapshot.value as Map);
    });
  }

  // Typing status
  Future<void> setTypingStatus(String chatId, String userId, bool isTyping) async {
    await _db.ref().child('chats/$chatId/typing/$userId').set(isTyping);
  }

  Stream<bool> getTypingStatus(String chatId, String otherUserId) {
    return _db.ref().child('chats/$chatId/typing/$otherUserId').onValue.map((event) {
       return event.snapshot.value == true;
    });
  }

  // Mark messages as seen
  Future<void> markMessagesAsSeen(String chatId, String currentUserId) async {
    final messagesRef = _db.ref().child('messages/$chatId');
    final snapshot = await messagesRef.get();
    
    if (snapshot.exists) {
      final messagesMap = snapshot.value as Map;
      final updates = <String, dynamic>{};
      
      messagesMap.forEach((key, value) {
        final messageData = Map<String, dynamic>.from(value as Map);
        if (messageData['senderId'] != currentUserId && messageData['status'] != 'seen') {
          updates['$key/status'] = 'seen';
        }
      });
      
      if (updates.isNotEmpty) {
        await messagesRef.update(updates);
      }

      // Also reset unread count for current user in chat metadata
      await _db.ref().child('chats/$chatId/unreadCounts/$currentUserId').set(0);
    }
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:neighborhood_app/features/messaging/data/repositories/messaging_repository.dart';
import 'package:neighborhood_app/features/messaging/data/models/messaging_models.dart';
import 'package:neighborhood_app/core/providers/service_providers.dart';

// Repository Provider
final messagingRepositoryProvider = Provider<MessagingRepository>((ref) {
  return MessagingRepository();
});

// Chats List Stream Provider
final userChatsStreamProvider = StreamProvider.autoDispose<List<ChatModel>>((ref) {
  final repository = ref.watch(messagingRepositoryProvider);
  final user = ref.watch(currentUserStreamProvider).value;
  
  if (user == null) {
    return Stream.value([]);
  }
  
  return repository.getUserChats(user.uid);
});

// Messages Stream Provider (Family)
final messagesStreamProvider = StreamProvider.family.autoDispose<List<MessageModel>, String>((ref, chatId) {
  final repository = ref.watch(messagingRepositoryProvider);
  return repository.getMessages(chatId);
});

// User Presence Stream Provider (Family)
final userPresenceStreamProvider = StreamProvider.family.autoDispose<Map<String, dynamic>, String>((ref, userId) {
  final repository = ref.watch(messagingRepositoryProvider);
  return repository.getUserPresence(userId);
});

// Typing Status Stream Provider (Family) - expects "chatId|otherUserId"
final typingStatusStreamProvider = StreamProvider.family.autoDispose<bool, String>((ref, args) {
  final parts = args.split('|');
  if (parts.length != 2) return Stream.value(false);
  
  final chatId = parts[0];
  final otherUserId = parts[1];
  
  final repository = ref.watch(messagingRepositoryProvider);
  return repository.getTypingStatus(chatId, otherUserId);
});

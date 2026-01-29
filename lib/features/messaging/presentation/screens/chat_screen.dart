import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/providers/service_providers.dart';
import '../../../messaging/providers/messaging_providers.dart';
import '../../../messaging/data/models/messaging_models.dart';

class ChatScreen extends ConsumerStatefulWidget {
  final String? chatId;
  final String? otherUserId;
  final String? otherUserName;
  final String? otherUserImage;

  const ChatScreen({
    super.key,
    this.chatId,
    this.otherUserId,
    this.otherUserName,
    this.otherUserImage,
  });

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isTyping = false;

  @override
  void initState() {
    super.initState();
    _messageController.addListener(_onTypingChanged);
  }

  @override
  void dispose() {
    // Reset typing status on exit
    if (widget.chatId != null && _isTyping) {
      final currentUser = ref.read(currentUserStreamProvider).value;
      if (currentUser != null) {
        ref
            .read(messagingRepositoryProvider)
            .setTypingStatus(widget.chatId!, currentUser.uid, false);
      }
    }
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onTypingChanged() {
    final text = _messageController.text;
    final isNowTyping = text.isNotEmpty;

    if (_isTyping != isNowTyping) {
      _isTyping = isNowTyping;
      final currentUser = ref.read(currentUserStreamProvider).value;
      if (currentUser != null && widget.chatId != null) {
        ref
            .read(messagingRepositoryProvider)
            .setTypingStatus(widget.chatId!, currentUser.uid, _isTyping);
      }
    }
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty || widget.chatId == null) return;

    final currentUser = ref.read(currentUserStreamProvider).value;
    if (currentUser == null) return;

    ref
        .read(messagingRepositoryProvider)
        .sendMessage(widget.chatId!, currentUser.uid, text);
    _messageController.clear();

    // Scroll to bottom
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _markAsSeen() {
    if (widget.chatId == null) return;
    final currentUser = ref.read(currentUserStreamProvider).value;
    if (currentUser == null) return;

    ref
        .read(messagingRepositoryProvider)
        .markMessagesAsSeen(widget.chatId!, currentUser.uid);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.chatId == null || widget.otherUserId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Error")),
        body: const Center(child: Text("Invalid chat parameters")),
      );
    }

    final currentUser = ref.watch(currentUserStreamProvider).value;
    final messagesAsync = ref.watch(messagesStreamProvider(widget.chatId!));
    final presenceAsync = ref.watch(
      userPresenceStreamProvider(widget.otherUserId!),
    );
    final typingAsync = ref.watch(
      typingStatusStreamProvider("${widget.chatId}|${widget.otherUserId}"),
    );

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: GestureDetector(
          onTap: () {
            if (widget.otherUserId != null) {
              context.push('/user-profile/${widget.otherUserId}');
            }
          },
          child: Row(
            children: [
              CircleAvatar(
                backgroundImage: widget.otherUserImage != null
                    ? NetworkImage(widget.otherUserImage!)
                    : null,
                backgroundColor: AppColors.primary.withOpacity(0.1),
                radius: 18,
                child: widget.otherUserImage == null
                    ? Text(
                        widget.otherUserName != null &&
                                widget.otherUserName!.isNotEmpty
                            ? widget.otherUserName![0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      )
                    : null,
              ),
              const Gap(10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.otherUserName ?? "User",
                      style: const TextStyle(fontSize: 16),
                    ),
                    typingAsync.when(
                      data: (isTyping) {
                        if (isTyping) {
                          return const Text(
                            "Typing...",
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.primary,
                            ),
                          );
                        }
                        return presenceAsync.when(
                          data: (presence) {
                            final isOnline = presence['status'] == 'online';
                            final lastSeen = presence['lastSeen'];
                            if (isOnline) {
                              return Row(
                                children: [
                                  Container(
                                    height: 8,
                                    width: 8,
                                    decoration: const BoxDecoration(
                                      color: Colors.green,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const Gap(4),
                                  Text(
                                    "Online",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              );
                            } else {
                              // Format last seen
                              final lastSeenDate =
                                  DateTime.fromMillisecondsSinceEpoch(
                                    lastSeen ?? 0,
                                  );
                              return Text(
                                "Last seen ${timeago.format(lastSeenDate)}",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                ),
                              );
                            }
                          },
                          loading: () => const SizedBox.shrink(),
                          error: (_, __) => const SizedBox.shrink(),
                        );
                      },
                      loading: () => const SizedBox.shrink(),
                      error: (_, __) => const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: messagesAsync.when(
              data: (messages) {
                // Mark as seen and scroll to bottom on initial load / new messages
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  _markAsSeen();
                  if (_scrollController.hasClients) {
                    final isNearBottom =
                        _scrollController.position.maxScrollExtent -
                            _scrollController.position.pixels <
                        100;

                    if (isNearBottom ||
                        _scrollController.position.pixels == 0) {
                      _scrollController.animateTo(
                        _scrollController.position.maxScrollExtent,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOut,
                      );
                    }
                  }
                });

                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(20),
                  itemCount:
                      messages.length + 1, // Add space for typing indicator
                  itemBuilder: (context, index) {
                    if (index == messages.length) {
                      return typingAsync.when(
                        data: (isTyping) {
                          if (!isTyping) return const SizedBox.shrink();
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: Row(
                              children: [
                                Row(
                                  children: List.generate(
                                    3,
                                    (i) =>
                                        Container(
                                              margin:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 1,
                                                  ),
                                              width: 4,
                                              height: 4,
                                              decoration: const BoxDecoration(
                                                color: AppColors.primary,
                                                shape: BoxShape.circle,
                                              ),
                                            )
                                            .animate(
                                              onPlay: (controller) =>
                                                  controller.repeat(),
                                            )
                                            .scale(
                                              duration: 400.ms,
                                              delay: (i * 150).ms,
                                              begin: const Offset(1, 1),
                                              end: const Offset(1.3, 1.3),
                                            )
                                            .moveY(
                                              begin: 0,
                                              end: -4,
                                              duration: 400.ms,
                                            )
                                            .then()
                                            .scale(
                                              duration: 400.ms,
                                              begin: const Offset(1.3, 1.3),
                                              end: const Offset(1, 1),
                                            )
                                            .moveY(
                                              begin: -4,
                                              end: 0,
                                              duration: 400.ms,
                                            ),
                                  ),
                                ),
                              ],
                            ),
                          ).animate().fadeIn();
                        },
                        loading: () => const SizedBox.shrink(),
                        error: (_, __) => const SizedBox.shrink(),
                      );
                    }

                    final message = messages[index];
                    final isMe = message.senderId == currentUser?.uid;
                    return _MessageBubble(
                      message: message.text,
                      isMe: isMe,
                      time: _formatTime(message.timestamp),
                      status: message.status,
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text("Error: $err")),
            ),
          ),
          _ChatInput(controller: _messageController, onSend: _sendMessage),
        ],
      ),
    );
  }

  String _formatTime(int timestamp) {
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
    return "${date.hour}:${date.minute.toString().padLeft(2, '0')}";
  }
}

class _MessageBubble extends StatelessWidget {
  final String message;
  final bool isMe;
  final String time;
  final String status;

  const _MessageBubble({
    required this.message,
    required this.isMe,
    required this.time,
    this.status = 'sent',
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isMe
              ? AppColors.primary
              : (Theme.of(context).brightness == Brightness.light
                    ? Colors.grey.shade100
                    : Colors.white.withOpacity(0.1)),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: Radius.circular(isMe ? 20 : 0),
            bottomRight: Radius.circular(isMe ? 0 : 20),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              message,
              style: TextStyle(
                color: isMe
                    ? Colors.white
                    : (Theme.of(context).brightness == Brightness.light
                          ? Colors.black87
                          : Colors.white),
                fontSize: 15,
              ),
            ),
            const Gap(4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  time,
                  style: TextStyle(
                    color: isMe ? Colors.white.withOpacity(0.7) : Colors.grey,
                    fontSize: 10,
                  ),
                ),
                if (isMe) ...[
                  const Gap(4),
                  if (status == 'seen')
                    const Icon(
                      Icons.done_all,
                      size: 14,
                      color: Colors.blueAccent,
                    )
                  else if (status == 'delivered')
                    Icon(
                      Icons.done_all,
                      size: 14,
                      color: Colors.white.withOpacity(0.7),
                    )
                  else
                    Icon(
                      Icons.check,
                      size: 14,
                      color: Colors.white.withOpacity(0.7),
                    ),
                ],
              ],
            ),
          ],
        ),
      ),
    ).animate().fadeIn().slideY(begin: 1, end: 0);
  }
}

class _ChatInput extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;

  const _ChatInput({required this.controller, required this.onSend});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).brightness == Brightness.light
                ? Colors.grey.withOpacity(0.1)
                : Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.light
                      ? Colors.grey.shade100
                      : Color(0xFF1A202C),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: TextField(
                  controller: controller,
                  onSubmitted: (_) => onSend(),
                  decoration: const InputDecoration(
                    hintText: "Type a message...",
                    border: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    filled: true,
                    fillColor: Colors.transparent,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
            ),
            const Gap(8),
            GestureDetector(
              onTap: onSend,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Iconsax.send_1,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// screens/chat_screen.dart
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../core/app_colors.dart';
import '../core/app_typography.dart';
import '../models/models.dart';
import '../services/local_storage_service.dart';
import '../widgets/shared_widgets.dart';

class ChatScreen extends StatefulWidget {
  final ChatConversation conversation;
  final UserProfile currentUser;

  const ChatScreen({
    super.key,
    required this.conversation,
    required this.currentUser,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  List<ChatMessage> _messages = [];
  bool _loading = true;
  bool _replying = false;

  // Simulated replies
  static const _autoReplies = [
    'Hi! Can you describe the item more?',
    'When did you lose it exactly?',
    'I can bring it to the security office tomorrow.',
    'Do you have any photos of the item?',
    'Is it the blue one or the black one?',
    'I found it near the cafeteria. Come pick it up!',
    'Please contact the security office at Block A.',
    'Let\'s meet at the library at 3pm.',
    'I\'m heading there now, give me 10 minutes.',
    'Thank you! I\'m so relieved.',
    'Sure, I can help verify your claim.',
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    _messages = await LocalStorageService().getMessages(widget.conversation.id);
    if (mounted) {
      setState(() => _loading = false);
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage() async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;
    _msgCtrl.clear();

    final msg = ChatMessage(
      id: const Uuid().v4(),
      conversationId: widget.conversation.id,
      senderId: widget.currentUser.id,
      text: text,
      timestamp: DateTime.now().toIso8601String(),
      isMe: true,
    );
    await LocalStorageService().addMessage(msg);
    setState(() => _messages.add(msg));
    _scrollToBottom();

    // Simulate auto-reply after 1–3 seconds
    setState(() => _replying = true);
    await Future.delayed(
        Duration(milliseconds: 1000 + Random().nextInt(2000)));
    if (!mounted) return;
    final reply = ChatMessage(
      id: const Uuid().v4(),
      conversationId: widget.conversation.id,
      senderId: widget.conversation.userId,
      text: _autoReplies[Random().nextInt(_autoReplies.length)],
      timestamp: DateTime.now().toIso8601String(),
      isMe: false,
    );
    await LocalStorageService().addMessage(reply);
    if (mounted) {
      setState(() {
        _messages.add(reply);
        _replying = false;
      });
      _scrollToBottom();
    }
  }

  String _formatTime(String iso) {
    try {
      return DateFormat('h:mm a').format(DateTime.parse(iso));
    } catch (_) {
      return '';
    }
  }

  @override
  void dispose() {
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            UserAvatar(url: widget.conversation.userAvatar, radius: 18),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.conversation.userName,
                    style: AppTypography.subsectionTitle.copyWith(fontSize: 15)),
                Text('Online',
                    style:
                        AppTypography.caption.copyWith(color: AppColors.success)),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // Messages
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _messages.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            UserAvatar(
                                url: widget.conversation.userAvatar,
                                radius: 36),
                            const SizedBox(height: 12),
                            Text(widget.conversation.userName,
                                style: AppTypography.sectionTitle),
                            const SizedBox(height: 6),
                            Text('Say hello!',
                                style: AppTypography.bodyMedium.copyWith(
                                    color: AppColors.textSecondary)),
                          ],
                        ),
                      )
                    : ListView.builder(
                        controller: _scrollCtrl,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 16),
                        itemCount: _messages.length,
                        itemBuilder: (_, i) {
                          final m = _messages[i];
                          return _MessageBubble(
                            message: m,
                            time: _formatTime(m.timestamp),
                          );
                        },
                      ),
          ),
          // Typing indicator
          if (_replying)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              child: Row(
                children: [
                  UserAvatar(url: widget.conversation.userAvatar, radius: 12),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.chatBubbleOther,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text('typing...',
                        style: AppTypography.bodySmall
                            .copyWith(color: AppColors.textSecondary)),
                  ),
                ],
              ),
            ),
          // Input
          Container(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              bottom: MediaQuery.of(context).padding.bottom + 16,
              top: 12,
            ),
            decoration: const BoxDecoration(
              color: AppColors.background,
              border: Border(top: BorderSide(color: AppColors.divider)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _msgCtrl,
                    style: AppTypography.bodyLarge,
                    maxLines: 3,
                    minLines: 1,
                    decoration: InputDecoration(
                      hintText: 'Type a message...',
                      filled: true,
                      fillColor: AppColors.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 12),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _sendMessage,
                  child: Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.send_rounded,
                        color: AppColors.background, size: 20),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final String time;

  const _MessageBubble({required this.message, required this.time});

  @override
  Widget build(BuildContext context) {
    final isMe = message.isMe;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment:
            isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe) ...[
            const UserAvatar(
              url:
                  'https://i.pinimg.com/736x/46/79/4a/46794a090f4a6fa7c3585cd6d715219e.jpg',
              radius: 14,
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment:
                  isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                  constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.68),
                  decoration: BoxDecoration(
                    color: isMe
                        ? AppColors.chatBubbleSelf
                        : AppColors.chatBubbleOther,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(18),
                      topRight: const Radius.circular(18),
                      bottomLeft: Radius.circular(isMe ? 18 : 4),
                      bottomRight: Radius.circular(isMe ? 4 : 18),
                    ),
                  ),
                  child: Text(
                    message.text,
                    style: AppTypography.bodyMedium.copyWith(
                      color: isMe
                          ? AppColors.background
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 3),
                Text(time, style: AppTypography.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

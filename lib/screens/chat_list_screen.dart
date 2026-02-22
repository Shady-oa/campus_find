// screens/chat_list_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/app_colors.dart';
import '../core/app_typography.dart';
import '../models/models.dart';
import '../services/local_storage_service.dart';
import '../widgets/shared_widgets.dart';
import 'chat_screen.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  List<ChatConversation> _convs = [];
  UserProfile? _me;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    _convs = await LocalStorageService().getConversations();
    _me = await LocalStorageService().getUserProfile();
    if (mounted) setState(() => _loading = false);
  }

  String _formatTime(String iso) {
    try {
      final dt = DateTime.parse(iso);
      final now = DateTime.now();
      if (dt.day == now.day) return DateFormat('h:mm a').format(dt);
      return DateFormat('MMM d').format(dt);
    } catch (_) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Messages', style: AppTypography.h3),
                      Text('Chat with other students',
                          style: AppTypography.bodyMedium
                              .copyWith(color: AppColors.textSecondary)),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _convs.isEmpty
                      ? const EmptyState(
                          icon: Icons.chat_bubble_outline,
                          title: 'No conversations yet',
                          subtitle:
                              'Start a chat from any item listing.',
                        )
                      : RefreshIndicator(
                          onRefresh: _load,
                          color: AppColors.primary,
                          child: ListView.separated(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            itemCount: _convs.length,
                            separatorBuilder: (_, __) => const Divider(
                                height: 1, color: AppColors.divider),
                            itemBuilder: (_, i) {
                              final c = _convs[i];
                              return ListTile(
                                contentPadding:
                                    const EdgeInsets.symmetric(vertical: 8),
                                leading: UserAvatar(url: c.userAvatar, radius: 24),
                                title: Text(c.userName,
                                    style: AppTypography.bodyLarge.copyWith(
                                        fontWeight: FontWeight.w600)),
                                subtitle: Text(
                                  c.lastMessage.isEmpty
                                      ? 'Tap to start chatting'
                                      : c.lastMessage,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.bodyMedium
                                      .copyWith(color: AppColors.textSecondary),
                                ),
                                trailing: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(_formatTime(c.lastMessageTime),
                                        style: AppTypography.caption),
                                    if (c.unreadCount > 0) ...[
                                      const SizedBox(height: 4),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: AppColors.primary,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: Text(
                                          '${c.unreadCount}',
                                          style: AppTypography.label.copyWith(
                                              color: AppColors.background,
                                              fontSize: 10),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                onTap: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ChatScreen(
                                        conversation: c,
                                        currentUser: _me!,
                                      ),
                                    ),
                                  );
                                  _load();
                                },
                              );
                            },
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

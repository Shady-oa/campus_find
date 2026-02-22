// screens/notifications_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/app_colors.dart';
import '../core/app_typography.dart';
import '../models/models.dart';
import '../services/local_storage_service.dart';
import '../widgets/shared_widgets.dart';

class NotificationsScreen extends StatefulWidget {
  final VoidCallback? onRead;

  const NotificationsScreen({super.key, this.onRead});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<AppNotification> _notifs = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    _notifs = await LocalStorageService().getNotifications();
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _markAllRead() async {
    await LocalStorageService().markAllNotificationsRead();
    await _load();
    widget.onRead?.call();
  }

  String _formatTime(String iso) {
    try {
      final dt = DateTime.parse(iso);
      final now = DateTime.now();
      final diff = now.difference(dt);
      if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
      if (diff.inHours < 24) return '${diff.inHours}h ago';
      return DateFormat('MMM d').format(dt);
    } catch (_) {
      return '';
    }
  }

  IconData _iconFor(String title) {
    if (title.toLowerCase().contains('found')) return Icons.search_rounded;
    if (title.toLowerCase().contains('match')) return Icons.compare_arrows;
    if (title.toLowerCase().contains('message')) return Icons.chat_bubble_outline;
    if (title.toLowerCase().contains('welcome')) return Icons.celebration_outlined;
    return Icons.notifications_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final unread = _notifs.where((n) => !n.isRead).length;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Notifications', style: AppTypography.h3),
                      Text(
                          unread > 0
                              ? '$unread unread'
                              : 'All caught up',
                          style: AppTypography.bodyMedium
                              .copyWith(color: AppColors.textSecondary)),
                    ],
                  ),
                  const Spacer(),
                  if (unread > 0)
                    TextButton(
                      onPressed: _markAllRead,
                      child: Text('Mark all read',
                          style: AppTypography.buttonMedium
                              .copyWith(color: AppColors.primary)),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _notifs.isEmpty
                      ? const EmptyState(
                          icon: Icons.notifications_none,
                          title: 'No notifications yet',
                          subtitle: 'We\'ll notify you when something happens.',
                        )
                      : RefreshIndicator(
                          onRefresh: _load,
                          color: AppColors.primary,
                          child: ListView.builder(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 8),
                            itemCount: _notifs.length,
                            itemBuilder: (_, i) {
                              final n = _notifs[i];
                              return GestureDetector(
                                onTap: () async {
                                  await LocalStorageService()
                                      .markNotificationRead(n.id);
                                  await _load();
                                  widget.onRead?.call();
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  margin: const EdgeInsets.only(bottom: 10),
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: n.isRead
                                        ? AppColors.background
                                        : AppColors.primaryLight,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: n.isRead
                                          ? AppColors.border
                                          : AppColors.primary.withOpacity(0.3),
                                    ),
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 40,
                                        height: 40,
                                        decoration: BoxDecoration(
                                          color: n.isRead
                                              ? AppColors.surface
                                              : AppColors.primary,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          _iconFor(n.title),
                                          color: n.isRead
                                              ? AppColors.textSecondary
                                              : AppColors.background,
                                          size: 20,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Text(n.title,
                                                      style: AppTypography
                                                          .bodyLarge
                                                          .copyWith(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600)),
                                                ),
                                                Text(_formatTime(n.timestamp),
                                                    style:
                                                        AppTypography.caption),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Text(n.body,
                                                style: AppTypography.bodyMedium
                                                    .copyWith(
                                                        color: AppColors
                                                            .textSecondary)),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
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

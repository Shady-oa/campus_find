// screens/home_screen.dart – Main shell with bottom nav
import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:uuid/uuid.dart';

import '../core/app_colors.dart';
import '../core/app_typography.dart';
import '../models/models.dart';
import '../services/local_storage_service.dart';
import 'chat_list_screen.dart';
import 'feed_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';
import 'search_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;
  int _notifCount = 0;
  Timer? _notifTimer;

  @override
  void initState() {
    super.initState();
    _loadNotifCount();
    // Simulate random push notifications every 45 seconds
    _notifTimer =
        Timer.periodic(const Duration(seconds: 45), (_) => _simulateNotif());
  }

  Future<void> _loadNotifCount() async {
    final notifs = await LocalStorageService().getNotifications();
    if (mounted) {
      setState(() => _notifCount = notifs.where((n) => !n.isRead).length);
    }
  }

  Future<void> _simulateNotif() async {
    const messages = [
      ('New item posted', 'Someone posted a found laptop near the library.'),
      ('Item match found', 'A possible match for your lost item was found!'),
      ('Message received', 'Brian Otieno sent you a message.'),
    ];
    final r = Random();
    final msg = messages[r.nextInt(messages.length)];
    final notif = AppNotification(
      id: const Uuid().v4(),
      title: msg.$1,
      body: msg.$2,
      timestamp: DateTime.now().toIso8601String(),
    );
    await LocalStorageService().addNotification(notif);
    if (mounted) {
      setState(() => _notifCount++);
      Fluttertoast.showToast(
        msg: '🔔 ${msg.$1}',
        backgroundColor: AppColors.primary,
        textColor: AppColors.background,
      );
    }
  }

  @override
  void dispose() {
    _notifTimer?.cancel();
    super.dispose();
  }

  List<Widget> get _screens => [
        const FeedScreen(),
        const SearchScreen(),
        const ChatListScreen(),
        NotificationsScreen(onRead: _loadNotifCount),
        const ProfileScreen(),
      ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _tab, children: _screens),
      bottomNavigationBar: _BottomNav(
        currentIndex: _tab,
        notifCount: _notifCount,
        onTap: (i) {
          setState(() => _tab = i);
          if (i == 3) _loadNotifCount(); // refresh badge on open
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
class _BottomNav extends StatelessWidget {
  final int currentIndex;
  final int notifCount;
  final ValueChanged<int> onTap;

  const _BottomNav({
    required this.currentIndex,
    required this.notifCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        border: const Border(top: BorderSide(color: AppColors.divider)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: BottomNavigationBar(
          currentIndex: currentIndex,
          onTap: onTap,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.textTertiary,
          selectedLabelStyle: AppTypography.label.copyWith(fontSize: 11),
          unselectedLabelStyle: AppTypography.label.copyWith(fontSize: 11),
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Home',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.search_outlined),
              activeIcon: Icon(Icons.search),
              label: 'Search',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.chat_bubble_outline),
              activeIcon: Icon(Icons.chat_bubble),
              label: 'Chats',
            ),
            BottomNavigationBarItem(
              icon: Badge.count(
                count: notifCount,
                isLabelVisible: notifCount > 0,
                backgroundColor: AppColors.danger,
                child: const Icon(Icons.notifications_outlined),
              ),
              activeIcon: Badge.count(
                count: notifCount,
                isLabelVisible: notifCount > 0,
                backgroundColor: AppColors.danger,
                child: const Icon(Icons.notifications),
              ),
              label: 'Alerts',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

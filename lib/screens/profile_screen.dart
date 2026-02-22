// screens/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../core/app_colors.dart';
import '../core/app_typography.dart';
import '../models/models.dart';
import '../services/local_storage_service.dart';
import '../widgets/shared_widgets.dart';
import 'item_detail_sheet.dart';
import 'my_posts_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  UserProfile? _me;
  List<Item> _myItems = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    _me = await LocalStorageService().getUserProfile();
    final all = await LocalStorageService().getItems();
    if (_me != null) {
      _myItems = all.where((i) => i.postedBy == _me!.id).toList();
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Log Out', style: AppTypography.subsectionTitle),
        content: Text('Are you sure you want to log out?',
            style: AppTypography.bodyMedium),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Log Out',
                style: AppTypography.buttonMedium
                    .copyWith(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      await LocalStorageService().logout();
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_me == null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.person_off_outlined,
                  size: 64, color: AppColors.textTertiary),
              const SizedBox(height: 16),
              Text('Not logged in', style: AppTypography.sectionTitle),
              const SizedBox(height: 8),
              PrimaryButton(
                label: 'Log In',
                onPressed: () =>
                    Navigator.pushReplacementNamed(context, '/login'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                ),
                child: Column(
                  children: [
                    UserAvatar(url: _me!.avatarUrl, radius: 44),
                    const SizedBox(height: 12),
                    Text(_me!.name,
                        style:
                            AppTypography.h3.copyWith(color: AppColors.background)),
                    const SizedBox(height: 4),
                    Text(_me!.email,
                        style: AppTypography.bodyMedium
                            .copyWith(color: AppColors.background.withOpacity(0.8))),
                    const SizedBox(height: 4),
                    Text(_me!.course,
                        style: AppTypography.caption
                            .copyWith(color: AppColors.background.withOpacity(0.7))),
                  ],
                ),
              ),
              // Stats row
              Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Row(
                  children: [
                    _StatItem(
                        label: 'Posts', value: _myItems.length.toString()),
                    _StatItem(
                        label: 'Lost',
                        value: _myItems
                            .where((i) => i.type == ItemType.lost)
                            .length
                            .toString()),
                    _StatItem(
                        label: 'Found',
                        value: _myItems
                            .where((i) => i.type == ItemType.found)
                            .length
                            .toString()),
                    _StatItem(
                        label: 'Resolved',
                        value: _myItems
                            .where((i) => i.status == ItemStatus.resolved)
                            .length
                            .toString()),
                  ],
                ),
              ),
              const Divider(color: AppColors.divider, height: 1),
              // Profile info
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Profile Info', style: AppTypography.sectionTitle),
                    const SizedBox(height: 14),
                    _InfoRow(
                        icon: Icons.badge_outlined,
                        label: 'Student ID',
                        value: _me!.studentId),
                    _InfoRow(
                        icon: Icons.school_outlined,
                        label: 'Course',
                        value: _me!.course),
                    _InfoRow(
                        icon: Icons.email_outlined,
                        label: 'Email',
                        value: _me!.email),
                    const SizedBox(height: 20),
                    Text('Activity', style: AppTypography.sectionTitle),
                    const SizedBox(height: 14),
                    _MenuTile(
                      icon: Icons.list_alt_outlined,
                      title: 'My Posts',
                      subtitle: '${_myItems.length} items posted',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MyPostsScreen(userId: _me!.id),
                          ),
                        );
                      },
                    ),
                    _MenuTile(
                      icon: Icons.shield_outlined,
                      title: 'Security Office Verification',
                      subtitle: 'Check claim & appeal status',
                      onTap: () {
                        _showSecurityOffice();
                      },
                    ),
                    _MenuTile(
                      icon: Icons.notifications_outlined,
                      title: 'Notification Settings',
                      subtitle: 'Manage alerts',
                      onTap: () {
                        Fluttertoast.showToast(msg: 'Coming soon!');
                      },
                    ),
                    const SizedBox(height: 12),
                    const Divider(color: AppColors.divider),
                    const SizedBox(height: 12),
                    SecondaryButton(
                      label: 'Log Out',
                      color: AppColors.danger,
                      onPressed: _logout,
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: Text('Campus Find v1.0.0 · Kisii University',
                          style: AppTypography.caption),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSecurityOffice() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const DragHandle(),
            Text('Security Office', style: AppTypography.h3),
            const SizedBox(height: 4),
            Text('Campus Find works with the security office to verify claims.',
                style: AppTypography.bodyMedium
                    .copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: 20),
            _SecurityRow('Claims Submitted', '${_myItems.where((i) => i.status == ItemStatus.claimed).length}', AppColors.warning),
            _SecurityRow('Appeals Filed', '${_myItems.where((i) => i.status == ItemStatus.appealed).length}', AppColors.danger),
            _SecurityRow('Resolved', '${_myItems.where((i) => i.status == ItemStatus.resolved).length}', AppColors.success),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: AppColors.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Visit the Security Office at Block A Gate for physical verification.',
                      style: AppTypography.bodyMedium
                          .copyWith(color: AppColors.primary),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _SecurityRow extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _SecurityRow(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Text(label, style: AppTypography.bodyMedium),
          const Spacer(),
          Text(value,
              style:
                  AppTypography.subsectionTitle.copyWith(color: color)),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;

  const _StatItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(value,
              style: AppTypography.h3.copyWith(color: AppColors.primary)),
          Text(label, style: AppTypography.caption),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: AppTypography.caption),
              Text(value,
                  style: AppTypography.bodyMedium
                      .copyWith(fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.primaryLight,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppColors.primary, size: 20),
      ),
      title: Text(title, style: AppTypography.bodyLarge.copyWith(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle,
          style: AppTypography.caption),
      trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
      onTap: onTap,
    );
  }
}

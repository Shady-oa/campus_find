// screens/other_user_profile_screen.dart
import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/app_typography.dart';
import '../models/models.dart';
import '../services/local_storage_service.dart';
import '../widgets/shared_widgets.dart';
import 'chat_screen.dart';
import 'item_detail_sheet.dart';

class OtherUserProfileScreen extends StatefulWidget {
  final String userId;
  final String userName;

  const OtherUserProfileScreen({
    super.key,
    required this.userId,
    required this.userName,
  });

  @override
  State<OtherUserProfileScreen> createState() =>
      _OtherUserProfileScreenState();
}

class _OtherUserProfileScreenState extends State<OtherUserProfileScreen> {
  List<Item> _items = [];
  UserProfile? _me;
  bool _loading = true;

  static const _avatar =
      'https://i.pinimg.com/736x/46/79/4a/46794a090f4a6fa7c3585cd6d715219e.jpg';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final all = await LocalStorageService().getItems();
    _me = await LocalStorageService().getUserProfile();
    _items = all.where((i) => i.postedBy == widget.userId).toList();
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 200,
                  pinned: true,
                  backgroundColor: AppColors.primary,
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new,
                        color: AppColors.background, size: 18),
                    onPressed: () => Navigator.pop(context),
                  ),
                  flexibleSpace: FlexibleSpaceBar(
                    background: Container(color: AppColors.primary),
                    collapseMode: CollapseMode.parallax,
                  ),
                ),
                SliverToBoxAdapter(
                  child: Transform.translate(
                    offset: const Offset(0, -40),
                    child: Column(
                      children: [
                        // Avatar
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: AppColors.background, width: 3),
                          ),
                          child: UserAvatar(url: _avatar, radius: 40),
                        ),
                        const SizedBox(height: 10),
                        Text(widget.userName, style: AppTypography.h3),
                        const SizedBox(height: 4),
                        Text('Kisii University Student',
                            style: AppTypography.caption),
                        const SizedBox(height: 16),
                        // Stats
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _Stat('Posts', _items.length.toString()),
                            const SizedBox(width: 32),
                            _Stat(
                                'Lost',
                                _items
                                    .where((i) => i.type == ItemType.lost)
                                    .length
                                    .toString()),
                            const SizedBox(width: 32),
                            _Stat(
                                'Found',
                                _items
                                    .where((i) => i.type == ItemType.found)
                                    .length
                                    .toString()),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Message button
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: PrimaryButton(
                            label: '💬 Send Message',
                            onPressed: _me == null
                                ? null
                                : () async {
                                    final conv = await LocalStorageService()
                                        .getOrCreateConversation(
                                      widget.userId,
                                      widget.userName,
                                      _avatar,
                                    );
                                    if (mounted) {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => ChatScreen(
                                            conversation: conv,
                                            currentUser: _me!,
                                          ),
                                        ),
                                      );
                                    }
                                  },
                          ),
                        ),
                        const SizedBox(height: 24),
                        const Divider(
                            color: AppColors.divider, height: 1),
                        const SizedBox(height: 16),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: SectionHeader(title: 'Their Posts'),
                        ),
                        const SizedBox(height: 12),
                        if (_items.isEmpty)
                          const EmptyState(
                            icon: Icons.inbox_outlined,
                            title: 'No posts yet',
                            subtitle: 'This user hasn\'t posted anything.',
                          )
                        else
                          GridView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              childAspectRatio: 0.72,
                            ),
                            itemCount: _items.length,
                            itemBuilder: (_, i) => ItemCard(
                              item: _items[i],
                              onTap: () async {
                                await showModalBottomSheet(
                                  context: context,
                                  isScrollControlled: true,
                                  backgroundColor: Colors.transparent,
                                  builder: (_) => ItemDetailSheet(
                                    item: _items[i],
                                    currentUser: _me,
                                  ),
                                );
                                _load();
                              },
                            ),
                          ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;

  const _Stat(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: AppTypography.h3.copyWith(color: AppColors.primary)),
        Text(label, style: AppTypography.caption),
      ],
    );
  }
}

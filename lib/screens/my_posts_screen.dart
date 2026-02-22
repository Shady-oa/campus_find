// screens/my_posts_screen.dart
import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/app_typography.dart';
import '../models/models.dart';
import '../services/local_storage_service.dart';
import '../widgets/shared_widgets.dart';
import 'item_detail_sheet.dart';

class MyPostsScreen extends StatefulWidget {
  final String userId;

  const MyPostsScreen({super.key, required this.userId});

  @override
  State<MyPostsScreen> createState() => _MyPostsScreenState();
}

class _MyPostsScreenState extends State<MyPostsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  List<Item> _items = [];
  UserProfile? _me;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    _tabCtrl.addListener(() => setState(() {}));
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final all = await LocalStorageService().getItems();
    _items = all.where((i) => i.postedBy == widget.userId).toList();
    _me = await LocalStorageService().getUserProfile();
    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  List<Item> get _tab0 => _items.where((i) => i.type == ItemType.lost).toList();
  List<Item> get _tab1 => _items.where((i) => i.type == ItemType.found).toList();
  List<Item> get _current => _tabCtrl.index == 0 ? _tab0 : _tab1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('My Posts', style: AppTypography.subsectionTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        bottom: TabBar(
          controller: _tabCtrl,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          labelStyle: AppTypography.buttonMedium,
          tabs: [
            Tab(text: 'Lost (${_tab0.length})'),
            Tab(text: 'Found (${_tab1.length})'),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _current.isEmpty
              ? EmptyState(
                  icon: Icons.inbox_outlined,
                  title: 'No ${_tabCtrl.index == 0 ? 'lost' : 'found'} posts',
                  subtitle: 'Items you post will appear here.',
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.72,
                  ),
                  itemCount: _current.length,
                  itemBuilder: (_, i) => ItemCard(
                    item: _current[i],
                    onTap: () async {
                      await showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (_) => ItemDetailSheet(
                          item: _current[i],
                          currentUser: _me,
                        ),
                      );
                      _load();
                    },
                  ),
                ),
    );
  }
}

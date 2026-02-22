// screens/search_screen.dart
import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/app_typography.dart';
import '../models/models.dart';
import '../services/local_storage_service.dart';
import '../widgets/shared_widgets.dart';
import 'item_detail_sheet.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchCtrl = TextEditingController();
  List<Item> _allItems = [];
  List<Item> _results = [];
  UserProfile? _me;
  bool _loading = true;
  String _activeFilter = 'All';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    _allItems = await LocalStorageService().getItems();
    _me = await LocalStorageService().getUserProfile();
    if (mounted) {
      setState(() {
        _results = _allItems;
        _loading = false;
      });
    }
  }

  void _search(String q) {
    final lower = q.toLowerCase();
    setState(() {
      _results = _allItems.where((item) {
        final matchQuery = q.isEmpty ||
            item.title.toLowerCase().contains(lower) ||
            item.description.toLowerCase().contains(lower) ||
            item.category.toLowerCase().contains(lower) ||
            item.location.toLowerCase().contains(lower);
        final matchFilter = _activeFilter == 'All' ||
            (_activeFilter == 'Lost' && item.type == ItemType.lost) ||
            (_activeFilter == 'Found' && item.type == ItemType.found) ||
            item.category == _activeFilter;
        return matchQuery && matchFilter;
      }).toList();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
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
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Search', style: AppTypography.h3),
                  const SizedBox(height: 4),
                  Text('Find lost & found items',
                      style: AppTypography.bodyMedium
                          .copyWith(color: AppColors.textSecondary)),
                  const SizedBox(height: 16),
                  // Search bar
                  TextField(
                    controller: _searchCtrl,
                    onChanged: _search,
                    style: AppTypography.bodyLarge,
                    decoration: InputDecoration(
                      hintText: 'Search by title, location, category...',
                      prefixIcon: const Icon(Icons.search,
                          color: AppColors.primary, size: 22),
                      suffixIcon: _searchCtrl.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear,
                                  color: AppColors.textSecondary),
                              onPressed: () {
                                _searchCtrl.clear();
                                _search('');
                              },
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Filter chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: ['All', 'Lost', 'Found', ...kCategories.skip(1)]
                          .map((f) {
                        final sel = _activeFilter == f;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: GestureDetector(
                            onTap: () {
                              setState(() => _activeFilter = f);
                              _search(_searchCtrl.text);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 6),
                              decoration: BoxDecoration(
                                color: sel
                                    ? AppColors.primary
                                    : AppColors.surface,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: sel
                                      ? AppColors.primary
                                      : AppColors.border,
                                ),
                              ),
                              child: Text(f,
                                  style: AppTypography.label.copyWith(
                                    color: sel
                                        ? AppColors.background
                                        : AppColors.textSecondary,
                                  )),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${_results.length} result${_results.length == 1 ? '' : 's'}',
                    style: AppTypography.caption,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _results.isEmpty
                      ? EmptyState(
                          icon: Icons.search_off,
                          title: 'No results found',
                          subtitle:
                              'Try different keywords or adjust your filters.',
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 0.72,
                          ),
                          itemCount: _results.length,
                          itemBuilder: (_, i) => ItemCard(
                            item: _results[i],
                            onTap: () async {
                              await showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                builder: (_) => ItemDetailSheet(
                                  item: _results[i],
                                  currentUser: _me,
                                ),
                              );
                              _load();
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

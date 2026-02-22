// screens/item_detail_sheet.dart
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../core/app_colors.dart';
import '../core/app_typography.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../services/local_storage_service.dart';
import '../widgets/shared_widgets.dart';
import 'chat_screen.dart';
import 'other_user_profile_screen.dart';

class ItemDetailSheet extends StatefulWidget {
  final Item item;
  final UserProfile? currentUser;

  const ItemDetailSheet({super.key, required this.item, this.currentUser});

  @override
  State<ItemDetailSheet> createState() => _ItemDetailSheetState();
}

class _ItemDetailSheetState extends State<ItemDetailSheet> {
  late Item _item;

  @override
  void initState() {
    super.initState();
    _item = widget.item;
  }

  String _formatDate(String iso) {
    try {
      return DateFormat('MMM d, yyyy').format(DateTime.parse(iso));
    } catch (_) {
      return iso;
    }
  }

  bool get _isMyItem => widget.currentUser?.id == _item.postedBy;

  void _openComparison() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ComparisonSheet(item: _item),
    );
  }

  void _openClaimFlow() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ClaimSheet(
        item: _item,
        currentUser: widget.currentUser!,
        onClaimed: (note) async {
          _item.status = ItemStatus.claimed;
          _item.claimedBy = widget.currentUser!.id;
          _item.claimNote = note;
          await LocalStorageService().updateItem(_item);
          setState(() {});
          Fluttertoast.showToast(
            msg: '✅ Claim submitted!',
            backgroundColor: AppColors.success,
            textColor: AppColors.background,
          );
        },
      ),
    );
  }

  void _openAppealFlow() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AppealSheet(
        item: _item,
        onAppealed: (note) async {
          _item.status = ItemStatus.appealed;
          _item.appealNote = note;
          await LocalStorageService().updateItem(_item);
          setState(() {});
          Fluttertoast.showToast(
            msg: '⚠️ Appeal submitted to security office.',
            backgroundColor: AppColors.warning,
            textColor: AppColors.background,
          );
        },
      ),
    );
  }

  void _deleteItem() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Delete Item', style: AppTypography.subsectionTitle),
        content: Text('Are you sure you want to delete this posting?',
            style: AppTypography.bodyMedium),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Delete',
                style: AppTypography.buttonMedium
                    .copyWith(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await LocalStorageService().deleteItem(_item.id);
      Fluttertoast.showToast(
        msg: '🗑️ Item deleted.',
        backgroundColor: AppColors.danger,
        textColor: AppColors.background,
      );
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLost = _item.type == ItemType.lost;
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      minChildSize: 0.4,
      builder: (_, ctrl) => Container(
        decoration: const BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: CustomScrollView(
          controller: ctrl,
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const DragHandle(),
                  // Image
                  ClipRRect(
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(24)),
                    child: CachedNetworkImage(
                      imageUrl: _item.imageUrl,
                      height: 220,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Tags row
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: isLost
                                    ? AppColors.lostTag
                                    : AppColors.foundTag,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                isLost ? 'LOST' : 'FOUND',
                                style: AppTypography.label.copyWith(
                                  color: isLost
                                      ? AppColors.lostTagText
                                      : AppColors.foundTagText,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            StatusBadge(status: _item.status),
                            const Spacer(),
                            if (_isMyItem)
                              IconButton(
                                onPressed: _deleteItem,
                                icon: const Icon(Icons.delete_outline,
                                    color: AppColors.danger),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(_item.title, style: AppTypography.h3),
                        const SizedBox(height: 6),
                        Text(_item.category,
                            style: AppTypography.overline),
                        const SizedBox(height: 12),
                        Text(_item.description,
                            style: AppTypography.bodyMedium
                                .copyWith(height: 1.6)),
                        const SizedBox(height: 16),
                        // Meta
                        _MetaRow(Icons.location_on_outlined, _item.location),
                        const SizedBox(height: 6),
                        _MetaRow(Icons.calendar_today_outlined,
                            _formatDate(_item.dateLostFound)),
                        const SizedBox(height: 6),
                        _MetaRow(
                            Icons.post_add_outlined,
                            'Posted ${_formatDate(_item.datePosted)}'),
                        const SizedBox(height: 20),
                        // Posted by
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => OtherUserProfileScreen(
                                  userId: _item.postedBy,
                                  userName: _item.postedByName,
                                ),
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                UserAvatar(
                                  url:
                                      'https://i.pinimg.com/736x/46/79/4a/46794a090f4a6fa7c3585cd6d715219e.jpg',
                                  radius: 20,
                                ),
                                const SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(_item.postedByName,
                                        style: AppTypography.bodyLarge
                                            .copyWith(
                                                fontWeight: FontWeight.w600)),
                                    Text('View profile →',
                                        style: AppTypography.caption.copyWith(
                                            color: AppColors.primary)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        // Comparison button
                        if (_item.type == ItemType.found) ...[
                          SecondaryButton(
                            label: '🔍 Compare with My Lost Item',
                            onPressed: _openComparison,
                          ),
                          const SizedBox(height: 12),
                        ],
                        // CTA buttons
                        if (!_isMyItem && widget.currentUser != null) ...[
                          if (_item.status == ItemStatus.open)
                            PrimaryButton(
                              label: _item.type == ItemType.found
                                  ? 'Claim This Item'
                                  : 'I Found This!',
                              onPressed: _openClaimFlow,
                            )
                          else if (_item.status == ItemStatus.claimed &&
                              _item.claimedBy != widget.currentUser?.id)
                            PrimaryButton(
                              label: '⚠️ Appeal This Claim',
                              onPressed: _openAppealFlow,
                              color: AppColors.warning,
                            ),
                          const SizedBox(height: 12),
                          SecondaryButton(
                            label: '💬 Message ${_item.postedByName.split(' ').first}',
                            onPressed: () async {
                              final conv = await LocalStorageService()
                                  .getOrCreateConversation(
                                _item.postedBy,
                                _item.postedByName,
                                'https://i.pinimg.com/736x/46/79/4a/46794a090f4a6fa7c3585cd6d715219e.jpg',
                              );
                              if (mounted) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ChatScreen(
                                      conversation: conv,
                                      currentUser: widget.currentUser!,
                                    ),
                                  ),
                                );
                              }
                            },
                          ),
                        ],
                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _MetaRow(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text,
              style: AppTypography.bodyMedium
                  .copyWith(color: AppColors.textSecondary)),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────
// COMPARISON SHEET
// ─────────────────────────────────────────────────────────────
class _ComparisonSheet extends StatelessWidget {
  final Item item;

  const _ComparisonSheet({required this.item});

  int _calcConfidence() {
    // Simulated logic: base score randomized around 65%
    return 55 + (item.title.length % 30) + (item.location.length % 15);
  }

  @override
  Widget build(BuildContext context) {
    final confidence = _calcConfidence().clamp(10, 95);
    return Container(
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
          Text('Item Comparison', style: AppTypography.h3),
          const SizedBox(height: 4),
          Text('Comparing found item against your lost report.',
              style: AppTypography.bodyMedium
                  .copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: 24),
          MatchConfidenceBar(percent: confidence),
          const SizedBox(height: 20),
          _CompareRow(label: 'Category', a: item.category, b: item.category),
          _CompareRow(label: 'Location', a: item.location, b: 'Nearby area'),
          _CompareRow(
              label: 'Description',
              a: item.description.length > 40
                  ? '${item.description.substring(0, 40)}…'
                  : item.description,
              b: 'Similar item reported'),
          _CompareRow(
              label: 'Proof', a: 'Uploaded', b: 'Verification pending'),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: confidence >= 60
                  ? AppColors.successLight
                  : AppColors.warningLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  confidence >= 60
                      ? Icons.verified_outlined
                      : Icons.info_outline,
                  color: confidence >= 60
                      ? AppColors.success
                      : AppColors.warning,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    confidence >= 60
                        ? 'High confidence match. Consider claiming this item.'
                        : 'Moderate match. Review carefully before claiming.',
                    style: AppTypography.bodyMedium.copyWith(
                      color: confidence >= 60
                          ? AppColors.success
                          : AppColors.warning,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _CompareRow extends StatelessWidget {
  final String label;
  final String a;
  final String b;

  const _CompareRow({required this.label, required this.a, required this.b});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.overline),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.dangerLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('Lost: $a',
                      style: AppTypography.bodySmall
                          .copyWith(color: AppColors.lostTagText)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.foundTag,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('Found: $b',
                      style: AppTypography.bodySmall
                          .copyWith(color: AppColors.foundTagText)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// CLAIM SHEET
// ─────────────────────────────────────────────────────────────
class _ClaimSheet extends StatefulWidget {
  final Item item;
  final UserProfile currentUser;
  final Function(String note) onClaimed;

  const _ClaimSheet(
      {required this.item, required this.currentUser, required this.onClaimed});

  @override
  State<_ClaimSheet> createState() => _ClaimSheetState();
}

class _ClaimSheetState extends State<_ClaimSheet> {
  final _noteCtrl = TextEditingController();
  bool _hasProof = false;
  bool _saving = false;

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        left: 24,
        right: 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const DragHandle(),
          Text('Claim Item', style: AppTypography.h3),
          const SizedBox(height: 4),
          Text(
              'Provide details to prove this is your item. Security office will verify.',
              style: AppTypography.bodyMedium
                  .copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: 20),
          TextFormField(
            controller: _noteCtrl,
            maxLines: 3,
            style: AppTypography.bodyLarge,
            decoration: const InputDecoration(
              labelText: 'Why is this your item?',
              hintText: 'Describe identifying features only you would know...',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: () {
              setState(() => _hasProof = true);
              Fluttertoast.showToast(
                msg: '📷 Proof image selected (simulated)',
                backgroundColor: AppColors.success,
                textColor: AppColors.background,
              );
            },
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _hasProof ? AppColors.successLight : AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border:
                    Border.all(color: _hasProof ? AppColors.success : AppColors.border),
              ),
              child: Row(
                children: [
                  Icon(
                    _hasProof ? Icons.check_circle : Icons.upload_file_outlined,
                    color:
                        _hasProof ? AppColors.success : AppColors.primary,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    _hasProof ? 'Proof uploaded ✓' : 'Upload Proof of Ownership',
                    style: AppTypography.bodyMedium.copyWith(
                      color:
                          _hasProof ? AppColors.success : AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          PrimaryButton(
            label: 'Submit Claim',
            isLoading: _saving,
            onPressed: _saving
                ? null
                : () async {
                    setState(() => _saving = true);
                    await Future.delayed(const Duration(milliseconds: 600));
                    widget.onClaimed(_noteCtrl.text);
                    if (mounted) Navigator.pop(context);
                  },
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// APPEAL SHEET
// ─────────────────────────────────────────────────────────────
class _AppealSheet extends StatefulWidget {
  final Item item;
  final Function(String note) onAppealed;

  const _AppealSheet({required this.item, required this.onAppealed});

  @override
  State<_AppealSheet> createState() => _AppealSheetState();
}

class _AppealSheetState extends State<_AppealSheet> {
  final _noteCtrl = TextEditingController();
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        left: 24,
        right: 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const DragHandle(),
          Text('Appeal Claim', style: AppTypography.h3),
          const SizedBox(height: 4),
          Text(
              'This item was wrongly claimed? Submit an appeal to the security office.',
              style: AppTypography.bodyMedium
                  .copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: 20),
          TextFormField(
            controller: _noteCtrl,
            maxLines: 4,
            style: AppTypography.bodyLarge,
            decoration: const InputDecoration(
              labelText: 'Reason for Appeal',
              hintText: 'Explain why you believe this item belongs to you...',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 20),
          PrimaryButton(
            label: 'Submit Appeal',
            color: AppColors.warning,
            isLoading: _saving,
            onPressed: _saving
                ? null
                : () async {
                    setState(() => _saving = true);
                    await Future.delayed(const Duration(milliseconds: 600));
                    widget.onAppealed(_noteCtrl.text);
                    if (mounted) Navigator.pop(context);
                  },
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

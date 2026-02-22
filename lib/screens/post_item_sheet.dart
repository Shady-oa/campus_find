// screens/post_item_sheet.dart
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:uuid/uuid.dart';
import '../core/app_colors.dart';
import '../core/app_typography.dart';
import '../models/models.dart';
import '../services/local_storage_service.dart';
import '../widgets/shared_widgets.dart';

class PostItemSheet extends StatefulWidget {
  final UserProfile user;
  final ItemType? initialType;

  const PostItemSheet({super.key, required this.user, this.initialType});

  @override
  State<PostItemSheet> createState() => _PostItemSheetState();
}

class _PostItemSheetState extends State<PostItemSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _dateLostCtrl = TextEditingController();

  ItemType _type = ItemType.lost;
  String _category = 'Electronics';
  bool _saving = false;
  bool _hasProof = false;

  // Sample images assigned randomly
  static const _sampleImages = [
    'https://i.pinimg.com/736x/94/86/d5/9486d5631c6a578aab3d057fd5a92cb6.jpg',
    'https://i.pinimg.com/1200x/90/e8/44/90e84406adbfccb1081b59bc783c8148.jpg',
    'https://i.pinimg.com/736x/70/6a/60/706a600d81f0fb3e4fc9674bc82e4c48.jpg',
    'https://i.pinimg.com/1200x/98/86/0a/98860a4deae1ca52180044d5e89e6eef.jpg',
    'https://i.pinimg.com/1200x/f2/db/d9/f2dbd929620e923c53487649a8772db6.jpg',
    'https://i.pinimg.com/1200x/99/de/7a/99de7a31693248c1a9e4dec4c3801341.jpg',
    'https://i.pinimg.com/1200x/14/57/4e/14574e6fd27aadf84f2b681d7ce6764c.jpg',
    'https://i.pinimg.com/1200x/69/3f/73/693f73414ea9c19805bc52726c557276.jpg',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialType != null) _type = widget.initialType!;
    _dateLostCtrl.text = DateTime.now().toString().split(' ')[0];
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _locationCtrl.dispose();
    _dateLostCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_type == ItemType.lost && !_hasProof) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please upload proof of ownership for lost items.'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }
    setState(() => _saving = true);
    await Future.delayed(const Duration(milliseconds: 700));
    final img = _sampleImages[DateTime.now().millisecond % _sampleImages.length];
    final item = Item(
      id: const Uuid().v4(),
      type: _type,
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      category: _category,
      location: _locationCtrl.text.trim(),
      datePosted: DateTime.now().toIso8601String(),
      dateLostFound: _dateLostCtrl.text,
      imageUrl: img,
      proofImagePath: _hasProof ? 'local_proof_placeholder.jpg' : null,
      postedBy: widget.user.id,
      postedByName: widget.user.name,
    );
    await LocalStorageService().addItem(item);
    Fluttertoast.showToast(
      msg: '✅ Item posted successfully!',
      backgroundColor: AppColors.success,
      textColor: AppColors.background,
    );
    if (mounted) Navigator.pop(context);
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
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const DragHandle(),
              Text('Post an Item', style: AppTypography.h3),
              const SizedBox(height: 6),
              Text('Help others find or reclaim their belongings.',
                  style: AppTypography.bodyMedium
                      .copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: 20),

              // Type toggle
              Row(
                children: [
                  Expanded(
                    child: _TypeButton(
                      label: '🔴  Lost',
                      selected: _type == ItemType.lost,
                      onTap: () => setState(() => _type = ItemType.lost),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _TypeButton(
                      label: '🔵  Found',
                      selected: _type == ItemType.found,
                      onTap: () => setState(() => _type = ItemType.found),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Title
              TextFormField(
                controller: _titleCtrl,
                style: AppTypography.bodyLarge,
                decoration: const InputDecoration(
                  labelText: 'Item Title',
                  hintText: 'e.g. Blue HP Laptop',
                  prefixIcon: Icon(Icons.title, color: AppColors.primary, size: 20),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 14),

              // Description
              TextFormField(
                controller: _descCtrl,
                style: AppTypography.bodyLarge,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'Describe the item in detail...',
                  alignLabelWithHint: true,
                  prefixIcon: Padding(
                    padding: EdgeInsets.only(bottom: 42),
                    child: Icon(Icons.description_outlined,
                        color: AppColors.primary, size: 20),
                  ),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 14),

              // Category dropdown
              DropdownButtonFormField<String>(
                value: _category,
                style: AppTypography.bodyLarge,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  prefixIcon: Icon(Icons.category_outlined,
                      color: AppColors.primary, size: 20),
                ),
                items: kCategories
                    .where((c) => c != 'All')
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _category = v!),
              ),
              const SizedBox(height: 14),

              // Location
              TextFormField(
                controller: _locationCtrl,
                style: AppTypography.bodyLarge,
                decoration: const InputDecoration(
                  labelText: 'Location',
                  hintText: 'Where was it lost/found?',
                  prefixIcon: Icon(Icons.location_on_outlined,
                      color: AppColors.primary, size: 20),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 14),

              // Date
              TextFormField(
                controller: _dateLostCtrl,
                style: AppTypography.bodyLarge,
                decoration: const InputDecoration(
                  labelText: 'Date Lost/Found',
                  prefixIcon: Icon(Icons.calendar_today_outlined,
                      color: AppColors.primary, size: 20),
                ),
                readOnly: true,
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                  );
                  if (picked != null) {
                    _dateLostCtrl.text = picked.toString().split(' ')[0];
                  }
                },
              ),
              const SizedBox(height: 16),

              // Proof upload (only for lost)
              if (_type == ItemType.lost) ...[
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
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _hasProof
                          ? AppColors.successLight
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _hasProof ? AppColors.success : AppColors.border,
                        style: BorderStyle.solid,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _hasProof
                              ? Icons.check_circle
                              : Icons.upload_file_outlined,
                          color: _hasProof
                              ? AppColors.success
                              : AppColors.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                  _hasProof
                                      ? 'Proof uploaded'
                                      : 'Upload Proof of Ownership *',
                                  style: AppTypography.bodyLarge.copyWith(
                                    color: _hasProof
                                        ? AppColors.success
                                        : AppColors.textPrimary,
                                    fontWeight: FontWeight.w600,
                                  )),
                              Text(
                                'Receipt, purchase photo, or personal image',
                                style: AppTypography.caption,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              PrimaryButton(
                label: _saving ? '' : 'Post Item',
                onPressed: _saving ? null : _submit,
                isLoading: _saving,
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

class _TypeButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TypeButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: AppTypography.buttonMedium.copyWith(
              color: selected ? AppColors.background : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

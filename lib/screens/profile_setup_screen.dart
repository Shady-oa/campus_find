// screens/profile_setup_screen.dart
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:uuid/uuid.dart';
import '../core/app_colors.dart';
import '../core/app_typography.dart';
import '../models/models.dart';
import '../services/local_storage_service.dart';
import '../widgets/shared_widgets.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _courseCtrl = TextEditingController();
  final _studentIdCtrl = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _courseCtrl.dispose();
    _studentIdCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    await Future.delayed(const Duration(milliseconds: 600));

    final profile = UserProfile(
      id: const Uuid().v4(),
      name: _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      course: _courseCtrl.text.trim(),
      studentId: _studentIdCtrl.text.trim(),
    );
    await LocalStorageService().saveUserProfile(profile);
    await LocalStorageService().setLoggedIn(true);

    Fluttertoast.showToast(
      msg: '🎉 Account created! Welcome, ${profile.name}',
      backgroundColor: AppColors.success,
      textColor: AppColors.background,
      toastLength: Toast.LENGTH_LONG,
    );

    if (mounted) Navigator.pushReplacementNamed(context, '/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 32),
              // Avatar preview
              Center(
                child: Stack(
                  children: [
                    UserAvatar(
                      url:
                          'https://i.pinimg.com/736x/46/79/4a/46794a090f4a6fa7c3585cd6d715219e.jpg',
                      radius: 44,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: AppColors.background, width: 2),
                        ),
                        child: const Icon(Icons.edit,
                            size: 14, color: AppColors.background),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text('Set Up Your Profile', style: AppTypography.h3),
              const SizedBox(height: 6),
              Text('Help your peers identify you.',
                  style: AppTypography.bodyMedium
                      .copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: 28),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    _Field(
                      controller: _nameCtrl,
                      label: 'Full Name',
                      hint: 'e.g. Alice Mwangi',
                      icon: Icons.person_outline,
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    _Field(
                      controller: _emailCtrl,
                      label: 'Email Address',
                      hint: 'e.g. alice@kisiiuniversity.ac.ke',
                      icon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      validator: (v) => v == null || !v.contains('@')
                          ? 'Enter a valid email'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    _Field(
                      controller: _courseCtrl,
                      label: 'Course / Programme',
                      hint: 'e.g. BSc Computer Science',
                      icon: Icons.school_outlined,
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    _Field(
                      controller: _studentIdCtrl,
                      label: 'Student ID',
                      hint: 'e.g. CS/2021/0042',
                      icon: Icons.badge_outlined,
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 32),
                    PrimaryButton(
                      label: 'Create Account',
                      onPressed: _saving ? null : _save,
                      isLoading: _saving,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;

  const _Field({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.keyboardType,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      style: AppTypography.bodyLarge,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
      ),
    );
  }
}

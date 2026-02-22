// screens/login_screen.dart
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../core/app_colors.dart';
import '../core/app_typography.dart';
import '../core/theme.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background
          CachedNetworkImage(
            imageUrl:
                'https://kisiiuniversity.ac.ke/storage/sliders/images/JtUd9ZYe6BJvQbop81TUN4HpUfOf1S8JXnxLvY5K.jpg',
            fit: BoxFit.cover,
            errorWidget: (_, __, ___) => Container(color: AppColors.primaryDark),
          ),
          Container(color: AppColors.darkOverlay),
          // Content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                children: [
                  const Spacer(flex: 2),
                  // Logo
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(Icons.search_rounded,
                        size: 44, color: AppColors.primary),
                  ),
                  const SizedBox(height: 20),
                  Text('Campus Find',
                      style:
                          AppTypography.h2.copyWith(color: AppColors.background)),
                  const SizedBox(height: 10),
                  Text(
                    'Your campus lost & found.\nNever lose something for good again.',
                    style: AppTypography.bodyLarge
                        .copyWith(color: AppColors.background.withOpacity(0.85)),
                    textAlign: TextAlign.center,
                  ),
                  const Spacer(flex: 3),
                  // Google sign-in button
                  _GoogleSignInButton(
                    onTap: () {
                      Fluttertoast.showToast(
                        msg: 'Signing in with Google...',
                        backgroundColor: AppColors.textPrimary,
                        textColor: AppColors.background,
                      );
                      Navigator.pushReplacementNamed(context, '/profile-setup');
                    },
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'By continuing you agree to our Terms of Service\nand Privacy Policy',
                    style: AppTypography.bodySmall
                        .copyWith(color: AppColors.background.withOpacity(0.6)),
                    textAlign: TextAlign.center,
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

class _GoogleSignInButton extends StatelessWidget {
  final VoidCallback onTap;

  const _GoogleSignInButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppShadows.button,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Google G icon (simulated with colored letters)
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              child: Text(
                'G',
                style: AppTypography.buttonLarge.copyWith(
                  color: const Color(0xFF4285F4),
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text('Continue with Google',
                style:
                    AppTypography.buttonLarge.copyWith(color: AppColors.textPrimary)),
          ],
        ),
      ),
    );
  }
}

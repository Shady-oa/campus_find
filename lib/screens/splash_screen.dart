// screens/splash_screen.dart
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../core/app_colors.dart';
import '../core/app_typography.dart';
import '../services/local_storage_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fadeAnim;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200));
    _fadeAnim = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _ctrl, curve: const Interval(0, 0.6)));
    _scaleAnim = Tween<double>(begin: 0.85, end: 1).animate(
        CurvedAnimation(parent: _ctrl, curve: Curves.easeOutBack));
    _ctrl.forward();
    _navigate();
  }

  Future<void> _navigate() async {
    // Seed data on first launch
    await LocalStorageService().seedIfNeeded();
    await Future.delayed(const Duration(milliseconds: 2500));
    if (!mounted) return;
    final loggedIn = await LocalStorageService().isLoggedIn();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, loggedIn ? '/home' : '/login');
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background image
          CachedNetworkImage(
            imageUrl:
                'https://kisiiuniversity.ac.ke/storage/public/static/photos/OGFGts508mhGb8DVjfNYBRrtZFURFn2argEhnbdA.jpg',
            fit: BoxFit.cover,
            errorWidget: (_, __, ___) =>
                Container(color: AppColors.primary),
          ),
          // Dark overlay
          Container(color: AppColors.darkOverlay),
          // Content
          FadeTransition(
            opacity: _fadeAnim,
            child: ScaleTransition(
              scale: _scaleAnim,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo
                  Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Icon(Icons.search_rounded,
                        size: 52, color: AppColors.primary),
                  ),
                  const SizedBox(height: 24),
                  Text('Campus Find',
                      style: AppTypography.h1
                          .copyWith(color: AppColors.background)),
                  const SizedBox(height: 8),
                  Text('Lost something? We\'ll help you find it.',
                      style: AppTypography.bodyLarge
                          .copyWith(color: AppColors.background.withOpacity(0.8)),
                      textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
          // Loading indicator
          Positioned(
            bottom: 60,
            left: 0,
            right: 0,
            child: FadeTransition(
              opacity: _fadeAnim,
              child: Column(
                children: [
                  const SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(
                      color: AppColors.background,
                      strokeWidth: 2.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text('Kisii University',
                      style: AppTypography.caption
                          .copyWith(color: AppColors.background.withOpacity(0.6))),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

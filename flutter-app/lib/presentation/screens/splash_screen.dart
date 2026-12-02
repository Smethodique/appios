import 'package:flutter/material.dart';
// Nassreddin — shared forest logo mark.
import 'package:medcin_app/presentation/widgets/app_logo.dart';
import 'package:medcin_app/core/theme/app_tokens.dart';
import 'package:medcin_app/presentation/providers/auth_provider.dart';

// Nassreddin — colours ported to the DrImane design tokens (app_tokens.dart);
// layout and logic unchanged.

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _check();
    });
  }

  Future<void> _check() async {
    await AuthProvider.instance.checkAuthStatus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: Stack(
        children: [
          Positioned(
            top: -80,
            right: -90,
            child: Container(
              width: 360,
              height: 360,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [AppColors.glowSageSoft, Colors.transparent],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -70,
            left: -80,
            child: Container(
              width: 320,
              height: 320,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [AppColors.glowAmberSoft, Colors.transparent],
                ),
              ),
            ),
          ),
          // Nassreddin — const: the whole block is compile-time now.
          const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Nassreddin — forest mark instead of the brown logo square.
                AppLogoMark(size: 120, radius: 28),
                SizedBox(height: 40),
                SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: AppColors.sage,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
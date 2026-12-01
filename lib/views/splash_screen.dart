import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/network/api_client.dart';
import '../core/routes/api_routes.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../widgets/main_navigation_screen.dart';
import 'market_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _rotateController;
  late AnimationController _entranceController;
  late AnimationController _loaderController;

  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  static const Color _background = Color(0xFF101114);
  static const Color _orange = Color(0xFFF7931A);
  static const Color _cyan = Color(0xFF00D4FF);

  @override
  void initState() {
    super.initState();

    _initializeAnimations();
    _startSplash();
  }

  void _initializeAnimations() {
    // Logo pulse animation
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);

    // Orbit rotation
    _rotateController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();

    // Entrance animation
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOut,
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.18), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _entranceController,
            curve: Curves.easeOutCubic,
          ),
        );

    // Loader animation
    _loaderController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat();

    _entranceController.forward();
  }

  Future<void> _startSplash() async {
    final authViewModel = context.read<AuthViewModel>();

    bool isLoggedIn = false;

    try {
      final results = await Future.wait([
        authViewModel.checkAuthStatus(),
        Future.delayed(const Duration(milliseconds: 2200)),
      ]);

      isLoggedIn = results[0] as bool;
    } catch (e) {
      debugPrint('Splash authentication error: $e');
    }

    if (!mounted) return;
    if (isLoggedIn) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => MainNavigationScreen(
            apiClient: context.read<ApiClient>(),
            marketScreen: const MarketScreen(),
          ),
        ),
        (route) => false,
      );
    } else {
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.login,
        (route) => false,
      );
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _rotateController.dispose();
    _entranceController.dispose();
    _loaderController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: Stack(
        children: [
          // Background glow
          Positioned(
            top: -150,
            right: -130,
            child: _buildGlow(
              size: 350,
              color: _orange.withValues(alpha: 0.12),
            ),
          ),

          Positioned(
            bottom: -180,
            left: -150,
            child: _buildGlow(size: 350, color: _cyan.withValues(alpha: 0.07)),
          ),

          // Main content
          SafeArea(
            child: Center(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildLogo(),

                      const SizedBox(height: 34),

                      _buildAppName(),

                      const SizedBox(height: 10),

                      _buildSubtitle(),

                      const SizedBox(height: 65),

                      _buildLoader(),

                      const SizedBox(height: 18),

                      _buildLoadingText(),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Bottom version
          Positioned(
            bottom: 25,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                'POWERED BY CRYPTOLENS',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.25),
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Background glow
  Widget _buildGlow({required double size, required Color color}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
      ),
    );
  }

  // Animated crypto logo
  Widget _buildLogo() {
    return AnimatedBuilder(
      animation: Listenable.merge([_pulseController, _rotateController]),
      builder: (context, child) {
        final scale = 1 + (_pulseController.value * 0.045);

        return Transform.scale(
          scale: scale,
          child: SizedBox(
            width: 155,
            height: 155,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Outer glow
                Container(
                  width: 145,
                  height: 145,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: _orange.withValues(
                          alpha: 0.08 + (_pulseController.value * 0.10),
                        ),
                        blurRadius: 45,
                        spreadRadius: 8,
                      ),
                    ],
                  ),
                ),

                // Outer rotating ring
                Transform.rotate(
                  angle: _rotateController.value * 2 * math.pi,
                  child: Container(
                    width: 132,
                    height: 132,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _orange.withValues(alpha: 0.20),
                        width: 1.2,
                      ),
                    ),
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: _orange,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: _orange.withValues(alpha: 0.7),
                              blurRadius: 12,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Inner logo background
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        const Color(0xFF29231B),
                        const Color(0xFF191817),
                      ],
                    ),
                    border: Border.all(
                      color: _orange.withValues(alpha: 0.45),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _orange.withValues(alpha: 0.12),
                        blurRadius: 25,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Image.asset(
                      'assets/images/img_1.png',
                      width: 80,
                      height: 80,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.high,
                    ),
                  ),
                ),

                // Small cyan indicator
                Positioned(
                  right: 12,
                  bottom: 20,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: _cyan,
                      shape: BoxShape.circle,
                      border: Border.all(color: _background, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: _cyan.withValues(alpha: 0.6),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // App name
  Widget _buildAppName() {
    return ShaderMask(
      shaderCallback: (bounds) {
        return const LinearGradient(
          colors: [Colors.white, Color(0xFFFFC477), _orange],
        ).createShader(bounds);
      },
      child: const Text(
        'CryptoLens',
        style: TextStyle(
          color: Colors.white,
          fontSize: 34,
          fontWeight: FontWeight.w900,
          letterSpacing: -1.2,
        ),
      ),
    );
  }

  // Subtitle
  Widget _buildSubtitle() {
    return Text(
      'Explore the crypto universe.',
      style: TextStyle(
        color: Colors.white.withValues(alpha: 0.48),
        fontSize: 13,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
      ),
    );
  }

  // Three-dot animated loader
  Widget _buildLoader() {
    return AnimatedBuilder(
      animation: _loaderController,
      builder: (context, child) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(3, (index) {
            final progress = (_loaderController.value - (index * 0.20)) % 1.0;

            final value = (math.sin(progress * 2 * math.pi) + 1) / 2;

            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 5),
              width: 7 + (value * 3),
              height: 7 + (value * 3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Color.lerp(
                  _orange.withValues(alpha: 0.35),
                  _orange,
                  value,
                ),
                boxShadow: [
                  BoxShadow(
                    color: _orange.withValues(alpha: value * 0.4),
                    blurRadius: 10,
                  ),
                ],
              ),
            );
          }),
        );
      },
    );
  }

  // Loading text
  Widget _buildLoadingText() {
    return Text(
      'SECURELY INITIALIZING',
      style: TextStyle(
        color: Colors.white.withValues(alpha: 0.35),
        fontSize: 9,
        fontWeight: FontWeight.w700,
        letterSpacing: 2,
      ),
    );
  }
}

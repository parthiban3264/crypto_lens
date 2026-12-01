import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../core/network/api_client.dart';
import '../views/profile_screen.dart';
import '../views/watchlist_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  final ApiClient apiClient;
  final Widget marketScreen;

  const MainNavigationScreen({
    super.key,
    required this.apiClient,
    required this.marketScreen,
  });

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const _NavItem(this.icon, this.activeIcon, this.label);
}

class _MainNavigationScreenState extends State<MainNavigationScreen>
    with TickerProviderStateMixin {
  int selectedIndex = 1;

  static const Color background = Color(0xFF101114);
  static const Color navColor = Color(0xFF1B1D22);
  static const Color orange = Color(0xFFF7931A);

  static const double barHeight = 64;
  static const double bubbleLift = 22;
  static const double bubbleSize = 46;

  static const List<_NavItem> items = [
    _NavItem(
      Icons.bookmark_border_rounded,
      Icons.bookmark_rounded,
      'Watchlist',
    ),
    _NavItem(
      Icons.candlestick_chart_outlined,
      Icons.candlestick_chart_rounded,
      'Market',
    ),
    _NavItem(Icons.person_outline_rounded, Icons.person_rounded, 'Profile'),
  ];

  static final SpringDescription spring = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 320,
    ratio: 0.82,
  );

  late final List<Widget> screens;
  late final AnimationController position;
  late final AnimationController contentController;
  late final Animation<double> contentFade;

  @override
  void initState() {
    super.initState();

    screens = [
      WatchlistScreen(apiClient: context.read<ApiClient>()),
      widget.marketScreen,
      const ProfileScreen(),
    ];

    position = AnimationController.unbounded(
      vsync: this,
      value: selectedIndex.toDouble(),
    );

    contentController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
      value: 1,
    );

    contentFade = Tween<double>(begin: 0.75, end: 1).animate(
      CurvedAnimation(parent: contentController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    position.dispose();
    contentController.dispose();
    super.dispose();
  }

  void onItemSelected(int index) {
    if (selectedIndex == index) return;

    HapticFeedback.selectionClick();

    setState(() {
      selectedIndex = index;
    });

    position.animateWith(
      SpringSimulation(
        spring,
        position.value,
        index.toDouble(),
        position.velocity,
      ),
    );

    contentController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: FadeTransition(
        opacity: contentFade,
        child: IndexedStack(index: selectedIndex, children: screens),
      ),
      bottomNavigationBar: buildBottomNavigation(),
    );
  }

  // BOTTOM NAVIGATION
  Widget buildBottomNavigation() {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
        child: SizedBox(
          height: barHeight + bubbleLift,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final slot = constraints.maxWidth / 3;

              return AnimatedBuilder(
                animation: position,
                builder: (context, child) {
                  final pos = position.value.clamp(0.0, 2.0);
                  final notchX = slot * (pos + 0.5);

                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // Navigation background
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        height: barHeight,
                        child: CustomPaint(
                          painter: NavBarPainter(
                            notchX: notchX,
                            fill: navColor,
                            border: Colors.white.withValues(alpha: 0.08),
                          ),
                        ),
                      ),

                      // Icons and labels
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        height: barHeight,
                        child: Row(
                          children: [
                            for (int i = 0; i < items.length; i++)
                              Expanded(child: buildBarItem(i, pos)),
                          ],
                        ),
                      ),

                      // Floating active bubble
                      Positioned(
                        left: notchX - bubbleSize / 2,
                        top: 0,
                        width: bubbleSize,
                        height: bubbleSize,
                        child: IgnorePointer(child: buildBubble()),
                      ),

                      // Full touch areas
                      Positioned.fill(
                        child: Row(
                          children: [
                            for (int i = 0; i < items.length; i++)
                              Expanded(
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => onItemSelected(i),
                                  child: const SizedBox.expand(),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  // SIDE ICONS AND LABELS
  Widget buildBarItem(int index, double pos) {
    final distance = (pos - index).abs();
    final progress = (1 - distance).clamp(0.0, 1.0);

    final iconOpacity = (1 - progress).clamp(0.0, 1.0);
    final iconScale = 1 - (0.15 * progress);

    final isSelected = selectedIndex == index;

    return SizedBox(
      height: barHeight,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          const SizedBox(height: 13),

          // Icon moved slightly down
          Transform.scale(
            scale: iconScale,
            child: Opacity(
              opacity: iconOpacity,
              child: Icon(items[index].icon, size: 20, color: Colors.white60),
            ),
          ),

          const SizedBox(height: 5),

          // Label
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 220),
            style: TextStyle(
              color: isSelected ? orange : Colors.white54,
              fontSize: 10,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              letterSpacing: 0.2,
            ),
            child: Text(items[index].label),
          ),

          const SizedBox(height: 7),
        ],
      ),
    );
  }

  // FLOATING CENTER BUTTON
  Widget buildBubble() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFB347), Color(0xFFF7931A)],
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.30),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: orange.withValues(alpha: 0.35),
            blurRadius: 17,
            spreadRadius: 1,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          switchInCurve: Curves.easeOutBack,
          transitionBuilder: (child, animation) {
            return ScaleTransition(
              scale: animation,
              child: FadeTransition(opacity: animation, child: child),
            );
          },
          child: Icon(
            items[selectedIndex].activeIcon,
            key: ValueKey(selectedIndex),
            size: 24,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

// CUSTOM CURVED NAVIGATION BAR
class NavBarPainter extends CustomPainter {
  final double notchX;
  final Color fill;
  final Color border;

  NavBarPainter({
    required this.notchX,
    required this.fill,
    required this.border,
  });

  static const double radius = 25;
  static const double notchHalfWidth = 43;
  static const double notchDepth = 26;

  Path buildPath(Size size) {
    final width = size.width;
    final height = size.height;
    final r = radius;

    final left = math.max(
      r + notchHalfWidth,
      math.min(width - r - notchHalfWidth, notchX),
    );

    final startX = left - notchHalfWidth;
    final endX = left + notchHalfWidth;

    final path = Path()
      ..moveTo(0, r)
      ..quadraticBezierTo(0, 0, r, 0)
      ..lineTo(startX, 0)
      // Smooth left curve
      ..cubicTo(
        left - notchHalfWidth * 0.45,
        0,
        left - notchHalfWidth * 0.55,
        notchDepth,
        left,
        notchDepth,
      )
      // Smooth right curve
      ..cubicTo(
        left + notchHalfWidth * 0.55,
        notchDepth,
        left + notchHalfWidth * 0.45,
        0,
        endX,
        0,
      )
      ..lineTo(width - r, 0)
      ..quadraticBezierTo(width, 0, width, r)
      ..lineTo(width, height - r)
      ..quadraticBezierTo(width, height, width - r, height)
      ..lineTo(r, height)
      ..quadraticBezierTo(0, height, 0, height - r)
      ..close();

    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final path = buildPath(size);

    canvas.drawShadow(path, Colors.black.withValues(alpha: 0.55), 12, false);

    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color.lerp(fill, Colors.white, 0.025)!, fill],
        ).createShader(Offset.zero & size),
    );

    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = border,
    );
  }

  @override
  bool shouldRepaint(covariant NavBarPainter oldDelegate) {
    return oldDelegate.notchX != notchX ||
        oldDelegate.fill != fill ||
        oldDelegate.border != border;
  }
}

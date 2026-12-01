import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_colors.dart';
import '../core/network/api_client.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../widgets/main_navigation_screen.dart';
import 'market_screen.dart';
import 'otp_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  static final RegExp _emailRegex = RegExp(
    r'^[\w\-.]+@([\w\-]+\.)+[\w\-]{2,}$',
  );

  final TextEditingController emailController = TextEditingController();
  final FocusNode emailFocusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();

  late final AnimationController _entranceController;
  late final AnimationController _floatController;
  late final AnimationController _shakeController;
  late final AnimationController _readyController; // Continue button state
  late final AnimationController _shineController; // one-shot light sweep

  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;
  late final Animation<double> _cardFadeAnimation;
  late final Animation<Offset> _cardSlideAnimation;
  late final Animation<double> _floatAnimation;

  bool _isFocused = false;
  bool _isValid = false;
  bool _fieldError = false;

  @override
  void initState() {
    super.initState();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat(reverse: true);

    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );

    _readyController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );

    _shineController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.0, 0.7, curve: Curves.easeOutCubic),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(_fadeAnimation);

    _cardFadeAnimation = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.3, 1.0, curve: Curves.easeOutCubic),
    );

    _cardSlideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(_cardFadeAnimation);

    _floatAnimation = Tween<double>(begin: -7, end: 7).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOutSine),
    );

    emailFocusNode.addListener(() {
      if (!mounted) return;

      setState(() => _isFocused = emailFocusNode.hasFocus);

      // Keep the whole card (button, Google, footer) reachable
      // once the keyboard is up.
      if (emailFocusNode.hasFocus) _scrollToBottomSoon();
    });

    emailController.addListener(_onEmailChanged);

    _entranceController.forward();
  }

  void _onEmailChanged() {
    final valid = _emailRegex.hasMatch(emailController.text.trim());

    if (valid != _isValid) {
      if (valid) {
        _readyController.forward();
        _shineController.forward(from: 0);
        HapticFeedback.selectionClick();
      } else {
        _readyController.reverse();
      }
    }

    setState(() {
      _isValid = valid;
      _fieldError = false;
    });
  }

  void _scrollToBottomSoon() {
    Future.delayed(const Duration(milliseconds: 320), () {
      if (!mounted || !_scrollController.hasClients) return;

      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
      );
    });
  }

  // --------------------------------------------------
  // VALIDATION
  // --------------------------------------------------

  void _showFieldFailure(String title, String message) {
    HapticFeedback.mediumImpact();

    setState(() => _fieldError = true);
    _shakeController.forward(from: 0);

    AppSnack.show(context, title: title, message: message);
  }

  bool _validateEmail() {
    final email = emailController.text.trim();

    if (email.isEmpty) {
      _showFieldFailure('Email required', 'Please enter your email address.');
      return false;
    }

    if (!_emailRegex.hasMatch(email)) {
      _showFieldFailure(
        'Invalid email',
        'Enter a valid address, like name@example.com.',
      );
      return false;
    }

    return true;
  }

  // --------------------------------------------------
  // EMAIL OTP LOGIN
  // --------------------------------------------------

  Future<void> sendOtp() async {
    if (!_validateEmail()) return;

    final email = emailController.text.trim();

    emailFocusNode.unfocus();

    final viewModel = context.read<AuthViewModel>();

    if (viewModel.isLoading) return;

    await viewModel.sendOtp(email);

    if (!mounted) return;

    if (viewModel.otpSent) {
      Navigator.push(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 450),
          reverseTransitionDuration: const Duration(milliseconds: 350),
          pageBuilder: (_, _, _) => OtpScreen(email: email),
          transitionsBuilder: (_, animation, _, child) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            );

            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.08, 0),
                  end: Offset.zero,
                ).animate(curved),
                child: child,
              ),
            );
          },
        ),
      );
    } else if (viewModel.errorMessage != null) {
      AppSnack.show(
        context,
        title: 'Couldn\'t send code',
        message: viewModel.errorMessage!,
      );
    }
  }

  // --------------------------------------------------
  // GOOGLE LOGIN
  // --------------------------------------------------

  Future<void> googleLogin() async {
    setState(() => _fieldError = false);

    emailFocusNode.unfocus();

    final viewModel = context.read<AuthViewModel>();

    final success = await viewModel.loginWithGoogle();

    if (!mounted) return;

    if (success) {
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
    } else if (viewModel.errorMessage != null) {
      AppSnack.show(
        context,
        title: 'Google sign-in failed',
        message: viewModel.errorMessage!,
      );
    }
  }

  @override
  void dispose() {
    emailController.removeListener(_onEmailChanged);

    _entranceController.dispose();
    _floatController.dispose();
    _shakeController.dispose();
    _readyController.dispose();
    _shineController.dispose();

    _scrollController.dispose();
    emailController.dispose();
    emailFocusNode.dispose();

    super.dispose();
  }

  // --------------------------------------------------
  // BUILD
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // BACKGROUND
          Positioned.fill(child: Container(color: AppColors.background)),

          // TOP RIGHT BLURRED ORANGE GLOW
          Positioned(
            top: -145,
            right: -135,
            child: RepaintBoundary(
              child: _buildGlow(
                size: 330,
                color: AppColors.bitcoinOrange.withValues(alpha: 0.24),
              ),
            ),
          ),

          // BOTTOM LEFT SUBTLE GLOW
          Positioned(
            bottom: -180,
            left: -160,
            child: RepaintBoundary(
              child: _buildGlow(
                size: 300,
                color: AppColors.cyberCyan.withValues(alpha: 0.08),
              ),
            ),
          ),

          // MAIN CONTENT (always fully scrollable, nothing is hidden)
          SafeArea(
            child: Consumer<AuthViewModel>(
              builder: (context, viewModel, _) {
                return LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      controller: _scrollController,
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                      padding: const EdgeInsets.fromLTRB(18, 10, 18, 24),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: math.max(0, constraints.maxHeight - 38),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // HEADER + HERO
                            FadeTransition(
                              opacity: _fadeAnimation,
                              child: SlideTransition(
                                position: _slideAnimation,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    _buildHeader(),
                                    const SizedBox(height: 2),
                                    _buildHero(),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(height: 12),

                            // LOGIN CARD + FOOTER
                            FadeTransition(
                              opacity: _cardFadeAnimation,
                              child: SlideTransition(
                                position: _cardSlideAnimation,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    _buildLoginCard(viewModel),
                                    const SizedBox(height: 22),
                                    _buildSecurityFooter(),
                                    const SizedBox(height: 12),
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
              },
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // BACKGROUND GLOW
  // --------------------------------------------------

  Widget _buildGlow({required double size, required Color color}) {
    return ImageFiltered(
      imageFilter: ImageFilter.blur(sigmaX: 75, sigmaY: 75),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      ),
    );
  }

  // --------------------------------------------------
  // HEADER
  // --------------------------------------------------

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 39,
              height: 39,
              decoration: BoxDecoration(
                color: AppColors.bitcoinOrange.withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(13),
                border: Border.all(
                  color: AppColors.bitcoinOrange.withValues(alpha: 0.25),
                ),
              ),
              child: const Icon(
                Icons.currency_bitcoin_rounded,
                color: AppColors.bitcoinOrange,
                size: 25,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'CRYPTOLENS',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          decoration: BoxDecoration(
            color: AppColors.bullishGreen.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: AppColors.bullishGreen.withValues(alpha: 0.22),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: AppColors.bullishGreen,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.bullishGreen.withValues(alpha: 0.6),
                      blurRadius: 7,
                      spreadRadius: 1,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 7),
              const Text(
                'LIVE MARKET',
                style: TextStyle(
                  color: AppColors.bullishGreen,
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(width: 5),
              Icon(
                Icons.bolt_rounded,
                size: 12,
                color: AppColors.bullishGreen.withValues(alpha: 0.9),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // HERO ILLUSTRATION
  // --------------------------------------------------

  Widget _buildHero() {
    return SizedBox(
      height: 240,
      child: AnimatedBuilder(
        animation: _floatAnimation,
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(0, _floatAnimation.value),
            child: child,
          );
        },
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Outer glow
            Container(
              width: 205,
              height: 205,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.bitcoinOrange.withValues(alpha: 0.035),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.bitcoinOrange.withValues(alpha: 0.10),
                    blurRadius: 75,
                    spreadRadius: 12,
                  ),
                ],
              ),
            ),

            // Main illustration
            Image.asset(
              'assets/images/img_1.png',
              width: 220,
              height: 220,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(
                  Icons.currency_bitcoin_rounded,
                  color: AppColors.bitcoinOrange,
                  size: 110,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // LOGIN CARD
  // --------------------------------------------------

  Widget _buildLoginCard(AuthViewModel viewModel) {
    return Container(
      // Gradient hairline border
      padding: const EdgeInsets.all(1.2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.bitcoinOrange.withValues(alpha: 0.50),
            AppColors.borderSubtle.withValues(alpha: 0.70),
            AppColors.borderSubtle.withValues(alpha: 0.25),
          ],
          stops: const [0.0, 0.35, 1.0],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 40,
            offset: const Offset(0, 18),
          ),
          BoxShadow(
            color: AppColors.bitcoinOrange.withValues(alpha: 0.06),
            blurRadius: 50,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26.8),
        child: Stack(
          children: [
            Positioned.fill(child: Container(color: AppColors.surface)),

            // Soft light in the top-right corner of the card
            Positioned(
              top: -80,
              right: -60,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.bitcoinOrange.withValues(alpha: 0.16),
                      AppColors.bitcoinOrange.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // CARD HEADER
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppColors.bitcoinOrange.withValues(alpha: 0.28),
                              AppColors.bitcoinOrange.withValues(alpha: 0.08),
                            ],
                          ),
                          border: Border.all(
                            color: AppColors.bitcoinOrange.withValues(
                              alpha: 0.30,
                            ),
                          ),
                        ),
                        child: const Icon(
                          Icons.fingerprint_rounded,
                          color: AppColors.bitcoinOrange,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Get started',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                              ),
                            ),
                            SizedBox(height: 1),
                            Text(
                              'Enter your email to continue securely.',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                                height: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // EMAIL LABEL + VALID INDICATOR
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      // const Row(
                      //   children: [
                      //     Text(
                      //       'Email address',
                      //       style: TextStyle(
                      //         color: AppColors.textPrimary,
                      //         fontSize: 12.5,
                      //         fontWeight: FontWeight.w700,
                      //       ),
                      //     ),
                      //     SizedBox(width: 3),
                      //     Text(
                      //       '*',
                      //       style: TextStyle(
                      //         color: AppColors.bearishRed,
                      //         fontSize: 13,
                      //       ),
                      //     ),
                      //   ],
                      // ),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        transitionBuilder: (child, anim) => FadeTransition(
                          opacity: anim,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0.15, 0),
                              end: Offset.zero,
                            ).animate(anim),
                            child: child,
                          ),
                        ),
                        child: _isValid
                            ? const Row(
                                key: ValueKey('valid'),
                                children: [
                                  Icon(
                                    Icons.check_circle_rounded,
                                    size: 14,
                                    color: AppColors.bullishGreen,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'Looks good',
                                    style: TextStyle(
                                      color: AppColors.bullishGreen,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              )
                            : const SizedBox(
                                key: ValueKey('empty'),
                                height: 14,
                              ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // EMAIL FIELD
                  _buildEmailField(enabled: !viewModel.isLoading),

                  const SizedBox(height: 10),

                  // HELPER
                  const Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 13,
                        color: AppColors.textMuted,
                      ),
                      SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'We\'ll send a verification code to this email.',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 11.5,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // CONTINUE BUTTON
                  _ContinueButton(
                    ready: _readyController,
                    shine: _shineController,
                    loading: viewModel.isLoading,
                    onTap: () {
                      HapticFeedback.lightImpact();
                      sendOtp();
                    },
                  ),

                  const SizedBox(height: 18),

                  // DIVIDER
                  _buildDivider(),

                  const SizedBox(height: 18),

                  // GOOGLE BUTTON
                  _buildGoogleButton(
                    isLoading: viewModel.isLoading,
                    onPressed: googleLogin,
                  ),

                  const SizedBox(height: 18),

                  // PRIVACY NOTE
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.lock_outline_rounded,
                        size: 13,
                        color: AppColors.textMuted,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Your information stays secure and private',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 10.5,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // EMAIL FIELD
  // --------------------------------------------------

  Widget _buildEmailField({required bool enabled}) {
    final Color borderColor;
    if (_fieldError) {
      borderColor = AppColors.bearishRed;
    } else if (_isFocused) {
      borderColor = AppColors.bitcoinOrange;
    } else if (_isValid) {
      borderColor = AppColors.bullishGreen.withValues(alpha: 0.55);
    } else {
      borderColor = AppColors.borderSubtle;
    }

    final glowColor = _fieldError
        ? AppColors.bearishRed
        : _isFocused
        ? AppColors.bitcoinOrange
        : AppColors.bullishGreen;

    final showGlow = _fieldError || _isFocused;

    Widget? suffix;
    if (_isValid) {
      suffix = const Icon(
        Icons.check_circle_rounded,
        key: ValueKey('check'),
        color: AppColors.bullishGreen,
        size: 22,
      );
    } else if (emailController.text.isNotEmpty) {
      suffix = IconButton(
        key: const ValueKey('clear'),
        onPressed: () {
          emailController.clear();
          emailFocusNode.requestFocus();
        },
        icon: const Icon(
          Icons.close_rounded,
          color: AppColors.textMuted,
          size: 18,
        ),
      );
    }

    final field = AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: borderColor,
          width: showGlow || _isValid ? 1.5 : 1,
        ),
        boxShadow: showGlow
            ? [
                BoxShadow(
                  color: glowColor.withValues(alpha: _fieldError ? 0.18 : 0.10),
                  blurRadius: 16,
                  spreadRadius: 1,
                ),
              ]
            : [],
      ),
      child: TextField(
        controller: emailController,
        focusNode: emailFocusNode,
        enabled: enabled,
        keyboardType: TextInputType.emailAddress,
        textInputAction: TextInputAction.done,
        autocorrect: false,
        enableSuggestions: false,
        autofillHints: const [AutofillHints.email],
        onSubmitted: (_) => sendOtp(),
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
        cursorColor: AppColors.bitcoinOrange,
        decoration: InputDecoration(
          hintText: 'name@example.com',
          hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 14),
          prefixIcon: Icon(
            Icons.mail_outline_rounded,
            color: _fieldError
                ? AppColors.bearishRed
                : _isFocused
                ? AppColors.bitcoinOrange
                : AppColors.textSecondary,
            size: 21,
          ),
          suffixIcon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            transitionBuilder: (child, anim) =>
                ScaleTransition(scale: anim, child: child),
            child: suffix ?? const SizedBox(key: ValueKey('none'), width: 0),
          ),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          disabledBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 19,
          ),
        ),
      ),
    );

    return AnimatedBuilder(
      animation: _shakeController,
      child: field,
      builder: (context, child) {
        final t = _shakeController.value;
        final dx = math.sin(t * math.pi * 6) * 8 * (1 - t);
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
    );
  }

  // --------------------------------------------------
  // DIVIDER
  // --------------------------------------------------

  Widget _buildDivider() {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.borderSubtle.withValues(alpha: 0),
                  AppColors.borderSubtle,
                ],
              ),
            ),
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 12),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.borderSubtle.withValues(alpha: 0.7),
            ),
          ),
          child: const Text(
            'OR',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 9,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
            ),
          ),
        ),
        Expanded(
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.borderSubtle,
                  AppColors.borderSubtle.withValues(alpha: 0),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // GOOGLE BUTTON
  // --------------------------------------------------

  Widget _buildGoogleButton({
    required bool isLoading,
    required VoidCallback onPressed,
  }) {
    return _PressScale(
      onTap: isLoading
          ? null
          : () {
              HapticFeedback.lightImpact();
              onPressed();
            },
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: isLoading ? 0.5 : 1,
        child: Container(
          height: 54,
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.borderSubtle.withValues(alpha: 0.9),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: const Text(
                  'G',
                  style: TextStyle(
                    color: Color(0xFF4285F4),
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    height: 1,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Continue with Google',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // SECURITY FOOTER
  // --------------------------------------------------

  Widget _buildSecurityFooter() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.shield_outlined,
          color: AppColors.bullishGreen.withValues(alpha: 0.8),
          size: 16,
        ),
        const SizedBox(width: 7),
        const Flexible(
          child: Text(
            'Secure login with email verification',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

// ======================================================================
// CONTINUE BUTTON
// Looks muted until the email is valid, then animates to a glowing
// orange button with a one-time light sweep and a small pop.
// It stays tappable while muted so a tap can explain what's wrong.
// ======================================================================

class _ContinueButton extends StatelessWidget {
  const _ContinueButton({
    required this.ready,
    required this.shine,
    required this.loading,
    required this.onTap,
  });

  final Animation<double> ready;
  final Animation<double> shine;
  final bool loading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final light = Color.lerp(AppColors.bitcoinOrange, Colors.white, 0.28)!;

    return AnimatedBuilder(
      animation: Listenable.merge([ready, shine]),
      builder: (context, _) {
        final t = Curves.easeOutCubic.transform(ready.value.clamp(0.0, 1.0));
        final s = shine.value;

        final c1 = Color.lerp(
          AppColors.surfaceElevated,
          AppColors.bitcoinOrange,
          t,
        )!;
        final c2 = Color.lerp(AppColors.surfaceElevated, light, t)!;
        final fg = Color.lerp(AppColors.textMuted, AppColors.background, t)!;
        final border = Color.lerp(
          AppColors.borderSubtle,
          AppColors.bitcoinOrange.withValues(alpha: 0),
          t,
        )!;

        return Transform.scale(
          scale: 1 + 0.03 * math.sin(math.pi * s),
          child: _PressScale(
            onTap: loading ? null : onTap,
            child: Container(
              height: 56,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [c1, c2],
                ),
                border: Border.all(color: border),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.bitcoinOrange.withValues(alpha: 0.40 * t),
                    blurRadius: 26,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // One-time light sweep when the button becomes ready
                    if (s > 0 && s < 1)
                      FractionallySizedBox(
                        alignment: Alignment(-2.4 + 4.8 * s, 0),
                        widthFactor: 0.35,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.white.withValues(alpha: 0),
                                Colors.white.withValues(alpha: 0.35),
                                Colors.white.withValues(alpha: 0),
                              ],
                            ),
                          ),
                        ),
                      ),

                    Center(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: loading
                            ? SizedBox(
                                key: const ValueKey('loading'),
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: fg,
                                ),
                              )
                            : Row(
                                key: const ValueKey('label'),
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Continue with Email',
                                    style: TextStyle(
                                      color: fg,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Container(
                                    width: 26,
                                    height: 26,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.background.withValues(
                                        alpha: 0.14 * t,
                                      ),
                                    ),
                                    child: Transform.translate(
                                      offset: Offset(2 * t, 0),
                                      child: Icon(
                                        Icons.arrow_forward_rounded,
                                        size: 18,
                                        color: fg,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ======================================================================
// PRESS-SCALE WRAPPER
// ======================================================================

class _PressScale extends StatefulWidget {
  const _PressScale({required this.onTap, required this.child});

  final VoidCallback? onTap;
  final Widget child;

  @override
  State<_PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<_PressScale> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled ? (_) => _set(true) : null,
      onTapUp: enabled ? (_) => _set(false) : null,
      onTapCancel: enabled ? () => _set(false) : null,
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? 0.97 : 1,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

// ======================================================================
// ANIMATED SNACKBAR (overlay, slides in from the top)
//
// Shown at the top so the keyboard never covers it. Springs in, fades out,
// has a countdown bar, and can be swiped up or tapped to dismiss.
// Usage: AppSnack.show(context, title: 'Invalid email', message: '...');
// ======================================================================

enum SnackKind { error, success, info }

class AppSnack {
  AppSnack._();

  static VoidCallback? _dismissCurrent;

  static void show(
    BuildContext context, {
    required String title,
    required String message,
    SnackKind kind = SnackKind.error,
    Duration duration = const Duration(milliseconds: 3600),
  }) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    // Replace any snackbar that is still visible.
    _dismissCurrent?.call();

    late final OverlayEntry entry;
    late final VoidCallback remove;
    var removed = false;

    remove = () {
      if (removed) return;
      removed = true;
      entry.remove();
      if (identical(_dismissCurrent, remove)) _dismissCurrent = null;
    };

    entry = OverlayEntry(
      builder: (_) => _SnackView(
        title: title,
        message: message,
        kind: kind,
        duration: duration,
        onClosed: remove,
      ),
    );

    _dismissCurrent = remove;
    overlay.insert(entry);
  }
}

class _SnackView extends StatefulWidget {
  const _SnackView({
    required this.title,
    required this.message,
    required this.kind,
    required this.duration,
    required this.onClosed,
  });

  final String title;
  final String message;
  final SnackKind kind;
  final Duration duration;
  final VoidCallback onClosed;

  @override
  State<_SnackView> createState() => _SnackViewState();
}

class _SnackViewState extends State<_SnackView> with TickerProviderStateMixin {
  late final AnimationController _in;
  late final AnimationController _progress;

  late final Animation<Offset> _slide;
  late final Animation<double> _fade;
  late final Animation<double> _scale;
  late final Animation<double> _icon;

  bool _closing = false;

  Color get _accent {
    switch (widget.kind) {
      case SnackKind.error:
        return AppColors.bearishRed;
      case SnackKind.success:
        return AppColors.bullishGreen;
      case SnackKind.info:
        return AppColors.cyberCyan;
    }
  }

  IconData get _iconData {
    switch (widget.kind) {
      case SnackKind.error:
        return Icons.error_outline_rounded;
      case SnackKind.success:
        return Icons.check_circle_outline_rounded;
      case SnackKind.info:
        return Icons.info_outline_rounded;
    }
  }

  @override
  void initState() {
    super.initState();

    _in = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
      reverseDuration: const Duration(milliseconds: 300),
    );

    _progress = AnimationController(vsync: this, duration: widget.duration);

    _slide = Tween<Offset>(begin: const Offset(0, -1.6), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _in,
            curve: Curves.easeOutBack,
            reverseCurve: Curves.easeInCubic,
          ),
        );

    _fade = CurvedAnimation(
      parent: _in,
      curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      reverseCurve: Curves.easeIn,
    );

    _scale = Tween<double>(
      begin: 0.94,
      end: 1,
    ).animate(CurvedAnimation(parent: _in, curve: Curves.easeOutCubic));

    _icon = CurvedAnimation(
      parent: _in,
      curve: const Interval(0.3, 1.0, curve: Curves.elasticOut),
    );

    _progress.addStatusListener((status) {
      if (status == AnimationStatus.completed) _close();
    });

    _in.forward().then((_) {
      if (mounted && !_closing) _progress.forward();
    });
  }

  Future<void> _close() async {
    if (_closing) return;
    _closing = true;

    _progress.stop();

    if (mounted) {
      await _in.reverse();
    }

    widget.onClosed();
  }

  @override
  void dispose() {
    _in.dispose();
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top + 10;
    final accent = _accent;

    return Positioned(
      top: top,
      left: 16,
      right: 16,
      child: SlideTransition(
        position: _slide,
        child: FadeTransition(
          opacity: _fade,
          child: ScaleTransition(
            scale: _scale,
            child: Material(
              type: MaterialType.transparency,
              child: GestureDetector(
                onTap: _close,
                onVerticalDragEnd: (details) {
                  if ((details.primaryVelocity ?? 0) < -150) _close();
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: accent.withValues(alpha: 0.35)),
                    boxShadow: [
                      BoxShadow(
                        color: accent.withValues(alpha: 0.20),
                        blurRadius: 30,
                        offset: const Offset(0, 10),
                      ),
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.40),
                        blurRadius: 24,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(14, 14, 12, 12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ScaleTransition(
                                scale: _icon,
                                child: Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: accent.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    _iconData,
                                    color: accent,
                                    size: 22,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(top: 1),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        widget.title,
                                        style: const TextStyle(
                                          color: AppColors.textPrimary,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        widget.message,
                                        style: const TextStyle(
                                          color: AppColors.textSecondary,
                                          fontSize: 12.5,
                                          height: 1.35,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Padding(
                                padding: EdgeInsets.only(top: 2),
                                child: Icon(
                                  Icons.close_rounded,
                                  color: AppColors.textMuted,
                                  size: 18,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Countdown bar
                        AnimatedBuilder(
                          animation: _progress,
                          builder: (context, _) {
                            return LinearProgressIndicator(
                              value: 1 - _progress.value,
                              minHeight: 3,
                              backgroundColor: accent.withValues(alpha: 0.12),
                              valueColor: AlwaysStoppedAnimation(accent),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

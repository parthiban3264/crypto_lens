import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../core/network/api_client.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../widgets/main_navigation_screen.dart';
import 'market_screen.dart';

class OtpScreen extends StatefulWidget {
  final String email;

  const OtpScreen({super.key, required this.email});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final TextEditingController otpController = TextEditingController();
  final FocusNode otpFocusNode = FocusNode();

  bool _isVerifying = false;
  bool _autoVerifyTriggered = false;

  static const Color _background = Color(0xFF101114);
  static const Color _surface = Color(0xFF1A1C21);
  static const Color _orange = Color(0xFFF7931A);
  static const Color _green = Color(0xFF22C55E);
  static const Color _red = Color(0xFFFF5252);

  @override
  void dispose() {
    otpController.dispose();
    otpFocusNode.dispose();
    super.dispose();
  }

  // AUTO VERIFY WHEN 6 DIGITS ENTERED
  void onOtpChanged(String value) {
    if (value.length == 6 && !_autoVerifyTriggered && !_isVerifying) {
      _autoVerifyTriggered = true;
      verifyOtp();
    }

    if (value.length < 6) {
      _autoVerifyTriggered = false;
    }
  }

  // VERIFY OTP
  Future<void> verifyOtp() async {
    final otp = otpController.text.trim();

    if (otp.length != 6) {
      _showSnackBar('Please enter the complete 6-digit OTP.', isError: true);
      return;
    }

    if (_isVerifying) return;

    setState(() {
      _isVerifying = true;
    });

    FocusScope.of(context).unfocus();

    final viewModel = context.read<AuthViewModel>();

    try {
      final success = await viewModel.verifyOtp(email: widget.email, otp: otp);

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
      } else {
        final message = viewModel.errorMessage;

        _showSnackBar(
          message != null && message.trim().isNotEmpty
              ? message
              : 'Invalid OTP. Please try again.',
          isError: true,
        );

        setState(() {
          _isVerifying = false;
          _autoVerifyTriggered = false;
        });
      }
    } catch (e) {
      if (!mounted) return;

      _showSnackBar('Unable to verify OTP. Please try again.', isError: true);

      setState(() {
        _isVerifying = false;
        _autoVerifyTriggered = false;
      });
    }
  }

  // SNACKBAR
  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;

    final messenger = ScaffoldMessenger.of(context);

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF25272D),
          elevation: 0,
          margin: const EdgeInsets.fromLTRB(18, 0, 18, 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: (isError ? _red : _green).withValues(alpha: 0.3),
            ),
          ),
          content: Row(
            children: [
              Icon(
                isError
                    ? Icons.error_outline_rounded
                    : Icons.check_circle_outline_rounded,
                color: isError ? _red : _green,
                size: 21,
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          duration: const Duration(seconds: 3),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
            size: 19,
          ),
        ),
      ),
      body: SafeArea(
        child: Consumer<AuthViewModel>(
          builder: (context, viewModel, child) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 15),

                  Row(
                    children: [
                      _buildEmailIcon(),
                      SizedBox(width: 15),

                      Text(
                        'Verify your email',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 29,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.8,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  Text(
                    'We have sent a 6-digit verification code to your email address.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.48),
                      fontSize: 13,
                      height: 1.6,
                    ),
                  ),

                  const SizedBox(height: 22),

                  // EMAIL CHIP
                  _buildEmailChip(),

                  const SizedBox(height: 38),

                  // OTP LABEL
                  const Text(
                    'ENTER VERIFICATION CODE',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.5,
                    ),
                  ),

                  const SizedBox(height: 14),

                  // OTP INPUT
                  _buildOtpField(),

                  const SizedBox(height: 16),

                  // AUTO VERIFY INFO
                  Row(
                    children: [
                      Icon(
                        Icons.bolt_rounded,
                        size: 16,
                        color: _orange.withValues(alpha: 0.9),
                      ),
                      const SizedBox(width: 7),
                      Text(
                        'Verification starts automatically',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.42),
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  // VERIFY BUTTON
                  _buildVerifyButton(viewModel),

                  const SizedBox(height: 25),

                  // SECURITY INFO
                  _buildSecurityInfo(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // EMAIL ICON
  Widget _buildEmailIcon() {
    return Container(
      width: 65,
      height: 65,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(23),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            _orange.withValues(alpha: 0.23),
            _orange.withValues(alpha: 0.05),
          ],
        ),
        border: Border.all(color: _orange.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: _orange.withValues(alpha: 0.08),
            blurRadius: 25,
            spreadRadius: 2,
          ),
        ],
      ),
      child: const Icon(
        Icons.mark_email_read_rounded,
        color: _orange,
        size: 37,
      ),
    );
  }

  // EMAIL CHIP
  Widget _buildEmailChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Row(
        children: [
          const Icon(Icons.email_outlined, color: _orange, size: 17),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              widget.email,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const Icon(Icons.verified_rounded, color: _green, size: 17),
        ],
      ),
    );
  }

  // OTP FIELD
  Widget _buildOtpField() {
    return Container(
      height: 68,
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: otpController.text.isNotEmpty
              ? _orange.withValues(alpha: 0.45)
              : Colors.white.withValues(alpha: 0.08),
          width: 1.2,
        ),
        boxShadow: [
          if (otpController.text.isNotEmpty)
            BoxShadow(color: _orange.withValues(alpha: 0.05), blurRadius: 15),
        ],
      ),
      child: TextField(
        controller: otpController,
        focusNode: otpFocusNode,
        autofocus: true,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.done,
        maxLength: 6,
        enabled: !_isVerifying,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        onChanged: (value) {
          setState(() {});
          onOtpChanged(value);
        },
        onSubmitted: (_) => verifyOtp(),
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 25,
          fontWeight: FontWeight.w700,
          letterSpacing: 13,
        ),
        cursorColor: _orange,
        decoration: InputDecoration(
          hintText: '------',
          hintStyle: TextStyle(
            color: Colors.white.withValues(alpha: 0.16),
            fontSize: 24,
            letterSpacing: 9,
          ),
          counterText: '',
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 17,
            horizontal: 15,
          ),
        ),
      ),
    );
  }

  // VERIFY BUTTON
  Widget _buildVerifyButton(AuthViewModel viewModel) {
    return SizedBox(
      width: double.infinity,
      height: 53,
      child: ElevatedButton(
        onPressed: _isVerifying || viewModel.isLoading ? null : verifyOtp,
        style: ElevatedButton.styleFrom(
          backgroundColor: _orange,
          disabledBackgroundColor: _orange.withValues(alpha: 0.45),
          foregroundColor: Colors.black,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: _isVerifying || viewModel.isLoading
            ? const SizedBox(
                width: 21,
                height: 21,
                child: CircularProgressIndicator(
                  color: Colors.black,
                  strokeWidth: 2.5,
                ),
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Verify OTP',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                  ),
                  SizedBox(width: 9),
                  Icon(Icons.arrow_forward_rounded, size: 18),
                ],
              ),
      ),
    );
  }

  // SECURITY INFO
  Widget _buildSecurityInfo() {
    return Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.lock_outline_rounded,
            size: 13,
            color: Colors.white.withValues(alpha: 0.35),
          ),
          const SizedBox(width: 7),
          Text(
            'Your verification is secure and encrypted',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.35),
              fontSize: 10.5,
            ),
          ),
        ],
      ),
    );
  }
}

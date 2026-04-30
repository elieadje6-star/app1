import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/services/auth_service.dart';
import '../widgets/auth_button.dart';

class OtpVerificationScreen extends ConsumerStatefulWidget {
  final String email;

  const OtpVerificationScreen({super.key, required this.email});

  @override
  ConsumerState<OtpVerificationScreen> createState() =>
      _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends ConsumerState<OtpVerificationScreen> {
  final List<TextEditingController> _controllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  bool _isLoading = false;
  bool _isResending = false;
  int _resendCountdown = 60; // 60 secondes anti-spam
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
  }

  @override
  void dispose() {
    for (final c in _controllers) c.dispose();
    for (final f in _focusNodes) f.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _startResendTimer() {
    _resendCountdown = 60;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendCountdown <= 0) {
        timer.cancel();
      } else {
        setState(() => _resendCountdown--);
      }
    });
  }

  String get _otpCode =>
      _controllers.map((c) => c.text).join();

  Future<void> _verify() async {
    if (_otpCode.length != 6) {
      _showError('Entrez les 6 chiffres du code.');
      return;
    }

    setState(() => _isLoading = true);

    final result = await ref.read(authServiceProvider).verifyOtp(
          email: widget.email,
          token: _otpCode,
        );

    if (!mounted) return;
    setState(() => _isLoading = false);

    switch (result) {
      case AuthSuccess():
        context.go(AppRoutes.home);
      case AuthError(:final message):
        _showError(message);
        // Vider les champs en cas d'erreur
        for (final c in _controllers) c.clear();
        _focusNodes.first.requestFocus();
    }
  }

  Future<void> _resendOtp() async {
    if (_resendCountdown > 0) return;

    setState(() => _isResending = true);

    final result = await ref.read(authServiceProvider).resendOtp(
          email: widget.email,
        );

    if (!mounted) return;
    setState(() => _isResending = false);

    switch (result) {
      case AuthSuccess(:final message):
        _showSuccess(message ?? 'Code renvoyé !');
        _startResendTimer();
      case AuthError(:final message):
        _showError(message);
    }
  }

  void _onDigitChanged(int index, String value) {
    if (value.isNotEmpty && index < 5) {
      _focusNodes[index + 1].requestFocus();
    }
    // Auto-vérifier quand 6 chiffres saisis
    if (_otpCode.length == 6) {
      _verify();
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.emerald,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.pop()),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 32),

              // ── Header ─────────────────────────────────────────
              Text(
                'Vérification email ✉️',
                style: theme.textTheme.headlineSmall,
              ).animate().fadeIn().slideY(begin: -0.2, end: 0),

              const SizedBox(height: 12),

              Text(
                'Un code à 6 chiffres a été envoyé à\n${widget.email}',
                style: theme.textTheme.bodyMedium,
              ).animate(delay: 100.ms).fadeIn(),

              const SizedBox(height: 48),

              // ── Champs OTP ────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(6, (index) {
                  return _OtpField(
                    controller: _controllers[index],
                    focusNode: _focusNodes[index],
                    onChanged: (v) => _onDigitChanged(index, v),
                    onBackspace: () {
                      if (index > 0 && _controllers[index].text.isEmpty) {
                        _focusNodes[index - 1].requestFocus();
                      }
                    },
                  );
                }),
              ).animate(delay: 200.ms).fadeIn().slideY(begin: 0.3, end: 0),

              const SizedBox(height: 48),

              // ── Bouton vérifier ───────────────────────────────
              AuthButton(
                label: 'Vérifier mon email',
                isLoading: _isLoading,
                onPressed: _verify,
              ).animate(delay: 300.ms).fadeIn(),

              const SizedBox(height: 24),

              // ── Renvoyer le code ──────────────────────────────
              Center(
                child: _resendCountdown > 0
                    ? Text(
                        'Renvoyer dans $_resendCountdown s',
                        style: theme.textTheme.bodyMedium,
                      )
                    : GestureDetector(
                        onTap: _isResending ? null : _resendOtp,
                        child: Text(
                          _isResending ? 'Envoi...' : 'Renvoyer le code',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
              ).animate(delay: 400.ms).fadeIn(),
            ],
          ),
        ),
      ),
    );
  }
}

/// Champ individuel OTP
class _OtpField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final VoidCallback onBackspace;

  const _OtpField({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onBackspace,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SizedBox(
      width: 48,
      height: 56,
      child: RawKeyboardListener(
        focusNode: FocusNode(),
        onKey: (event) {
          if (event is RawKeyDownEvent &&
              event.logicalKey == LogicalKeyboardKey.backspace &&
              controller.text.isEmpty) {
            onBackspace();
          }
        },
        child: TextField(
          controller: controller,
          focusNode: focusNode,
          textAlign: TextAlign.center,
          keyboardType: TextInputType.number,
          maxLength: 1,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: onChanged,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurface,
            fontFamily: 'JetBrainsMono',
          ),
          decoration: InputDecoration(
            counterText: '',
            filled: true,
            fillColor: isDark ? AppColors.darkCard : AppColors.lightCard,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../data/services/auth_service.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/auth_button.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  bool _isLoading = false;
  bool _emailSent = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final result = await ref.read(authServiceProvider).resetPassword(
          email: _emailCtrl.text.trim(),
        );

    if (!mounted) return;
    setState(() => _isLoading = false);

    switch (result) {
      case AuthSuccess():
        setState(() => _emailSent = true);
      case AuthError(:final message):
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(leading: BackButton(onPressed: () => context.pop())),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: _emailSent ? _buildSuccessState(theme) : _buildFormState(theme),
        ),
      ),
    );
  }

  Widget _buildFormState(ThemeData theme) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 32),
          Text('Mot de passe oublié 🔑', style: theme.textTheme.headlineSmall)
              .animate().fadeIn().slideY(begin: -0.2, end: 0),
          const SizedBox(height: 8),
          Text(
            'Entrez votre email, nous vous enverrons un lien de réinitialisation.',
            style: theme.textTheme.bodyMedium,
          ).animate(delay: 100.ms).fadeIn(),
          const SizedBox(height: 40),
          AuthTextField(
            controller: _emailCtrl,
            label: 'Email',
            hint: 'votre@email.com',
            keyboardType: TextInputType.emailAddress,
            prefixIcon: Icons.mail_outline_rounded,
            validator: (v) {
              if (v == null || v.isEmpty) return 'Email requis';
              if (!v.contains('@')) return 'Email invalide';
              return null;
            },
          ).animate(delay: 200.ms).fadeIn(),
          const SizedBox(height: 32),
          AuthButton(
            label: 'Envoyer le lien',
            isLoading: _isLoading,
            onPressed: _submit,
          ).animate(delay: 300.ms).fadeIn(),
        ],
      ),
    );
  }

  Widget _buildSuccessState(ThemeData theme) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: AppColors.emerald.withOpacity(0.15),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check_circle_outline_rounded,
              color: AppColors.emerald, size: 48),
        ).animate().scale(duration: 500.ms, curve: Curves.elasticOut),
        const SizedBox(height: 24),
        Text('Email envoyé !', style: theme.textTheme.headlineSmall)
            .animate(delay: 300.ms).fadeIn(),
        const SizedBox(height: 12),
        Text(
          'Vérifiez votre boîte mail et suivez le lien pour réinitialiser votre mot de passe.',
          style: theme.textTheme.bodyMedium,
          textAlign: TextAlign.center,
        ).animate(delay: 400.ms).fadeIn(),
        const SizedBox(height: 40),
        AuthButton(
          label: 'Retour à la connexion',
          isLoading: false,
          onPressed: () => context.pop(),
        ).animate(delay: 500.ms).fadeIn(),
      ],
    );
  }
}

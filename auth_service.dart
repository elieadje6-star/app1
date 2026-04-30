import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../providers/auth_provider.dart';

/// Résultat d'une opération auth
sealed class AuthResult {
  const AuthResult();
}

class AuthSuccess extends AuthResult {
  final String? message;
  const AuthSuccess({this.message});
}

class AuthError extends AuthResult {
  final String message;
  const AuthError(this.message);
}

/// Service d'authentification complet
class AuthService {
  final SupabaseClient _client;

  AuthService(this._client);

  // ── INSCRIPTION ───────────────────────────────────────────────
  Future<AuthResult> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email,
        password: password,
        data: {
          'full_name': fullName,
          'avatar_url': null,
        },
        // OTP envoyé automatiquement par Supabase
        emailRedirectTo: null,
      );

      if (response.user == null) {
        return const AuthError('Erreur lors de la création du compte.');
      }

      return const AuthSuccess(
        message: 'Un code de vérification a été envoyé à votre email.',
      );
    } on AuthException catch (e) {
      return AuthError(_mapAuthError(e.message));
    } catch (e) {
      return AuthError('Erreur inattendue. Veuillez réessayer.');
    }
  }

  // ── CONNEXION ─────────────────────────────────────────────────
  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    try {
      await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      return const AuthSuccess();
    } on AuthException catch (e) {
      return AuthError(_mapAuthError(e.message));
    } catch (e) {
      return AuthError('Erreur de connexion. Vérifiez votre réseau.');
    }
  }

  // ── VÉRIFICATION OTP ──────────────────────────────────────────
  Future<AuthResult> verifyOtp({
    required String email,
    required String token,
  }) async {
    try {
      await _client.auth.verifyOTP(
        email: email,
        token: token,
        type: OtpType.signup,
      );
      return const AuthSuccess(message: 'Email vérifié avec succès !');
    } on AuthException catch (e) {
      return AuthError(_mapAuthError(e.message));
    } catch (e) {
      return AuthError('Code invalide ou expiré.');
    }
  }

  // ── RENVOYER OTP ──────────────────────────────────────────────
  Future<AuthResult> resendOtp({required String email}) async {
    try {
      await _client.auth.resend(
        type: OtpType.signup,
        email: email,
      );
      return const AuthSuccess(message: 'Code renvoyé à votre email.');
    } on AuthException catch (e) {
      // Protection anti-spam : Supabase limite les renvois
      return AuthError(_mapAuthError(e.message));
    }
  }

  // ── RÉINITIALISATION MOT DE PASSE ────────────────────────────
  Future<AuthResult> resetPassword({required String email}) async {
    try {
      await _client.auth.resetPasswordForEmail(email);
      return const AuthSuccess(
        message: 'Lien de réinitialisation envoyé à votre email.',
      );
    } on AuthException catch (e) {
      return AuthError(_mapAuthError(e.message));
    }
  }

  // ── DÉCONNEXION ───────────────────────────────────────────────
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  // ── TRADUCTION ERREURS ────────────────────────────────────────
  String _mapAuthError(String message) {
    if (message.contains('Invalid login credentials')) {
      return 'Email ou mot de passe incorrect.';
    }
    if (message.contains('Email not confirmed')) {
      return 'Veuillez vérifier votre email avant de vous connecter.';
    }
    if (message.contains('User already registered')) {
      return 'Un compte existe déjà avec cet email.';
    }
    if (message.contains('Password should be at least')) {
      return 'Le mot de passe doit contenir au moins 6 caractères.';
    }
    if (message.contains('Token has expired')) {
      return 'Le code a expiré. Demandez-en un nouveau.';
    }
    if (message.contains('over_email_send_rate_limit')) {
      return 'Trop de tentatives. Attendez quelques minutes.';
    }
    return message;
  }
}

/// Provider du service auth
final authServiceProvider = Provider<AuthService>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return AuthService(client);
});

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show AuthResponse, AuthState, User;

import '../../core/error/result.dart';
import 'supabase_exception_mapper.dart';
import 'supabase_service.dart';

final supabaseAuthServiceProvider = Provider<SupabaseAuthService>((ref) {
  return SupabaseAuthService(ref.watch(supabaseServiceProvider));
});

final class SupabaseAuthService {
  const SupabaseAuthService(this._supabase);

  final SupabaseService _supabase;

  User? get currentUser => _supabase.client?.auth.currentUser;

  Stream<AuthState> get authStateChanges {
    final client = _supabase.client;
    if (client == null) {
      return const Stream<AuthState>.empty();
    }

    return client.auth.onAuthStateChange;
  }

  Future<Result<AuthResponse>> signInWithPassword({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _supabase.requireClient().auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      return Success(response);
    } on Object catch (error) {
      return Failure(
        SupabaseExceptionMapper.toFailure(
          error,
          fallbackMessage: 'تعذر تسجيل الدخول.',
        ),
      );
    }
  }

  Future<Result<AuthResponse>> signUp({
    required String email,
    required String password,
    String? fullName,
  }) async {
    try {
      final response = await _supabase.requireClient().auth.signUp(
        email: email.trim(),
        password: password,
        data: {
          if (fullName != null && fullName.trim().isNotEmpty)
            'full_name': fullName.trim(),
        },
      );
      return Success(response);
    } on Object catch (error) {
      return Failure(
        SupabaseExceptionMapper.toFailure(
          error,
          fallbackMessage: 'تعذر إنشاء الحساب.',
        ),
      );
    }
  }

  Future<Result<void>> resetPassword(String email) async {
    try {
      await _supabase.requireClient().auth.resetPasswordForEmail(email.trim());
      return const Success(null);
    } on Object catch (error) {
      return Failure(
        SupabaseExceptionMapper.toFailure(
          error,
          fallbackMessage: 'تعذر إرسال رابط استعادة كلمة المرور.',
        ),
      );
    }
  }

  Future<Result<void>> signOut() async {
    try {
      await _supabase.requireClient().auth.signOut();
      return const Success(null);
    } on Object catch (error) {
      return Failure(
        SupabaseExceptionMapper.toFailure(
          error,
          fallbackMessage: 'تعذر تسجيل الخروج.',
        ),
      );
    }
  }
}

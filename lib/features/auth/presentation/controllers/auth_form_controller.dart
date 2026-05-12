import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_failure.dart';
import '../../../../services/supabase/supabase_auth_service.dart';

enum AuthMode { login, signup, forgotPassword }

final authModeProvider = NotifierProvider<AuthModeNotifier, AuthMode>(
  AuthModeNotifier.new,
);

final class AuthModeNotifier extends Notifier<AuthMode> {
  @override
  AuthMode build() => AuthMode.login;

  void setMode(AuthMode mode) {
    state = mode;
  }
}

final authFormControllerProvider =
    NotifierProvider<AuthFormController, AsyncValue<void>>(
      AuthFormController.new,
    );

final class AuthFormController extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> login({required String email, required String password}) async {
    state = const AsyncLoading();
    final result = await ref
        .read(supabaseAuthServiceProvider)
        .signInWithPassword(email: email, password: password);
    state = result.when(
      success: (_) => const AsyncData(null),
      failure: (failure) => AsyncError(failure, StackTrace.current),
    );
  }

  Future<void> signup({
    required String email,
    required String password,
    String? fullName,
  }) async {
    state = const AsyncLoading();
    final result = await ref
        .read(supabaseAuthServiceProvider)
        .signUp(email: email, password: password, fullName: fullName);
    state = result.when(
      success: (_) => const AsyncData(null),
      failure: (failure) => AsyncError(failure, StackTrace.current),
    );
  }

  Future<void> resetPassword(String email) async {
    state = const AsyncLoading();
    final result = await ref
        .read(supabaseAuthServiceProvider)
        .resetPassword(email);
    state = result.when(
      success: (_) => const AsyncData(null),
      failure: (failure) => AsyncError(failure, StackTrace.current),
    );
  }

  String? errorMessage() {
    final current = state;
    if (current is AsyncError<void> && current.error is AppFailure) {
      return (current.error as AppFailure).message;
    }
    return null;
  }
}

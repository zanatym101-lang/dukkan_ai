import 'package:supabase_flutter/supabase_flutter.dart'
    show AuthException, PostgrestException, StorageException;

import '../../core/error/app_failure.dart';

final class SupabaseExceptionMapper {
  const SupabaseExceptionMapper._();

  static AppFailure toFailure(Object error, {String? fallbackMessage}) {
    return switch (error) {
      AuthException(:final message, :final statusCode) => AppFailure(
        message: message,
        kind: _statusCodeToKind(statusCode),
        cause: error,
      ),
      PostgrestException(:final message, :final code) => AppFailure(
        message: message,
        kind: _postgrestCodeToKind(code),
        cause: error,
      ),
      StorageException(:final message, :final statusCode) => AppFailure(
        message: message,
        kind: _statusCodeToKind(statusCode),
        cause: error,
      ),
      _ => AppFailure(
        message: fallbackMessage ?? 'حدث خطأ غير متوقع في الاتصال بالخدمة.',
        kind: FailureKind.unexpected,
        cause: error,
      ),
    };
  }

  static FailureKind _postgrestCodeToKind(String? code) {
    return switch (code) {
      '42501' || 'PGRST301' => FailureKind.authorization,
      '23505' || '23503' || '23514' => FailureKind.validation,
      _ => FailureKind.unexpected,
    };
  }

  static FailureKind _statusCodeToKind(String? statusCode) {
    return switch (statusCode) {
      '400' || '422' => FailureKind.validation,
      '401' || '403' => FailureKind.authorization,
      _ => FailureKind.unexpected,
    };
  }
}

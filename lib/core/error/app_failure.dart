import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_failure.freezed.dart';

enum FailureKind { unexpected, network, validation, authorization, offline }

@freezed
abstract class AppFailure with _$AppFailure {
  const factory AppFailure({
    required String message,
    @Default(FailureKind.unexpected) FailureKind kind,
    Object? cause,
  }) = _AppFailure;
}

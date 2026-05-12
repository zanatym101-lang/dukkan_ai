import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_event.freezed.dart';

@freezed
abstract class AppEvent with _$AppEvent {
  const factory AppEvent({
    required String id,
    required String name,
    required DateTime occurredAt,
    @Default(<String, Object?>{}) Map<String, Object?> payload,
  }) = _AppEvent;
}

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/date_time_utils.dart';
import '../../core/utils/id_generator.dart';
import '../domain/app_event.dart';

final eventBusProvider = Provider<EventBus>((ref) {
  final bus = EventBus(idGenerator: const IdGenerator());
  ref.onDispose(bus.dispose);
  return bus;
});

final class EventBus {
  EventBus({required IdGenerator idGenerator}) : _idGenerator = idGenerator;

  final IdGenerator _idGenerator;
  final _controller = StreamController<AppEvent>.broadcast();

  Stream<AppEvent> get stream => _controller.stream;

  void publish(String name, {Map<String, Object?> payload = const {}}) {
    _controller.add(
      AppEvent(
        id: _idGenerator.newId(),
        name: name,
        occurredAt: DateTimeUtils.nowUtc(),
        payload: payload,
      ),
    );
  }

  Future<void> dispose() => _controller.close();
}

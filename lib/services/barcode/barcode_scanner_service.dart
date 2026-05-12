import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final barcodeScannerServiceProvider = Provider<BarcodeScannerService>((ref) {
  final service = BarcodeScannerService();
  ref.onDispose(service.dispose);
  return service;
});

final barcodeScansProvider = StreamProvider<String>((ref) {
  return ref.watch(barcodeScannerServiceProvider).scans;
});

final class BarcodeScannerService {
  final _controller = StreamController<String>.broadcast();
  final _buffer = StringBuffer();
  DateTime? _lastKeyAt;

  Stream<String> get scans => _controller.stream;

  void handleKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent) {
      return;
    }

    final now = DateTime.now();
    if (_lastKeyAt != null && now.difference(_lastKeyAt!).inMilliseconds > 80) {
      _buffer.clear();
    }
    _lastKeyAt = now;

    if (event.logicalKey == LogicalKeyboardKey.enter) {
      final value = _buffer.toString().trim();
      _buffer.clear();
      if (value.isNotEmpty) {
        _controller.add(value);
      }
      return;
    }

    final character = event.character;
    if (character != null && character.isNotEmpty) {
      _buffer.write(character);
    }
  }

  Future<String?> scanWithCamera() async {
    // TODO: Integrate mobile camera scanner package behind this abstraction.
    return null;
  }

  Future<void> dispose() => _controller.close();
}

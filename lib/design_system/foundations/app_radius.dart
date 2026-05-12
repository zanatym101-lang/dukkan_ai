import 'package:flutter/material.dart';

final class AppRadius {
  const AppRadius._();

  static const xs = 4.0;
  static const sm = 6.0;
  static const md = 8.0;
  static const lg = 12.0;
  static const xl = 16.0;

  static const card = BorderRadius.all(Radius.circular(md));
  static const panel = BorderRadius.all(Radius.circular(lg));
  static const sheet = BorderRadius.vertical(top: Radius.circular(xl));
}

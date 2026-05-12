import 'package:flutter/material.dart';

final class AppShadows {
  const AppShadows._();

  static const card = [
    BoxShadow(blurRadius: 18, offset: Offset(0, 8), color: Color(0x120B1220)),
  ];

  static const floating = [
    BoxShadow(blurRadius: 28, offset: Offset(0, 16), color: Color(0x1F0B1220)),
  ];
}

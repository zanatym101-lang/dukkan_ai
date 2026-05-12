import 'package:dukkan_ai/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Dukkan AI boots with Arabic RTL shell', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: DukkanAiApp()));

    await tester.pumpAndSettle();

    expect(find.text('لوحة التحكم'), findsWidgets);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:meu_bolso_flutter/main.dart';

void main() {
  testWidgets('MeuBolsoApp carrega sem erro', (WidgetTester tester) async {
    await tester.pumpWidget(const MeuBolsoApp());
    await tester.pump();

    expect(find.byType(MeuBolsoApp), findsOneWidget);
  });
}
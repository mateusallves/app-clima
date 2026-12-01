import 'package:flutter_test/flutter_test.dart';

import 'package:previsao_tempo/main.dart';

void main() {
  testWidgets('App inicia na tela de busca', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('Previsão do Tempo'), findsOneWidget);
    expect(find.text('Buscar'), findsOneWidget);
  });
}

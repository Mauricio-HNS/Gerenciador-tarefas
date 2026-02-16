// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:gerenciador_tarefas/main.dart';

void main() {
  testWidgets('renders task manager in Portuguese', (WidgetTester tester) async {
    await tester.pumpWidget(const TaskManagerApp());

    expect(find.text('Gerenciador de Tarefas'), findsOneWidget);
    expect(find.text('ADD'), findsOneWidget);
  });
}

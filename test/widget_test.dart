import 'package:eduplan/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Расписание показывает пары выбранного дня', (tester) async {
    await tester.pumpWidget(const EduPlan());
    expect(find.text('Математика'), findsOneWidget);
    await tester.tap(find.text('Вт'));
    await tester.pumpAndSettle();
    expect(find.text('Базы данных'), findsOneWidget);
    expect(find.text('Математика'), findsNothing);
    await tester.tap(find.text('Вс'));
    await tester.pumpAndSettle();
    expect(find.text('В этот день пар нет'), findsOneWidget);
  });
}

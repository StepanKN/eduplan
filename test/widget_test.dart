import 'package:eduplan/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Расписание показывает пары выбранного дня', (tester) async {
    await tester.pumpWidget(const EduPlan());
    expect(find.text('Вход в EduPlan'), findsOneWidget);
    await tester.tap(find.text('Создать аккаунт'));
    await tester.pumpAndSettle();
    expect(find.text('Имя'), findsOneWidget);
    await tester.tap(find.text('Вернуться ко входу'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Открыть демо'));
    await tester.pumpAndSettle();
    expect(find.text('Математика'), findsOneWidget);
    await tester.tap(find.text('Математика'));
    await tester.pumpAndSettle();
    expect(find.text('Карточка курса'), findsOneWidget);
    await tester.tap(find.text('Открыть задания курса'));
    await tester.pumpAndSettle();
    expect(find.text('Решить систему уравнений'), findsOneWidget);
    expect(find.text('Составить схему таблиц'), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Вт'));
    await tester.pumpAndSettle();
    expect(find.text('Базы данных'), findsOneWidget);
    expect(find.text('Математика'), findsNothing);
    await tester.tap(find.text('Вс'));
    await tester.pumpAndSettle();
    expect(find.text('В этот день пар нет'), findsOneWidget);
    await tester.tap(find.text('Курсы'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Расписание'));
    await tester.pumpAndSettle();
    expect(find.text('В этот день пар нет'), findsOneWidget);
    await tester.tap(find.text('Профиль'));
    await tester.pumpAndSettle();
    expect(find.text('Демонстрационный профиль'), findsOneWidget);
    await tester.tap(find.text('Выйти из демо'));
    await tester.pumpAndSettle();
    expect(find.text('Вход в EduPlan'), findsOneWidget);
  });
}

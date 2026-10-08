import 'package:material_ui/material_ui.dart';

import '../sample_lessons.dart';

class CourseScreen extends StatelessWidget {
  const CourseScreen(this.lesson, {super.key});

  final (int, String, String, String, String) lesson;

  static const tasks = {
    'Математика': ['Решить систему уравнений', 'Построить график функции'],
    'Мобильная разработка': ['Собрать статический экран'],
    'Базы данных': ['Составить схему таблиц'],
    'Алгоритмы': ['Сравнить методы сортировки'],
    'Компьютерные сети': ['Рассчитать адреса подсетей'],
  };

  @override
  Widget build(BuildContext context) {
    final (day, time, name, teacher, room) = lesson;
    final assignments = tasks[name] ?? const <String>[];
    return Scaffold(
      appBar: AppBar(title: const Text('Карточка курса')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(name, style: Theme.of(context).textTheme.headlineMedium),
            Text('${weekdays[day - 1]} · $time'),
            const SizedBox(height: 16),
            ListTile(
              title: const Text('Преподаватель'),
              subtitle: Text(teacher),
            ),
            ListTile(title: const Text('Аудитория'), subtitle: Text(room)),
            const Divider(),
            Text(
              'Задания курса',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (assignments.isEmpty) const Text('Заданий пока нет'),
            for (final title in assignments) ListTile(title: Text(title)),
          ],
        ),
      ),
    );
  }
}

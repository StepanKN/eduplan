import 'package:provider/provider.dart';

import '../assignment_state.dart';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../sample_lessons.dart';

class CourseScreen extends StatelessWidget {
  const CourseScreen(this.lesson, {super.key});

  final (int, String, String, String, String) lesson;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AssignmentState>();
    final (day, time, name, teacher, room) = lesson;
    final assignments = state.assignments.where((task) => task.course == name);
    return Scaffold(
      appBar: AppBar(title: const Text('Карточка курса')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (state.error case final error?) Text(error),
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
            TextButton(
              onPressed: () => context.push(
                Uri(
                  path: '/course-assignments',
                  queryParameters: {'course': name},
                ).toString(),
              ),
              child: const Text('Открыть задания курса'),
            ),
            if (assignments.isEmpty) const Text('Заданий пока нет'),
            for (final task in assignments)
              CheckboxListTile(
                title: Text(task.title),
                value: task.done,
                onChanged: state.busy ? null : (_) => state.toggle(task),
              ),
          ],
        ),
      ),
    );
  }
}

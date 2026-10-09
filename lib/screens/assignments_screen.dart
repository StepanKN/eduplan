import 'package:material_ui/material_ui.dart';

import '../sample_assignments.dart';

enum DeadlineFilter { any, today, overdue }

class AssignmentsScreen extends StatefulWidget {
  const AssignmentsScreen({super.key});
  @override
  State<AssignmentsScreen> createState() => _AssignmentsScreenState();
}

class _AssignmentsScreenState extends State<AssignmentsScreen> {
  bool? done;
  DeadlineFilter deadline = DeadlineFilter.any;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final tasks = sampleAssignments.where(
      (task) =>
          (done == null || task.done == done) &&
          (switch (deadline) {
            DeadlineFilter.any => true,
            DeadlineFilter.today => task.daysLeft == 0,
            DeadlineFilter.overdue => task.daysLeft < 0 && !task.done,
          }),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Задания')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text('Статус'),
            Wrap(
              spacing: 6,
              children: [
                for (final (value, label) in const [
                  (null, 'Все'),
                  (false, 'В работе'),
                  (true, 'Выполнены'),
                ])
                  ChoiceChip(
                    label: Text(label),
                    selected: done == value,
                    onSelected: (_) => setState(() => done = value),
                  ),
              ],
            ),
            const Text('Срок'),
            Wrap(
              spacing: 6,
              children: [
                for (final (value, label) in const [
                  (DeadlineFilter.any, 'Любой'),
                  (DeadlineFilter.today, 'Сегодня'),
                  (DeadlineFilter.overdue, 'Просрочено'),
                ])
                  ChoiceChip(
                    label: Text(label),
                    selected: deadline == value,
                    onSelected: (_) => setState(() => deadline = value),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (tasks.isEmpty) const Text('По этим фильтрам заданий нет'),
            for (final task in tasks)
              Card(
                child: ListTile(
                  title: Text(task.title),
                  subtitle: Text(
                    '${task.course} · ${task.done ? "Выполнено" : "В работе"}\nСрок: ${MaterialLocalizations.of(context).formatShortDate(DateTime(today.year, today.month, today.day + task.daysLeft))}',
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

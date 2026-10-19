import 'package:provider/provider.dart';

import '../assignment_state.dart';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../sample_assignments.dart';

enum DeadlineFilter { any, today, overdue }

class AssignmentsScreen extends StatefulWidget {
  const AssignmentsScreen({super.key, this.course});
  final String? course;
  @override
  State<AssignmentsScreen> createState() => _AssignmentsScreenState();
}

class _AssignmentsScreenState extends State<AssignmentsScreen> {
  bool? done;
  DeadlineFilter deadline = DeadlineFilter.any;
  bool earliestFirst = true;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AssignmentState>();
    final today = DateTime.now();
    final tasks =
        sampleAssignments
            .where(
              (task) =>
                  (widget.course == null || task.course == widget.course) &&
                  (done == null || state.isDone(task) == done) &&
                  (switch (deadline) {
                    DeadlineFilter.any => true,
                    DeadlineFilter.today => task.daysLeft == 0,
                    DeadlineFilter.overdue =>
                      task.daysLeft < 0 && !state.isDone(task),
                  }),
            )
            .toList()
          ..sort((a, b) {
            final order = earliestFirst
                ? a.daysLeft.compareTo(b.daysLeft)
                : b.daysLeft.compareTo(a.daysLeft);
            return order == 0 ? a.title.compareTo(b.title) : order;
          });
    return Scaffold(
      appBar: AppBar(
        title: const Text('Задания'),
        actions: [
          IconButton(
            tooltip: 'Новое задание',
            icon: const Icon(Icons.add),
            onPressed: () => context.push('/assignments/new'),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                icon: Icon(
                  earliestFirst ? Icons.arrow_upward : Icons.arrow_downward,
                ),
                label: Text(
                  earliestFirst
                      ? 'Сначала ранние сроки'
                      : 'Сначала поздние сроки',
                ),
                onPressed: () => setState(() => earliestFirst = !earliestFirst),
              ),
            ),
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
                  leading: Checkbox(
                    value: state.isDone(task),
                    semanticLabel: task.title,
                    onChanged: (_) => state.toggle(task),
                  ),
                  trailing: const Icon(Icons.edit_outlined),
                  onTap: () => context.push(
                    '/assignments/${sampleAssignments.indexOf(task) + 1}/edit',
                  ),
                  subtitle: Text(
                    '${task.course} · ${state.isDone(task) ? "Выполнено" : "В работе"}\nСрок: ${MaterialLocalizations.of(context).formatShortDate(DateTime(today.year, today.month, today.day + task.daysLeft))}',
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

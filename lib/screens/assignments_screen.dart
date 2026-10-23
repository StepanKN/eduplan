import 'package:provider/provider.dart';

import '../assignment_state.dart';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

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
    final today = DateUtils.dateOnly(DateTime.now());
    final tasks =
        state.assignments
            .where(
              (task) =>
                  (widget.course == null || task.course == widget.course) &&
                  (done == null || task.done == done) &&
                  (switch (deadline) {
                    DeadlineFilter.any => true,
                    DeadlineFilter.today => DateUtils.isSameDay(
                      task.deadline,
                      today,
                    ),
                    DeadlineFilter.overdue =>
                      task.deadline.isBefore(today) && !task.done,
                  }),
            )
            .toList()
          ..sort((a, b) {
            final order = earliestFirst
                ? a.deadline.compareTo(b.deadline)
                : b.deadline.compareTo(a.deadline);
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
            if (state.error case final error?) Text(error),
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
                if (state.error case final error?) Text(error),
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
                if (state.error case final error?) Text(error),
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
                    value: task.done,
                    semanticLabel: task.title,
                    onChanged: state.busy ? null : (_) => state.toggle(task),
                  ),
                  trailing: const Icon(Icons.edit_outlined),
                  onTap: () => context.push('/assignments/${task.id}/edit'),
                  subtitle: Text(
                    '${task.course} · ${task.done ? "Выполнено" : "В работе"}\nСрок: ${MaterialLocalizations.of(context).formatShortDate(task.deadline)}',
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

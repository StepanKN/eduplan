import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../assignment_state.dart';
import '../data/assignment_repository.dart';

import 'package:material_ui/material_ui.dart';

class AssignmentFormScreen extends StatefulWidget {
  const AssignmentFormScreen({super.key, this.task});
  final Assignment? task;

  @override
  State<AssignmentFormScreen> createState() => _AssignmentFormScreenState();
}

class _AssignmentFormScreenState extends State<AssignmentFormScreen> {
  late String title;
  late String course;
  late String priority;
  final form = GlobalKey<FormState>();
  late DateTime deadline =
      widget.task?.deadline ?? DateTime.now().add(const Duration(days: 1));

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.task?.title == null ? 'Новое задание' : 'Редактирование задания',
      ),
    ),
    body: SafeArea(
      child: Form(
        key: form,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              initialValue: widget.task?.title,
              onSaved: (value) => title = value!.trim(),
              validator: (value) =>
                  (value ?? '').trim().isEmpty ? 'Введите название' : null,
              decoration: const InputDecoration(labelText: 'Название'),
            ),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'Курс'),
              initialValue: widget.task?.course,
              onSaved: (value) => course = value!,
              validator: (value) => value == null ? 'Выберите курс' : null,
              items: [
                for (final lesson in context.watch<AssignmentState>().lessons)
                  DropdownMenuItem(value: lesson.$3, child: Text(lesson.$3)),
              ],
              onChanged: (_) {},
            ),
            FormField<DateTime>(
              initialValue: deadline,
              validator: (value) =>
                  value != null &&
                      DateUtils.dateOnly(value)
                          .isAfter(DateUtils.dateOnly(DateTime.now()))
                  ? null
                  : 'Выберите дату позже сегодняшней',
              builder: (field) => ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Дедлайн'),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      MaterialLocalizations.of(context)
                          .formatShortDate(deadline),
                    ),
                    if (field.errorText case final error?)
                      Text(
                        error,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                  ],
                ),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final chosen = await showDatePicker(
                    context: context,
                    initialDate: deadline,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (mounted && chosen != null) {
                    field.didChange(chosen);
                    setState(() => deadline = chosen);
                  }
                },
              ),
            ),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'Приоритет'),
              initialValue: widget.task?.priority ?? 'Средний',
              onSaved: (value) => priority = value!,
              items: [
                for (final label in ['Низкий', 'Средний', 'Высокий'])
                  DropdownMenuItem(value: label, child: Text(label)),
              ],
              onChanged: (_) {},
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () async {
                if (form.currentState!.validate()) {
                  form.currentState!.save();
                  final state = context.read<AssignmentState>();
                  final saved = await state.save((
                    id: widget.task?.id ?? state.assignments.length + 1,
                    title: title,
                    course: course,
                    priority: priority,
                    deadline: DateUtils.dateOnly(deadline),
                    done: widget.task?.done ?? false,
                  ));
                  if (!context.mounted) return;
                  if (!saved) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          state.error ?? "Дождитесь завершения запроса",
                        ),
                      ),
                    );
                    return;
                  }
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/assignments');
                  }
                }
              },
              child: const Text('Сохранить'),
            ),
          ],
        ),
      ),
    ),
  );
}

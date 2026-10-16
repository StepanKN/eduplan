import 'package:material_ui/material_ui.dart';

import '../sample_lessons.dart';

class AssignmentFormScreen extends StatefulWidget {
  const AssignmentFormScreen({
    super.key,
    this.title,
    this.course,
    this.deadline,
  });

  final String? title;
  final String? course;
  final DateTime? deadline;

  @override
  State<AssignmentFormScreen> createState() => _AssignmentFormScreenState();
}

class _AssignmentFormScreenState extends State<AssignmentFormScreen> {
  final form = GlobalKey<FormState>();
  late DateTime deadline =
      widget.deadline ?? DateTime.now().add(const Duration(days: 1));

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.title == null ? 'Новое задание' : 'Редактирование задания',
      ),
    ),
    body: SafeArea(
      child: Form(
        key: form,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              initialValue: widget.title,
              validator: (value) =>
                  (value ?? '').trim().isEmpty ? 'Введите название' : null,
              decoration: const InputDecoration(labelText: 'Название'),
            ),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'Курс'),
              initialValue: widget.course,
              validator: (value) => value == null ? 'Выберите курс' : null,
              items: [
                for (final lesson in sampleLessons)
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
              initialValue: 'Средний',
              items: [
                for (final label in ['Низкий', 'Средний', 'Высокий'])
                  DropdownMenuItem(value: label, child: Text(label)),
              ],
              onChanged: (_) {},
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () {
                if (form.currentState!.validate()) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Данные задания прошли проверку'),
                    ),
                  );
                }
              },
              child: const Text('Проверить'),
            ),
          ],
        ),
      ),
    ),
  );
}

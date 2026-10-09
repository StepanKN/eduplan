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
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextFormField(
            initialValue: widget.title,
            decoration: const InputDecoration(labelText: 'Название'),
          ),
          DropdownButtonFormField<String>(
            decoration: const InputDecoration(labelText: 'Курс'),
            initialValue: widget.course,
            items: [
              for (final lesson in sampleLessons)
                DropdownMenuItem(value: lesson.$3, child: Text(lesson.$3)),
            ],
            onChanged: (_) {},
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Дедлайн'),
            subtitle: Text(
              MaterialLocalizations.of(context).formatShortDate(deadline),
            ),
            trailing: const Icon(Icons.calendar_today),
            onTap: () async {
              final chosen = await showDatePicker(
                context: context,
                initialDate: deadline,
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
              );
              if (mounted && chosen != null) setState(() => deadline = chosen);
            },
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
          const FilledButton(onPressed: null, child: Text('Сохранить')),
        ],
      ),
    ),
  );
}

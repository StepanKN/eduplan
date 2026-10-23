import 'package:provider/provider.dart';

import '../assignment_state.dart';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../sample_lessons.dart';

class CoursesScreen extends StatefulWidget {
  const CoursesScreen({super.key});

  @override
  State<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends State<CoursesScreen> {
  String query = '';
  int day = 0;

  @override
  Widget build(BuildContext context) {
    final results = context.watch<AssignmentState>().lessons.where(
      (course) =>
          (day == 0 || course.$1 == day) &&
          course.$3.toLowerCase().contains(query),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Курсы')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextField(
              decoration: const InputDecoration(
                labelText: 'Поиск по названию',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (text) =>
                  setState(() => query = text.trim().toLowerCase()),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              children: [
                for (var i = 0; i <= weekdays.length; i++)
                  ChoiceChip(
                    label: Text(i == 0 ? 'Все дни' : weekdays[i - 1]),
                    selected: day == i,
                    onSelected: (_) => setState(() => day = i),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (results.isEmpty) const Text('Курсы не найдены'),
            for (final (weekday, time, name, teacher, room) in results)
              Card(
                child: ListTile(
                  title: Text(name),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(
                    '/courses/${context.read<AssignmentState>().lessons.indexOf((weekday, time, name, teacher, room)) + 1}',
                  ),
                  subtitle: Text(
                    '${weekdays[weekday - 1]} · $time\n$teacher · ауд. $room',
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

import 'package:provider/provider.dart';

import '../assignment_state.dart';
import '../data/schedule_cache.dart';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../sample_lessons.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key, this.savedLessons});

  final List<ScheduleLesson>? savedLessons;

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  int weekday = 1;

  @override
  Widget build(BuildContext context) {
    final saved = widget.savedLessons;
    final lessons = (saved ?? context.watch<AssignmentState>().lessons).where(
      (lesson) => lesson.$1 == weekday,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('EduPlan')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              saved == null ? 'Расписание' : 'Расписание офлайн',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 6,
              children: [
                for (var i = 0; i < weekdays.length; i++)
                  ChoiceChip(
                    label: Text(weekdays[i]),
                    selected: weekday == i + 1,
                    onSelected: (_) => setState(() => weekday = i + 1),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            if (lessons.isEmpty) const Text('В этот день пар нет'),
            for (final (day, time, course, teacher, room) in lessons)
              Card(
                child: ListTile(
                  leading: Text(time),
                  title: Text(course),
                  trailing: saved == null
                      ? const Icon(Icons.chevron_right)
                      : null,
                  onTap: saved != null
                      ? null
                      : () => context.push(
                          '/courses/${context.read<AssignmentState>().lessons.indexOf((day, time, course, teacher, room)) + 1}',
                        ),
                  subtitle: Text('$teacher · ауд. $room'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

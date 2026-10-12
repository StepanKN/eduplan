import 'package:material_ui/material_ui.dart';

import '../sample_lessons.dart';
import 'courses_screen.dart';
import 'course_screen.dart';
import 'assignments_screen.dart';
import 'profile_screen.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  int weekday = 1;

  @override
  Widget build(BuildContext context) {
    final lessons = sampleLessons.where((lesson) => lesson.$1 == weekday);
    return Scaffold(
      appBar: AppBar(
        title: const Text('EduPlan'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const AssignmentsScreen(),
              ),
            ),
            child: const Text('Задания'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const CoursesScreen()),
            ),
            child: const Text('Курсы'),
          ),
          IconButton(
            tooltip: 'Профиль',
            icon: const Icon(Icons.person_outline),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const ProfileScreen()),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Расписание',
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
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          CourseScreen((day, time, course, teacher, room)),
                    ),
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

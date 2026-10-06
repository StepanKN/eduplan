import 'package:material_ui/material_ui.dart';

const _days = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];
const _lessons = [
  (1, '08:30', 'Математика', 'И. Русу', '204'),
  (1, '10:15', 'Мобильная разработка', 'А. Попа', '312'),
  (2, '10:15', 'Базы данных', 'М. Чобану', '215'),
  (3, '12:00', 'Алгоритмы', 'В. Морару', '301'),
  (4, '08:30', 'Компьютерные сети', 'И. Лунгу', '210'),
  (5, '10:15', 'Английский язык', 'Е. Ботнарь', '105'),
];

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  int weekday = 1;

  @override
  Widget build(BuildContext context) {
    final lessons = _lessons.where((lesson) => lesson.$1 == weekday);
    return Scaffold(
      appBar: AppBar(title: const Text('EduPlan')),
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
                for (var i = 0; i < _days.length; i++)
                  ChoiceChip(
                    label: Text(_days[i]),
                    selected: weekday == i + 1,
                    onSelected: (_) => setState(() => weekday = i + 1),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            if (lessons.isEmpty) const Text('В этот день пар нет'),
            for (final (_, time, course, teacher, room) in lessons)
              Card(
                child: ListTile(
                  leading: Text(time),
                  title: Text(course),
                  subtitle: Text('$teacher · ауд. $room'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

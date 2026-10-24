import 'dart:async';

import 'package:provider/provider.dart';

import '../assignment_state.dart';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../sample_lessons.dart';
import '../data/http_repository.dart';

class CoursesScreen extends StatefulWidget {
  const CoursesScreen({super.key});

  @override
  State<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends State<CoursesScreen> {
  String query = '';
  int day = 0;
  int page = 1;
  static const pageSize = 5;
  Timer? debounce;
  Future<({List<int> indexes, int total})>? request;

  @override
  void initState() {
    super.initState();
    loadPage(1);
  }

  @override
  void dispose() {
    debounce?.cancel();
    super.dispose();
  }

  void loadPage(int number) {
    debounce?.cancel();
    page = number;
    final state = context.read<AssignmentState>();
    if (state.online) {
      request = state.searchCourses(
        query: query,
        weekday: day,
        page: page,
        limit: pageSize,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AssignmentState>();
    final results = state.lessons.indexed.where((entry) {
      final course = entry.$2;
      return (day == 0 || course.$1 == day) &&
          course.$3.toLowerCase().contains(query);
    });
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
              onChanged: (text) {
                debounce?.cancel();
                setState(() => query = text.trim().toLowerCase());
                if (state.online) {
                  debounce = Timer(const Duration(milliseconds: 300), () {
                    setState(() => loadPage(1));
                  });
                }
              },
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              children: [
                for (var i = 0; i <= weekdays.length; i++)
                  ChoiceChip(
                    label: Text(i == 0 ? 'Все дни' : weekdays[i - 1]),
                    selected: day == i,
                    onSelected: (_) => setState(() {
                      day = i;
                      loadPage(1);
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (state.online)
              FutureBuilder(
                future: request,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const LinearProgressIndicator();
                  }
                  if (snapshot.hasError) {
                    final error = snapshot.error;
                    return TextButton(
                      onPressed: () => setState(() => loadPage(page)),
                      child: Text(
                        error is ApiException
                            ? '${error.message}. Повторить'
                            : 'Не удалось загрузить курсы. Повторить',
                      ),
                    );
                  }
                  final data = snapshot.data;
                  if (data == null || data.total == 0)
                    return const Text('Курсы не найдены');
                  final lessons = state.lessons;
                  return Column(
                    children: [
                      for (final index in data.indexes)
                        if (index < lessons.length)
                          courseTile(index, lessons[index]),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            tooltip: 'Предыдущая страница',
                            icon: const Icon(Icons.chevron_left),
                            onPressed: page > 1
                                ? () => setState(() => loadPage(page - 1))
                                : null,
                          ),
                          Text('Страница $page'),
                          IconButton(
                            tooltip: 'Следующая страница',
                            icon: const Icon(Icons.chevron_right),
                            onPressed: page * pageSize < data.total
                                ? () => setState(() => loadPage(page + 1))
                                : null,
                          ),
                        ],
                      ),
                    ],
                  );
                },
              )
            else ...[
              if (results.isEmpty) const Text('Курсы не найдены'),
              for (final (index, course) in results) courseTile(index, course),
            ],
          ],
        ),
      ),
    );
  }

  Widget courseTile(int index, (int, String, String, String, String) course) {
    final (weekday, time, name, teacher, room) = course;
    return Card(
      child: ListTile(
        title: Text(name),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/courses/${index + 1}'),
        subtitle: Text(
          '${weekdays[weekday - 1]} · $time\n$teacher · ауд. $room',
        ),
      ),
    );
  }
}

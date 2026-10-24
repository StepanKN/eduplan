import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:provider/provider.dart';

import 'assignment_state.dart';
import 'data/schedule_cache.dart';

import 'screens/login_screen.dart';
import 'screens/schedule_screen.dart';
import 'screens/courses_screen.dart';
import 'screens/course_screen.dart';
import 'screens/assignments_screen.dart';
import 'screens/assignment_form_screen.dart';
import 'screens/profile_screen.dart';

T? byId<T>(List<T> items, String? raw) {
  final id = int.tryParse(raw ?? '');
  return id != null && id >= 1 && id <= items.length ? items[id - 1] : null;
}

Widget missing(BuildContext context) => Scaffold(
  body: Center(
    child: TextButton(
      onPressed: () => context.go('/schedule'),
      child: const Text('Страница не найдена · К расписанию'),
    ),
  ),
);

final router = GoRouter(
  initialLocation: '/login',
  errorBuilder: (context, _) => missing(context),
  routes: [
    GoRoute(
      path: '/login',
      builder: (_, state) => LoginScreen(
        sessionExpired: state.uri.queryParameters['expired'] == '1',
      ),
    ),
    GoRoute(
      path: '/offline-schedule',
      builder: (context, state) {
        final lessons = state.extra;
        return lessons is List<ScheduleLesson>
            ? ScheduleScreen(savedLessons: lessons)
            : missing(context);
      },
    ),
    StatefulShellRoute.indexedStack(
      builder: (_, _, shell) => Scaffold(
        body: shell,
        bottomNavigationBar: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: (index) => shell.goBranch(index),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.calendar_today),
              label: 'Расписание',
            ),
            NavigationDestination(icon: Icon(Icons.menu_book), label: 'Курсы'),
            NavigationDestination(
              icon: Icon(Icons.assignment),
              label: 'Задания',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              label: 'Профиль',
            ),
          ],
        ),
      ),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/schedule',
              builder: (_, _) => const ScheduleScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/courses', builder: (_, _) => const CoursesScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/assignments',
              builder: (_, _) => const AssignmentsScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen()),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/courses/:id',
      builder: (context, state) {
        final lesson = byId(
          context.read<AssignmentState>().lessons,
          state.pathParameters['id'],
        );
        return lesson == null ? missing(context) : CourseScreen(lesson);
      },
    ),
    GoRoute(
      path: '/course-assignments',
      builder: (_, state) =>
          AssignmentsScreen(course: state.uri.queryParameters['course']),
    ),
    GoRoute(
      path: '/assignments/new',
      builder: (_, _) => const AssignmentFormScreen(),
    ),
    GoRoute(
      path: '/assignments/:id/edit',
      builder: (context, state) {
        final task = byId(
          context.read<AssignmentState>().assignments,
          state.pathParameters['id'],
        );
        if (task == null) return missing(context);
        return AssignmentFormScreen(task: task);
      },
    ),
  ],
);

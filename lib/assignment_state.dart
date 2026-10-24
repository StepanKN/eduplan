import 'package:flutter/foundation.dart';

import 'data/assignment_repository.dart';
import 'data/http_repository.dart';
import 'sample_lessons.dart';

class AssignmentState extends ChangeNotifier {
  AssignmentState(this.repository, this.http, {required this.onUnauthorized});
  final AssignmentRepository repository;
  final HttpRepository http;
  final VoidCallback onUnauthorized;
  List<Course>? _courses;
  final _remote = <RemoteAssignment>[];
  bool busy = false;
  String? error;
  bool get online => _courses != null;

  Future<({List<int> indexes, int total})> searchCourses({
    required String query,
    required int weekday,
    required int page,
    required int limit,
  }) async {
    final courses = _courses!;
    final token = http.session.token;
    try {
      final result = await http.searchCourses(
        query: query,
        weekday: weekday,
        page: page,
        limit: limit,
      );
      if (!identical(_courses, courses)) return (indexes: <int>[], total: 0);
      final indexes = <int>[];
      for (final course in result.items) {
        final index = courses.indexWhere((item) => item.id == course.id);
        if (index < 0) {
          indexes.add(courses.length);
          courses.add(course);
        } else {
          indexes.add(index);
          courses[index] = course;
        }
      }
      return (indexes: indexes, total: result.total);
    } on ApiException catch (failure) {
      if (failure.statusCode == 401 &&
          token != null &&
          http.session.token == token) {
        _expireSession();
      }
      rethrow;
    }
  }

  void _expireSession() {
    http.session.token = null;
    disconnect();
    onUnauthorized();
  }

  String _courseLabel(Course course) =>
      _courses!.where((item) => item.name == course.name).length > 1
      ? '${course.name} · ${course.id}'
      : course.name;

  List<(int, String, String, String, String)> get lessons =>
      _courses
          ?.map(
            (course) => (
              course.weekday,
              course.startTime,
              _courseLabel(course),
              course.teacher,
              course.room,
            ),
          )
          .toList() ??
      sampleLessons;

  List<Assignment> get assignments {
    final courses = _courses;
    if (courses == null) return repository.assignments;
    final names = {
      for (final course in courses) course.id: _courseLabel(course),
    };
    return [
      for (final (index, task) in _remote.indexed)
        (
          id: index + 1,
          course: names[task.courseId] ?? '',
          title: task.title,
          deadline: task.deadline,
          done: task.status == 'done',
          priority: switch (task.priority) {
            'low' => 'Низкий',
            'high' => 'Высокий',
            _ => 'Средний',
          },
        ),
    ];
  }

  Future<void> connect() async {
    final courses = await http.courses();
    final tasks = await http.assignments();
    _courses = courses;
    _remote
      ..clear()
      ..addAll(tasks);
    error = null;
    notifyListeners();
  }

  void disconnect() {
    _courses = null;
    _remote.clear();
    error = null;
    notifyListeners();
  }

  Future<bool> save(Assignment task) async {
    final courses = _courses;
    if (courses != null) {
      final index = task.id - 1;
      final previous = index < _remote.length ? _remote[index] : null;
      final course = courses.firstWhere(
        (course) => _courseLabel(course) == task.course,
      );
      return _mutate(() async {
        final saved = await http.saveAssignment((
          id: previous?.id ?? '',
          courseId: course.id,
          title: task.title,
          deadline: task.deadline,
          status: task.done ? 'done' : 'todo',
          priority: switch (task.priority) {
            'Низкий' => 'low',
            'Высокий' => 'high',
            _ => 'normal',
          },
        ));
        if (!identical(_courses, courses)) return;
        if (previous == null) {
          _remote.add(saved);
        } else {
          _remote[index] = saved;
        }
      });
    }
    repository.save(task);
    notifyListeners();
    return true;
  }

  Future<void> toggle(Assignment task) async {
    final index = assignments.indexOf(task);
    if (index < 0) return;
    if (online) {
      final courses = _courses;
      await _mutate(() async {
        final saved = await http.setDone(_remote[index].id, !task.done);
        if (identical(_courses, courses)) _remote[index] = saved;
      });
      return;
    }
    repository.setDone(index, !task.done);
    notifyListeners();
  }

  Future<bool> _mutate(Future<void> Function() action) async {
    if (busy) return false;
    final token = http.session.token;
    busy = true;
    error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on ApiException catch (failure) {
      if (token != null && http.session.token == token) {
        if (failure.statusCode == 401) {
          _expireSession();
        } else {
          error = failure.message;
        }
      }
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }
}

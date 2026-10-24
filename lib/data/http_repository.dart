import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../auth_session.dart';

typedef Course = ({
  String id,
  String name,
  String teacher,
  String room,
  int weekday,
  String startTime,
});

typedef RemoteAssignment = ({
  String id,
  String courseId,
  String title,
  DateTime deadline,
  String status,
  String priority,
});

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;
}

class HttpRepository {
  HttpRepository(this.session, this.client);

  final AuthSession session;
  final http.Client client;

  Future<List<Course>> courses() => _list('/courses', _course);

  Future<({List<Course> items, int total})> searchCourses({
    required String query,
    required int weekday,
    required int page,
    required int limit,
  }) => _send(
    'GET',
    Uri(
      path: '/courses',
      queryParameters: {
        'search': query,
        if (weekday != 0) 'weekday': '$weekday',
        'page': '$page',
        'limit': '$limit',
      },
    ).toString(),
    (body) => (
      items: (body['items'] as List)
          .map((item) => _course(item as Map<String, dynamic>))
          .toList(),
      total: body['total'] as int,
    ),
  );

  Future<List<RemoteAssignment>> assignments() =>
      _list('/assignments', _assignment);

  Future<Course> saveCourse(Course course) => _send(
    course.id.isEmpty ? 'POST' : 'PUT',
    course.id.isEmpty
        ? '/courses'
        : '/courses/${Uri.encodeComponent(course.id)}',
    _course,
    {
      'name': course.name,
      'teacher': course.teacher,
      'room': course.room,
      'weekday': course.weekday,
      'startTime': course.startTime,
    },
  );

  Future<RemoteAssignment> saveAssignment(RemoteAssignment task) => _send(
    task.id.isEmpty ? 'POST' : 'PUT',
    task.id.isEmpty
        ? '/assignments'
        : '/assignments/${Uri.encodeComponent(task.id)}',
    _assignment,
    {
      'courseId': task.courseId,
      'title': task.title,
      'deadline': task.deadline.toUtc().toIso8601String(),
      'status': task.status,
      'priority': task.priority,
    },
  );

  Future<RemoteAssignment> setDone(String id, bool done) => _send(
    'PUT',
    '/assignments/${Uri.encodeComponent(id)}',
    _assignment,
    {'status': done ? 'done' : 'todo'},
  );

  Future<List<T>> _list<T>(
    String path,
    T Function(Map<String, dynamic>) decode,
  ) => _send(
    'GET',
    path,
    (body) => (body['items'] as List)
        .map((item) => decode(item as Map<String, dynamic>))
        .toList(),
  );

  Future<T> _send<T>(
    String method,
    String path,
    T Function(Map<String, dynamic>) decode, [
    Map<String, dynamic>? body,
  ]) async {
    final token = session.token;
    if (token == null)
      throw const ApiException('Требуется вход', statusCode: 401);
    final request = http.Request(
      method,
      Uri.parse('${AuthSession.apiUrl}$path'),
    );
    request.headers['Authorization'] = 'Bearer $token';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    try {
      final response = await client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 8));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ApiException(
          'Сервер отклонил запрос',
          statusCode: response.statusCode,
        );
      }
      return decode(jsonDecode(response.body) as Map<String, dynamic>);
    } on TimeoutException {
      throw const ApiException('Сервер не ответил вовремя');
    } on http.ClientException {
      throw const ApiException('Не удалось подключиться к серверу');
    } on FormatException {
      throw const ApiException('Сервер вернул некорректные данные');
    } on TypeError {
      throw const ApiException('Сервер вернул некорректные данные');
    }
  }
}

Course _course(Map<String, dynamic> data) => (
  id: data['id'] as String,
  name: data['name'] as String,
  teacher: data['teacher'] as String,
  room: data['room'] as String,
  weekday: data['weekday'] as int,
  startTime: data['startTime'] as String,
);

RemoteAssignment _assignment(Map<String, dynamic> data) => (
  id: data['id'] as String,
  courseId: data['courseId'] as String,
  title: data['title'] as String,
  deadline: DateTime.parse(data['deadline'] as String).toLocal(),
  status: data['status'] as String,
  priority: data['priority'] as String,
);

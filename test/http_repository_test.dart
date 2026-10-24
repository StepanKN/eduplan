import 'package:eduplan/auth_session.dart';
import 'package:eduplan/assignment_state.dart';
import 'package:eduplan/data/assignment_repository.dart';
import 'package:eduplan/data/http_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  test('401 clears the active session and server data', () async {
    final session = AuthSession()..token = 'test-token';
    final client = MockClient((request) async {
      if (request.method == 'PUT') return http.Response('{}', 401);
      if (request.url.path == '/courses') {
        return http.Response(
          '{"items":[{"id":"c1","name":"Math","teacher":"Test","room":"204","weekday":1,"startTime":"08:30"}]}',
          200,
        );
      }
      return http.Response(
        '{"items":[{"id":"a1","courseId":"c1","title":"Task","deadline":"2030-01-01T00:00:00Z","status":"todo","priority":"normal"}]}',
        200,
      );
    });
    addTearDown(client.close);
    var expired = false;
    final state = AssignmentState(
      MockAssignmentRepository(),
      HttpRepository(session, client),
      onUnauthorized: () => expired = true,
    );
    addTearDown(state.dispose);
    await state.connect();
    await state.toggle(state.assignments.single);
    expect(session.token, isNull);
    expect(state.online, isFalse);
    expect(expired, isTrue);
  });

  test(
    'loads courses and updates assignment status with the session JWT',
    () async {
      final session = AuthSession()..token = 'test-token';
      final client = MockClient((request) async {
        expect(request.headers['authorization'], 'Bearer test-token');
        if (request.url.path == '/courses') {
          expect(request.method, 'GET');
          return http.Response(
            '{"items":[{"id":"c1","name":"Math","teacher":"Test","room":"204","weekday":1,"startTime":"08:30"}]}',
            200,
          );
        }
        expect(request.url.path, '/assignments/a1');
        expect(request.method, 'PUT');
        expect(request.body, '{"status":"done"}');
        return http.Response(
          '{"id":"a1","courseId":"c1","title":"Task","deadline":"2030-01-01T00:00:00Z","status":"done","priority":"normal"}',
          200,
        );
      });
      addTearDown(client.close);
      final repository = HttpRepository(session, client);
      expect((await repository.courses()).single.room, '204');
      expect((await repository.setDone('a1', true)).status, 'done');
    },
  );
}

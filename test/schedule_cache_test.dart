import 'package:eduplan/data/schedule_cache.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test(
    'a new cache instance reads saved lessons and clearing removes them',
    () async {
      SharedPreferences.setMockInitialValues({});
      const lessons = [(1, '09:00', 'Математика', 'И. Русу', '204')];
      await ScheduleCache().save(lessons);
      expect(await ScheduleCache().load(), lessons);
      await ScheduleCache().clear();
      expect(await ScheduleCache().load(), isNull);
    },
  );
}

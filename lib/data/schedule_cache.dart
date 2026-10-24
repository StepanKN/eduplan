import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

typedef ScheduleLesson = (int, String, String, String, String);

class ScheduleCache {
  static const _key = 'eduplan.schedule.v1';
  Future<void> save(List<ScheduleLesson> lessons) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      _key,
      jsonEncode([
        for (final (day, time, name, teacher, room) in lessons)
          [day, time, name, teacher, room],
      ]),
    );
    if (!saved) throw const FormatException('Schedule was not saved');
  }

  Future<List<ScheduleLesson>?> load() async {
    final preferences = await SharedPreferences.getInstance();
    final value = preferences.getString(_key);
    if (value == null) return null;
    final rows = jsonDecode(value);
    if (rows is! List) return null;
    final lessons = <ScheduleLesson>[];
    for (final row in rows) {
      if (row
          case [int day, String time, String name, String teacher, String room]
          when day >= 1 && day <= 7) {
        lessons.add((day, time, name, teacher, room));
      } else {
        return null;
      }
    }
    return lessons;
  }

  Future<void> clear() async {
    final preferences = await SharedPreferences.getInstance();
    if (!await preferences.remove(_key)) {
      throw const FormatException('Schedule was not removed');
    }
  }
}

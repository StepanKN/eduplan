import 'package:flutter/foundation.dart';

import 'sample_assignments.dart';

typedef Assignment = ({String course, String title, int daysLeft, bool done});

class AssignmentState extends ChangeNotifier {
  final _done = {for (final task in sampleAssignments) task: task.done};

  bool isDone(Assignment task) => _done[task]!;

  void toggle(Assignment task) {
    _done[task] = !isDone(task);
    notifyListeners();
  }
}

import 'package:flutter/foundation.dart';

import 'data/assignment_repository.dart';

class AssignmentState extends ChangeNotifier {
  AssignmentState(this.repository);
  final AssignmentRepository repository;
  List<Assignment> get assignments => repository.assignments;

  void toggle(Assignment task) {
    final index = assignments.indexOf(task);
    if (index < 0) return;
    repository.setDone(index, !task.done);
    notifyListeners();
  }
}

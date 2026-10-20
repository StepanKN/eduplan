import '../sample_assignments.dart';

typedef Assignment = ({String course, String title, int daysLeft, bool done});

abstract interface class AssignmentRepository {
  List<Assignment> get assignments;
  void setDone(int index, bool done);
}

class MockAssignmentRepository implements AssignmentRepository {
  final _items = List<Assignment>.of(sampleAssignments);

  @override
  List<Assignment> get assignments => List.unmodifiable(_items);

  @override
  void setDone(int index, bool done) {
    final task = _items[index];
    _items[index] = (
      course: task.course,
      title: task.title,
      daysLeft: task.daysLeft,
      done: done,
    );
  }
}

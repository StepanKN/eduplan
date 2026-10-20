import '../sample_assignments.dart';

typedef Assignment = ({
  String course,
  int id,
  String title,
  DateTime deadline,
  String priority,
  bool done,
});

abstract interface class AssignmentRepository {
  List<Assignment> get assignments;
  void setDone(int index, bool done);
  void save(Assignment task);
}

class MockAssignmentRepository implements AssignmentRepository {
  final _items = <Assignment>[
    for (final (index, task) in sampleAssignments.indexed)
      (
        id: index + 1,
        title: task.title,
        course: task.course,
        deadline: _sampleDeadline(task.daysLeft),
        priority: 'Средний',
        done: task.done,
      ),
  ];

  @override
  List<Assignment> get assignments => List.unmodifiable(_items);

  @override
  void setDone(int index, bool done) {
    final task = _items[index];
    _items[index] = (
      course: task.course,
      title: task.title,
      id: task.id,
      deadline: task.deadline,
      priority: task.priority,
      done: done,
    );
  }

  @override
  void save(Assignment task) {
    if (task.id == _items.length + 1) {
      _items.add(task);
    } else {
      _items[task.id - 1] = task;
    }
  }
}

DateTime _sampleDeadline(int offset) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day + offset);
}

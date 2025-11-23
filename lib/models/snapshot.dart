import 'package:runway/models/expense_snapshot.dart';

class Snapshot {
  final List<ExpenseSnapshot> expenses;
  final DateTime start, end;

  final double totalAccrued;
  final double totalDue;

  final double floor;
  final DateTime floorDate;

  double get requiredBalance => totalAccrued + totalDue - floor;

  Snapshot({
    required this.expenses,
    required this.start,
    required this.end,
    required this.totalAccrued,
    required this.totalDue,
    required this.floor,
    required this.floorDate,
  });

  static Snapshot empty({required DateTime start, required DateTime end}) {
    return Snapshot(
      expenses: [],
      start: start,
      end: end,
      totalAccrued: 0,
      totalDue: 0,
      floor: 0,
      floorDate: DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}

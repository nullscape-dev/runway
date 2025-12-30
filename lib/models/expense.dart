import 'package:isar_community/isar.dart';
import 'package:runway/extensions/date_time_ext.dart';
import 'package:runway/models/account.dart';
import 'package:runway/models/recurring_date.dart';

part 'expense.g.dart';

@collection
class Expense {
  Id id = Isar.autoIncrement; // you can also use id = null to auto increment

  late String name;
  late double amount;
  late RecurringDate schedule;
  int? lastClearedIndex;

  final account = IsarLink<Account>();

  @ignore
  bool get isSaved => id != Isar.autoIncrement;

  @ignore
  DateTime get lastCleared {
    return lastClearedIndex == null
        ? schedule.findBefore(DateTimeExt.today())
        : schedule.fromIndex(lastClearedIndex!);
  }

  /// Progresses lastClearedIndex or sets to the next due date's index.
  void clear() {
    if (lastClearedIndex == null) {
      lastClearedIndex = schedule.getIndex(
        schedule.findAfterOrSame(DateTimeExt.today()),
      );
    } else {
      lastClearedIndex = lastClearedIndex! + 1;
    }
  }

  /// Get the amount accrued on a specific date.
  double getAccrued(DateTime date) {
    if (date.isBefore(lastCleared)) {
      return 0;
    } else {
      final prev = schedule.findBeforeOrSame(date);
      final next = schedule.findAfter(date);

      int cycle = next.difference(prev).inDays;
      int elapsed = date.difference(prev).inDays;
      double t = elapsed / cycle;
      return amount * t;
    }
  }

  /// Gets the amount due between two dates.
  double getDueBetween(DateTime start, DateTime end) {
    double amount = 0;
    DateTime due = schedule.findAfterOrSame(start);
    while (due.isBefore(end)) {
      amount += due.isAfter(lastCleared) ? this.amount : 0;
      due = schedule.findAfter(due);
    }

    return amount;
  }

  /// Converts this expense to JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'amount': amount,
      'schedule': schedule.toJson(),
      if (lastClearedIndex != null) 'lastClearedIndex': lastClearedIndex,
      'account': account.value!.id,
    };
  }

  /// Creates an expense from JSON without an account link.
  static Expense fromJson(Map<String, dynamic> json) {
    return Expense()
      ..id = json['id']
      ..name = json['name']
      ..amount = json['amount']
      ..lastClearedIndex = json['lastClearedIndex']
      ..schedule = RecurringDate.fromJson(json['schedule']);
  }
}

import 'package:isar_community/isar.dart';
import 'package:runway/extensions/date_time_ext.dart';
import 'package:runway/models/account.dart';
import 'package:runway/models/category.dart';
import 'package:runway/models/recurring_date.dart';

part 'expense.g.dart';

@collection
class Expense {
  Id id = Isar.autoIncrement;

  late String name;
  late double amount;
  RecurringDate? schedule;
  int? lastClearedIndex;
  bool isClearedManually = false;
  @enumerated
  Category category = Category.none;

  final account = IsarLink<Account>();

  @ignore
  bool get isSaved => id != Isar.autoIncrement;

  @ignore
  bool get isOverdue => schedule == null;

  @ignore
  DateTime get lastCleared {
    if (isOverdue) {
      throw StateError('Cannot get lastCleared of an overdue expense.');
    }
    return lastClearedIndex == null
        ? schedule!.findBefore(DateTimeExt.today())
        : schedule!.fromIndex(lastClearedIndex!);
  }

  // With no explicit clearing, all occurrences before today are cleared.
  DateTime _dueStart(DateTime start) {
    final earliest = lastClearedIndex == null
        ? DateTimeExt.today()
        : lastCleared.tomorrow();
    return start.getDate().isBefore(earliest) ? earliest : start;
  }

  /// Gets the next due date on or after [start].
  DateTime nextDue(DateTime start) {
    if (isOverdue) return start;
    return schedule!.findAfterOrSame(_dueStart(start));
  }

  /// Marks the next occurrence on or after [date] as cleared.
  ///
  /// Defaults to today.
  void clear({DateTime? date}) {
    if (isOverdue) {
      throw StateError('Cannot clear an overdue expense, delete it instead.');
    }
    lastClearedIndex = schedule!.getIndex(
      schedule!.findAfterOrSame(date ?? DateTimeExt.today()),
    );
  }

  /// Advances [lastClearedIndex] by one occurrence.
  void clearNext() {
    if (isOverdue) {
      throw StateError('Cannot clear an overdue expense, delete it instead.');
    }
    if (lastClearedIndex == null) {
      lastClearedIndex = schedule!.getIndex(
        schedule!.findAfterOrSame(DateTimeExt.today()),
      );
    } else {
      lastClearedIndex = lastClearedIndex! + 1;
    }
  }

  /// Decrements [lastClearedIndex] or sets to the previous due date's index.
  void unclear() {
    if (isOverdue) {
      throw StateError('Cannot unclear an overdue expense.');
    }
    if (lastClearedIndex == null) {
      lastClearedIndex =
          schedule!.getIndex(schedule!.findBefore(DateTimeExt.today()))! - 1;
    } else {
      lastClearedIndex = lastClearedIndex! - 1;
    }
  }

  /// Reverses the last clear and creates an overdue copy when that occurrence
  /// is already past due.
  Expense? unclearAndCreateOverdueExpense() {
    unclear();
    final overdue = tryCreateOverdueExpense();
    if (overdue != null) {
      clearNext();
    }
    return overdue;
  }

  /// Resets the [lastClearedIndex]
  void resetCleared() {
    if (isOverdue) {
      throw StateError('Cannot reset cleared an overdue expense.');
    }

    lastClearedIndex = isClearedManually
        ? schedule!.getIndex(schedule!.findBefore(DateTimeExt.today()))
        : null;
  }

  Expense? tryCreateOverdueExpense() {
    if (isOverdue) {
      throw StateError(
        'Cannot create an overdue expense from an overdue expense.',
      );
    }
    if (DateTimeExt.today().isAfter(
      schedule!.fromIndex(lastClearedIndex! + 1),
    )) {
      return Expense()
        ..name = name
        ..amount = amount
        ..account.value = account.value;
    } else {
      return null;
    }
  }

  /// Get the amount accrued on a specific date.
  double getAccrued(DateTime date) {
    if (isOverdue || date.isBeforeOrSame(lastCleared)) {
      return 0;
    } else {
      final prev = schedule!.findBeforeOrSame(date);
      final next = schedule!.findAfter(date);

      int cycle = next.difference(prev).inDays;
      int elapsed = date.difference(prev).inDays;
      double t = elapsed / cycle;
      return amount * t;
    }
  }

  /// Gets the daily burn rate for the cycle before or on the date.
  double getBurnRate(DateTime date) {
    if (isOverdue) return 0;
    return amount / schedule!.averageDays;
  }

  /// Gets the amount to set aside per paycheck for the cycle around [date].
  double getPaycheckRate(DateTime date) {
    if (isOverdue) return 0;

    final previous = schedule!.findBeforeOrSame(date);
    final next = schedule!.findAfter(date);
    final paycheckSchedule = account.value!.paySchedule;
    final paychecks = paycheckSchedule.between(previous, next).length;
    if (paychecks > 0) return amount / paychecks;

    final previousPaycheck = paycheckSchedule.findBeforeOrSame(date);
    final nextPaycheck = paycheckSchedule.findAfter(date);
    final expenses = schedule!.between(previousPaycheck, nextPaycheck).length;
    return amount * expenses;
  }

  /// Totals uncleared occurrences from the day of [start] up to [end] exclusive.
  double getDueBetween(DateTime start, DateTime end) {
    if (isOverdue) return amount;
    final count = schedule!.count(_dueStart(start), end);
    return count == 0 ? 0 : amount * count;
  }

  /// Whether any uncleared occurrence falls before [end] from the day of [start].
  bool isDueBetween(DateTime start, DateTime end) {
    return isOverdue || nextDue(start).isBefore(end);
  }

  /// Converts this expense to JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'amount': amount,
      if (schedule != null) 'schedule': schedule!.toJson(),
      if (lastClearedIndex != null) 'lastClearedIndex': lastClearedIndex,
      'isClearedManually': isClearedManually,
      'category': category.name,
      'account': account.value!.id,
    };
  }

  /// Creates an expense from JSON without an account link.
  static Expense fromJson(Map<String, dynamic> json) {
    return Expense()
      ..id = json['id']
      ..name = json['name']
      ..amount = (json['amount'] as num).toDouble()
      ..schedule = json['schedule'] != null
          ? RecurringDate.fromJson(json['schedule'])
          : null
      ..lastClearedIndex = json['lastClearedIndex']
      ..isClearedManually = json['isClearedManually'] ?? false
      ..category = Category.parse(json['category']);
  }
}

import 'package:isar_community/isar.dart';
import 'package:runway/extensions/date_time_ext.dart';
import 'package:runway/models/expense.dart';
import 'package:runway/models/recurring_date.dart';

part 'account.g.dart';

@collection
class Account {
  Id id = Isar.autoIncrement;

  late String name;
  late RecurringDate paySchedule;
  double income;
  double buffer;

  Account({this.buffer = 0, this.income = 0});

  @Backlink(to: 'account')
  final expenses = IsarLinks<Expense>();

  DateTime getPaycheckStart(int index, {DateTime? referenceDate}) {
    final today = (referenceDate ?? DateTimeExt.today()).getDate();
    if (index == 0) return today;

    final firstFutureDate = paySchedule.findAfter(today);
    final firstFutureIndex = paySchedule.getIndex(firstFutureDate)!;
    return paySchedule.fromIndex(firstFutureIndex + index - 1);
  }

  DateTime getPaycheckEnd(int index, {DateTime? referenceDate}) {
    return getPaycheckStart(index + 1, referenceDate: referenceDate);
  }

  /// Returns the start of the scheduled paycheck window containing [date].
  DateTime getPaycheckStartFor(DateTime date) {
    return paySchedule.findBeforeOrSame(date);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'paySchedule': paySchedule.toJson(),
      'income': income,
      'buffer': buffer,
    };
  }

  static Account fromJson(Map<String, dynamic> json) {
    return Account()
      ..id = json['id']
      ..name = json['name']
      ..paySchedule = RecurringDate.fromJson(json['paySchedule'])
      ..income = (json['income'] as num?)?.toDouble() ?? 0.0
      ..buffer = (json['buffer'] as num).toDouble();
  }
}

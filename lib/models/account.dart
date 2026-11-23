import 'package:isar_community/isar.dart';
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

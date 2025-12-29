import 'package:isar_community/isar.dart';
import 'package:runway/models/expense.dart';
import 'package:runway/models/recurring_date.dart';

part 'account.g.dart';

@collection
class Account {
  Id id = Isar.autoIncrement;

  late String name;
  late RecurringDate paySchedule;
  double buffer;

  Account({this.buffer = 25});

  @Backlink(to: 'account')
  final expenses = IsarLinks<Expense>();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'paySchedule': paySchedule.toJson(),
      'buffer': buffer,
    };
  }

  static Account fromJson(Map<String, dynamic> json) {
    return Account()
      ..id = json['id']
      ..name = json['name']
      ..paySchedule = RecurringDate.fromJson(json['paySchedule'])
      ..buffer = json['buffer'];
  }
}

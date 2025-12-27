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
}

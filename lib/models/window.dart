import 'package:runway/extensions/date_time_ext.dart';
import 'package:runway/models/recurring_date.dart';

enum Window {
  current('This Paycheck'),
  nextPaycheck('Next Paycheck'),
  thisMonth('This Month');

  final String duePhrase;

  const Window(this.duePhrase);

  ({DateTime start, DateTime end}) getDates(RecurringDate paySchedule) {
    DateTime today = DateTime.now().getDate();
    switch (this) {
      case Window.current:
        return (start: today, end: paySchedule.findAfter(today));
      case Window.nextPaycheck:
        DateTime start = paySchedule.findAfter(today);
        return (start: start, end: paySchedule.findAfter(start));
      case Window.thisMonth:
        DateTime end = today;
        while (end.month == today.month) {
          end = paySchedule.findAfter(end);
        }
        return (start: today, end: end);
    }
  }
}

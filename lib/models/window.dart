import 'package:runway/extensions/date_time_ext.dart';
import 'package:runway/utils/paycheck.dart';

enum Window {
  current('This Paycheck'),
  nextPaycheck('Next Paycheck'),
  thisMonth('This Month');

  final String duePhrase;

  const Window(this.duePhrase);

  ({DateTime start, DateTime end}) getDates() {
    DateTime today = DateTime.now().getDate();
    switch (this) {
      case Window.current:
        return (start: today, end: Paycheck.schedule.findAfter(today));
      case Window.nextPaycheck:
        DateTime start = Paycheck.schedule.findAfter(today);
        return (start: start, end: Paycheck.schedule.findAfter(start));
      case Window.thisMonth:
        return (
          start: today,
          end: Paycheck.schedule.findAfterOrSame(
            DateTime(today.year, today.month + 1, 1),
          ),
        );
    }
  }
}

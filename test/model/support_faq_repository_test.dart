import 'package:flutter_test/flutter_test.dart';
import 'package:runway/models/support_faq_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loads ordered support FAQs from the bundled TOML asset', () async {
    final entries = await SupportFaqRepository.load();

    expect(entries.length, greaterThan(30));
    expect(entries.take(2).map((entry) => entry.question).toList(), [
      'How do I add a recurring bill?',
      'How do I edit a bill?',
    ]);
    expect(
      entries.map((entry) => entry.question),
      containsAll([
        'How do I delete a bill?',
        'Will importing a backup merge with my current data?',
        'Is a Runway forecast financial advice?',
      ]),
    );
    expect(
      entries.first.answer,
      'On the home screen, tap the + button on the top right.',
    );
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:runway/models/support_faq_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loads ordered support FAQs from the bundled TOML asset', () async {
    final entries = await SupportFaqRepository.load();

    expect(entries, hasLength(2));
    expect(entries.map((entry) => entry.question).toList(), [
      'How do I add a recurring bill?',
      'How do I delete a bill?',
    ]);
    expect(
      entries.first.answer,
      'On the home screen, tap the + button on the top right.',
    );
  });
}

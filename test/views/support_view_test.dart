import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:runway/models/support_faq_repository.dart';
import 'package:runway/style/app_theme.dart';
import 'package:runway/views/support_view.dart';

void main() {
  testWidgets('renders the bundled FAQs without a backend', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.buildTheme(Brightness.light),
        home: const SupportView(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('How do I add a recurring bill?'), findsOneWidget);
    expect(find.text('How do I delete a bill?'), findsOneWidget);

    await tester.tap(find.text('How do I add a recurring bill?'));
    await tester.pumpAndSettle();

    expect(
      find.text('On the home screen, tap the + button on the top right.'),
      findsOneWidget,
    );
  });

  testWidgets('keeps email support available when FAQ loading fails', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.buildTheme(Brightness.light),
        home: SupportView(loadFaqs: _failToLoad),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('FAQs are unavailable. Email support@nullscape.dev for help.'),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.email_outlined), findsOneWidget);
  });
}

Future<List<SupportFaqEntry>> _failToLoad() {
  return Future.error(StateError('Test FAQ loading failure'));
}

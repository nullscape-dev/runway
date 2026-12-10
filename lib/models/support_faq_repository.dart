import 'package:flutter/services.dart';
import 'package:toml/toml.dart';

class SupportFaqEntry {
  final String question;
  final String answer;

  const SupportFaqEntry({required this.question, required this.answer});
}

class SupportFaqRepository {
  static const _assetPath = 'assets/support_faqs.toml';

  static Future<List<SupportFaqEntry>> load({AssetBundle? assetBundle}) async {
    final source = await (assetBundle ?? rootBundle).loadString(_assetPath);
    final document = TomlDocument.parse(source).toMap();
    final entries = document['faq'];

    if (entries is! List) {
      throw const FormatException('Expected an array of FAQ entries.');
    }

    return List<SupportFaqEntry>.unmodifiable(
      entries.map((entry) {
        if (entry is! Map ||
            entry['question'] is! String ||
            entry['answer'] is! String) {
          throw const FormatException(
            'Each FAQ entry must have a question and answer.',
          );
        }
        return SupportFaqEntry(
          question: entry['question'] as String,
          answer: entry['answer'] as String,
        );
      }),
    );
  }
}

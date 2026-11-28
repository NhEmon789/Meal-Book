import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mealmanagement/core/l10n/error_text.dart';
import 'package:mealmanagement/core/l10n/gen/app_localizations_bn.dart';
import 'package:mealmanagement/core/l10n/gen/app_localizations_en.dart';
import 'package:mealmanagement/data/repositories/repo_exception.dart';

Map<String, dynamic> load(String name) =>
    json.decode(File('lib/core/l10n/$name').readAsStringSync())
        as Map<String, dynamic>;

Set<String> keys(Map<String, dynamic> m) =>
    m.keys.where((k) => !k.startsWith('@')).toSet();

void main() {
  final bn = load('app_bn.arb');
  final en = load('app_en.arb');

  group('ARB files', () {
    test('Bangla and English have exactly the same keys', () {
      expect(keys(en).difference(keys(bn)), isEmpty,
          reason: 'in English only');
      expect(keys(bn).difference(keys(en)), isEmpty,
          reason: 'in Bangla only');
    });

    test('every {placeholder} is declared in the template and used in English', () {
      final re = RegExp(r'\{(\w+)\}');
      for (final k in keys(bn)) {
        final names = re.allMatches(bn[k] as String).map((m) => m[1]!).toSet();
        if (names.isEmpty) continue;
        final meta = bn['@$k'] as Map<String, dynamic>?;
        final declared =
            ((meta?['placeholders'] as Map?) ?? const {}).keys.toSet();
        expect(declared, names, reason: '"$k" placeholders in app_bn.arb');
        final enNames =
            re.allMatches(en[k] as String).map((m) => m[1]!).toSet();
        expect(enNames, names, reason: '"$k" placeholders differ in English');
      }
    });

    test('no value is empty', () {
      for (final k in keys(bn)) {
        expect((bn[k] as String).trim(), isNotEmpty, reason: 'bn $k');
        expect((en[k] as String).trim(), isNotEmpty, reason: 'en $k');
      }
    });

    test('the word "Due" is never used', () {
      for (final k in keys(en)) {
        expect(RegExp(r'\bdue\b', caseSensitive: false).hasMatch(en[k] as String),
            isFalse, reason: 'en $k');
      }
    });

    test('key terms from the brief', () {
      expect(bn['bazarCost'], 'বাজার খরচ');
      expect(bn['mealRate'], 'মিল রেট');
      expect(bn['totalMeals'], 'মোট মিল');
      expect(bn['guestMeal'], 'গেস্ট মিল');
      expect(bn['lunch'], 'দুপুর');
      expect(bn['dinner'], 'রাত');
      expect(bn['trash'], 'ট্র্যাশ');
      expect(bn['settledEven'], 'হিসাব সমান');
    });
  });

  group('generated localizations', () {
    final b = AppL10nBn();
    final e = AppL10nEn();

    test('pay / get wording', () {
      expect(b.willGet('৳১'), 'পাবেন ৳১');
      expect(b.mustPay('৳১'), 'দিতে হবে ৳১');
      expect(e.willGet('৳1'), 'You get ৳1');
      expect(e.mustPay('৳1'), 'You must pay ৳1');
    });

    test('app title is the same in both languages', () {
      expect(b.appTitle, e.appTitle);
    });
  });

  group('repoErrorText', () {
    final t = AppL10nBn();
    test('maps repository error codes to messages', () {
      expect(repoErrorText(t, const RepoException(RepoErrorCode.notAllowed, 'x')),
          t.errNotAllowed);
      expect(repoErrorText(t, const RepoException(RepoErrorCode.monthSettled, 'x')),
          t.monthSettledNote);
      expect(repoErrorText(t, const RepoException(RepoErrorCode.invalidData, 'x')),
          t.errGeneric);
      expect(repoErrorText(t, StateError('boom')), t.errGeneric);
    });
  });
}

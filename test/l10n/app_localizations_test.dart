import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:task_management/l10n/app_locale.dart';
import 'package:task_management/l10n/app_localizations.dart';
import 'package:task_management/l10n/l10n_extension.dart';

void main() {
  // In the app, GlobalMaterialLocalizations (via MaterialApp delegates)
  // initializes intl date data; this unit test bypasses MaterialApp, so it
  // must initialize the supported locales itself.
  setUpAll(() async {
    for (final code in ['id', 'en', 'ms']) {
      await initializeDateFormatting(code);
    }
  });

  group('AppLocalizations lookup', () {
    test('supports id, en and ms with Indonesian default copy', () {
      expect(
        AppLocalizations.supportedLocales.map((locale) => locale.languageCode),
        containsAll(<String>['id', 'en', 'ms']),
      );
      expect(lookupAppLocalizations(const Locale('id')).today, 'Hari ini');
      expect(lookupAppLocalizations(const Locale('en')).today, 'Today');
      expect(lookupAppLocalizations(const Locale('ms')).today, 'Hari ini');
      expect(lookupAppLocalizations(const Locale('ms')).project, 'Projek');
    });

    test('plural messages use the locale plural rules', () {
      final en = lookupAppLocalizations(const Locale('en'));
      expect(en.tasks(1), '1 task');
      expect(en.tasks(3), '3 tasks');
      final id = lookupAppLocalizations(const Locale('id'));
      expect(id.tasks(1), '1 task');
      expect(id.tasks(3), '3 task');
    });

    test('date, time and percent formatting follow the locale', () {
      final date = DateTime(2026, 12, 15, 21, 5);
      final id = lookupAppLocalizations(const Locale('id'));
      final en = lookupAppLocalizations(const Locale('en'));
      expect(id.formatDayDate(date), contains('Desember'));
      expect(en.formatDayDate(date), contains('December'));
      expect(id.formatTime(date), '21.05');
      // intl/CLDR separates the meridiem with U+202F, not a plain space.
      expect(en.formatTime(date), '9:05\u202FPM');
      expect(id.formatPercent(0.75), '75%');
      expect(en.formatPercent(0.75), '75%');
    });
  });

  group('DaylineLocale', () {
    test('defaults to Indonesian and ignores unsupported codes', () {
      DaylineLocale.setCode(null);
      expect(DaylineLocale.current.value, const Locale('id'));
      DaylineLocale.setCode('fr');
      expect(DaylineLocale.current.value, const Locale('id'));
      DaylineLocale.setCode('ms');
      expect(DaylineLocale.current.value, const Locale('ms'));
      DaylineLocale.setCode('id');
    });
  });
}

import 'package:flutter/widgets.dart';

/// App-wide locale selection for Dayline.
///
/// The stored language code (Hive, via the account session) is the source of
/// truth across restarts; this notifier mirrors it so changing the language
/// in the picker re-renders the whole app immediately without a restart.
class DaylineLocale {
  DaylineLocale._();

  /// Language codes offered by the picker, in display order.
  static const List<String> supportedCodes = ['id', 'en', 'ms'];

  /// Fallback language when nothing is stored yet.
  static const String defaultCode = 'id';

  /// Currently active locale; [MaterialApp] listens to this.
  static final ValueNotifier<Locale> current =
      ValueNotifier<Locale>(const Locale(defaultCode));

  /// Applies [code] when it is a supported language.
  static void setCode(String? code) {
    final normalized = supportedCodes.contains(code) ? code! : defaultCode;
    if (current.value.languageCode != normalized) {
      current.value = Locale(normalized);
    }
  }
}

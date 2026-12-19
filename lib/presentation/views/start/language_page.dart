import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:task_management/presentation/components/grouped_card/grouped_card.dart';
import 'package:task_management/presentation/components/radio/radio.dart';
import 'package:task_management/presentation/components/snackbar/snackbar.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/domain/entities/account/account_session.dart';
import 'package:task_management/presentation/components/start/start_widgets.dart';
import 'package:task_management/domain/repositories/account/account_session_service.dart';
import 'package:task_management/l10n/app_locale.dart';
import 'package:task_management/l10n/l10n_extension.dart';

class _LanguageOption {
  const _LanguageOption({
    required this.code,
    required this.title,
    required this.subtitle,
    required this.flag,
  });

  final String code;
  final String title;
  final String subtitle;
  final String flag;
}

/// Language picker with flags and 20 dp radio controls, no search.
class LanguagePage extends StatefulWidget {
  const LanguagePage({super.key});

  @override
  State<LanguagePage> createState() => _LanguagePageState();
}

class _LanguagePageState extends State<LanguagePage> {
  static const _languages = [
    _LanguageOption(
      code: 'id',
      title: 'Bahasa Indonesia',
      subtitle: 'Indonesian · id',
      flag: 'assets/flags/flag-id.svg',
    ),
    _LanguageOption(
      code: 'en',
      title: 'English',
      subtitle: 'English · en',
      flag: 'assets/flags/flag-en.svg',
    ),
    _LanguageOption(
      code: 'ms',
      title: 'Bahasa Melayu',
      subtitle: 'Malay · ms',
      flag: 'assets/flags/flag-ms.svg',
    ),
  ];

  late final AccountSessionView _session;
  late String _code;

  @override
  void initState() {
    super.initState();
    _session = AccountSessionScope.instance.current!;
    final stored = _session.languageCode;
    _code = _languages.any((language) => language.code == stored)
        ? stored
        : 'id';
  }

  Future<void> _select(String code) async {
    if (code == _code) return;
    setState(() => _code = code);
    // Re-render the whole app in the new language immediately, then persist
    // the choice in Hive through the existing session API.
    DaylineLocale.setCode(code);
    try {
      await _session.setLanguage(code);
    } catch (_) {
      if (!mounted) return;
      DaylineSnackbar.show(
        context,
        message: context.l10n.couldnTSaveLanguageChoice,
        showIcon: false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DaylineColors.canvas,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: StartNavigation(
                onBack: () => startBack(context, fallback: '/welcome'),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      context.l10n.language,
                      style: DaylineTypography.display.copyWith(
                        color: DaylineColors.heading,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      context.l10n.chooseAppLanguageNamesAreShown,
                      style: DaylineTypography.body.copyWith(
                        color: DaylineColors.muted,
                      ),
                    ),
                    const SizedBox(height: 12),
                    DaylineGroupedCard(
                      children: [
                        for (final language in _languages)
                          _LanguageRow(
                            option: language,
                            selected: language.code == _code,
                            onTap: () => _select(language.code),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      context.l10n.choiceSavedOnThisDevice,
                      style: DaylineTypography.meta.copyWith(
                        color: DaylineColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageRow extends StatelessWidget {
  const _LanguageRow({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final _LanguageOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? DaylineColors.selectedTint : DaylineColors.surface,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: DaylineColors.canvas,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: DaylineColors.canvas),
                  ),
                  child: SvgPicture.asset(
                    option.flag,
                    width: 28,
                    height: 20,
                    semanticsLabel: option.title,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        option.title,
                        style: DaylineTypography.body.copyWith(
                          fontSize: 16,
                          height: 1.25,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w400,
                          color: DaylineColors.text,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        option.subtitle,
                        style: DaylineTypography.meta.copyWith(
                          color: DaylineColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                DaylineRadio<String>(
                  value: option.code,
                  groupValue: selected ? option.code : null,
                  onChanged: (_) => onTap(),
                  semanticLabel: option.title,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

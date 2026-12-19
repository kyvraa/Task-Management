import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_management/presentation/components/add/add.dart';
import 'package:task_management/presentation/components/app_bar/app_bar.dart';
import 'package:task_management/presentation/components/avatar/avatar.dart';
import 'package:task_management/presentation/components/banner/banner.dart';
import 'package:task_management/presentation/components/button/button.dart';
import 'package:task_management/presentation/components/checkbox/checkbox.dart';
import 'package:task_management/presentation/components/chip/action_chip.dart';
import 'package:task_management/presentation/components/empty_state/empty_state.dart';
import 'package:task_management/presentation/components/fab/fab.dart';
import 'package:task_management/presentation/components/grouped_card/grouped_card.dart';
import 'package:task_management/presentation/components/radio/radio.dart';
import 'package:task_management/presentation/components/section_heading/section_heading.dart';
import 'package:task_management/presentation/components/sheet/bottom_sheet_header.dart';
import 'package:task_management/presentation/components/shimmer/shimmer.dart';
import 'package:task_management/presentation/components/snackbar/snackbar.dart';
import 'package:task_management/presentation/components/switch/switch.dart';
import 'package:task_management/presentation/components/tab_bar/tab_bar.dart';
import 'package:task_management/presentation/components/task_row/task_row.dart';
import 'package:task_management/presentation/components/text_field/text_field.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/presentation/themes/theme/theme.dart';
import 'package:task_management/presentation/themes/tokens/tokens.dart';
import 'package:task_management/l10n/app_localizations.dart';
import 'package:task_management/presentation/components/icon/icon.dart';

void main() {
  test('Dayline tokens match the design contract', () {
    expect(DaylineColors.canvas, const Color(0xFFFAF7EF));
    expect(DaylineColors.surface, const Color(0xFFFFFDF8));
    expect(DaylineColors.text, const Color(0xFF142243));
    expect(DaylineColors.heading, const Color(0xFF2C40A7));
    expect(DaylineColors.primary, const Color(0xFF2449BD));
    expect(DaylineColors.accent, const Color(0xFFF237A1));
    expect(DaylineColors.dayHighlight, const Color(0xFFF6C2AC));
    expect(DaylineColors.inkLine, const Color(0xFF8293B7));
    expect(DaylineColors.border, const Color(0xFFD4D9E5));
    expect(DaylineColors.muted, const Color(0xFF515E74));
    expect(DaylineColors.overdue, const Color(0xFFA82319));
    expect(DaylineColors.success, const Color(0xFF146344));
    expect(DaylineColors.selectedTint, const Color(0xFFE6EDFF));

    expect(DaylineRadius.card, 11);
    expect(DaylineRadius.chip, 8);
    expect(DaylineRadius.sheet, 28);
    expect(DaylineSpacing.xs, 4);
    expect(DaylineSpacing.sm, 8);
    expect(DaylineSpacing.screenMargin, 16);
    expect(DaylineSpacing.sectionGap, 12);

    expect(DaylineTypography.family, 'Space Grotesk');
    expect(DaylineTypography.display.fontSize, 31);
    expect(DaylineTypography.display.fontWeight, FontWeight.w700);
    expect(
      DaylineTypography.display.letterSpacing,
      closeTo(-0.7, 0.0001),
    );
    expect(DaylineTypography.display.height, closeTo(39 / 31, 0.0001));
    expect(DaylineTypography.title.fontSize, 24);
    expect(DaylineTypography.title.height, closeTo(32 / 24, 0.0001));
    expect(DaylineTypography.section.fontSize, 17);
    expect(DaylineTypography.section.fontWeight, FontWeight.w500);
    expect(DaylineTypography.section.height, closeTo(23 / 17, 0.0001));
    expect(DaylineTypography.body.fontSize, 14);
    expect(DaylineTypography.body.height, closeTo(19 / 14, 0.0001));
    expect(DaylineTypography.meta.fontSize, 12);
    expect(DaylineTypography.meta.height, closeTo(16 / 12, 0.0001));
  });

  testWidgets('theme uses Dayline canvas, shape, and typography', (
    tester,
  ) async {
    final theme = themeData();
    expect(theme.scaffoldBackgroundColor, DaylineColors.canvas);
    expect(theme.colorScheme.surface, DaylineColors.surface);
    expect(theme.colorScheme.primary, DaylineColors.primary);
    expect(theme.colorScheme.secondary, DaylineColors.accent);
    expect(theme.textTheme.bodyMedium?.fontFamily, 'Space Grotesk');
    expect(theme.textTheme.bodyMedium?.fontSize, 14);
    expect(theme.textTheme.bodyMedium?.height, closeTo(19 / 14, 0.0001));
    expect(theme.textTheme.displayLarge?.fontSize, 31);
    expect(theme.floatingActionButtonTheme.backgroundColor, DaylineColors.accent);
    expect(theme.bottomSheetTheme.backgroundColor, DaylineColors.surface);
    expect(theme.appBarTheme.backgroundColor, DaylineColors.canvas);
  });

  testWidgets('core Dayline components render and expose expected copy', (
    tester,
  ) async {
    // The showcase ListView is taller than the default 800x600 test
    // viewport, so lower children (banner, avatar, task row, ...) are
    // never built. Give it room instead of scrolling per assertion.
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('id'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: themeData(),
        home: Scaffold(
          appBar: const DaylineAppBar(title: Text('Pengaturan')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const DaylineSectionHeading(title: 'Terlambat'),
              const SizedBox(height: 12),
              DaylineButton(label: 'Simpan', onPressed: () {}),
              const SizedBox(height: 12),
              const DaylineActionChip(label: 'Semua', selected: true),
              const SizedBox(height: 12),
              const DaylineTextField(hintText: 'Cari task', search: true),
              const SizedBox(height: 12),
              DaylineCheckbox(value: true, onChanged: (_) {}),
              DaylineRadio<int>(value: 1, groupValue: 1, onChanged: (_) {}),
              DaylineSwitch(value: true, onChanged: (_) {}),
              const DaylineGroupedCard(
                children: [
                  DaylineGroupedRow(
                    title: 'Pengingat',
                    icon: DaylineIcons.bell,
                  ),
                  DaylineGroupedRow(title: 'Bahasa', subtitle: 'Indonesia'),
                ],
              ),
              const SizedBox(height: 12),
              const DaylineBanner(
                message: 'Offline · 1 perubahan menunggu sinkronisasi',
              ),
              const SizedBox(height: 12),
              const DaylineAvatar(name: 'Ayu Lestari'),
              const SizedBox(height: 12),
              const DaylineShimmerLine(animate: false),
              const SizedBox(height: 12),
              const DaylineShimmerCard(animate: false),
              const SizedBox(height: 12),
              const DaylineShimmerCircle(animate: false),
              const SizedBox(height: 12),
              const DaylineShimmerChip(animate: false),
              const SizedBox(height: 12),
              DaylineTaskRow(
                title: 'Kerjakan Bab 3',
                subtitle: 'Tenggat Jumat',
                onToggle: (_) {},
              ),
              const DaylineEmptyState(
                title: 'Belum ada task',
                description: 'Task baru akan muncul di sini.',
              ),
              const DaylineBottomSheetHeader(title: 'Tambah task'),
              const DaylineSnackbar(
                message: 'Task selesai',
                actionLabel: 'Urungkan',
              ),
              const SizedBox(height: 12),
              Builder(
                builder: (context) => DaylineButton(
                  label: 'Tampilkan snackbar',
                  onPressed: () => DaylineSnackbar.show(
                    context,
                    message: 'Task selesai',
                    actionLabel: 'Urungkan',
                    onAction: () {},
                  ),
                ),
              ),
            ],
          ),
          floatingActionButton: DaylineFab(onPressed: () {}),
          bottomNavigationBar: DaylineTabBar(
            items: const [
              DaylineTabItem(icon: DaylineIcons.sun, label: 'Hari ini'),
              DaylineTabItem(
                icon: DaylineIcons.inbox,
                label: 'Inbox',
                badgeCount: 3,
              ),
              DaylineTabItem(icon: DaylineIcons.calendar, label: 'Kalender'),
              DaylineTabItem(icon: DaylineIcons.folder, label: 'Project'),
              DaylineTabItem(icon: DaylineIcons.clock, label: 'Mendatang'),
            ],
            selectedIndex: 1,
            onSelected: (_) {},
          ),
        ),
      ),
    );

    expect(find.text('Pengaturan'), findsOneWidget);
    expect(find.text('Terlambat'), findsOneWidget);
    expect(find.text('Simpan'), findsOneWidget);
    expect(find.text('Semua'), findsOneWidget);
    expect(find.text('Cari task'), findsOneWidget);
    expect(find.text('Pengingat'), findsOneWidget);
    expect(
      find.text('Offline · 1 perubahan menunggu sinkronisasi'),
      findsOneWidget,
    );
    expect(find.text('AL'), findsOneWidget);
    expect(find.text('Kerjakan Bab 3'), findsOneWidget);
    expect(find.text('Belum ada task'), findsOneWidget);
    expect(find.text('Tambah task'), findsOneWidget);
    expect(find.text('Task selesai'), findsOneWidget);
    expect(tester.getSize(find.byType(DaylineButton).first).height, 52);

    final selectedTab = tester.widget<Text>(find.text('Inbox'));
    expect(selectedTab.style?.fontWeight, FontWeight.w700);
    expect(selectedTab.style?.color, DaylineColors.heading);

    final emptyTitle = tester.widget<Text>(find.text('Belum ada task'));
    expect(emptyTitle.textAlign, TextAlign.center);
  });

  testWidgets('password field toggles visibility with the eye icon', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('id'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: themeData(),
        home: const Scaffold(
          body: Center(
            child: DaylineTextField(
              hintText: 'Kata sandi',
              obscureText: true,
            ),
          ),
        ),
      ),
    );

    expect(find.byIcon(DaylineIcons.eye), findsOneWidget);
    expect(find.byIcon(DaylineIcons.eyeOff), findsNothing);

    await tester.tap(find.byIcon(DaylineIcons.eye));
    await tester.pump();

    expect(find.byIcon(DaylineIcons.eyeOff), findsOneWidget);
    expect(find.byIcon(DaylineIcons.eye), findsNothing);
  });

  testWidgets('AddButton renders the pink Dayline FAB', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('id'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: themeData(),
        home: Scaffold(
          body: AddButton(onCreate: (_) {}),
        ),
      ),
    );

    expect(find.byType(DaylineFab), findsOneWidget);
    expect(find.byIcon(DaylineIcons.plus), findsOneWidget);
  });
}

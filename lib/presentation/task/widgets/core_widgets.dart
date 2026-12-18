import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:task_management/common/components/components.dart';
import 'package:task_management/common/style/colors/colors.dart';
import 'package:task_management/common/style/font/font.dart';
import 'package:task_management/common/style/tokens/tokens.dart';
import 'package:task_management/domain/account_session.dart';
import 'package:task_management/domain/entities/task_entities.dart';
import 'package:task_management/domain/task/task_actions.dart';
import 'package:task_management/domain/task/task_lifecycle.dart';
import 'package:task_management/domain/task/task_schedule.dart';
import 'package:task_management/domain/task/task_views.dart';
import 'package:task_management/presentation/sheets/account_overlays.dart';
import 'package:task_management/presentation/sheets/task_sheet_actions.dart';
import 'package:task_management/presentation/task/bloc/export.dart';

const List<String> _weekdayNames = [
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
  'Minggu',
];

const List<String> _weekdayShortNames = [
  'Sen',
  'Sel',
  'Rab',
  'Kam',
  'Jum',
  'Sab',
  'Min',
];

const List<String> _monthNames = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

const List<String> _monthShortNames = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

String weekdayName(DateTime value) => _weekdayNames[value.weekday - 1];

String weekdayShortName(DateTime value) =>
    _weekdayShortNames[value.weekday - 1];

String monthName(DateTime value) => _monthNames[value.month - 1];

String monthShortName(DateTime value) => _monthShortNames[value.month - 1];

String formatDayDateId(DateTime value) =>
    '${weekdayName(value)}, ${value.day} ${monthName(value)}';

String formatMonthYearId(DateTime value) =>
    '${monthName(value)} ${value.year}';

String formatShortDateId(DateTime value) =>
    '${value.day} ${monthShortName(value)}';

String formatTimeId(DateTime value) {
  final local = value.toLocal();
  return '${local.hour.toString().padLeft(2, '0')}.'
      '${local.minute.toString().padLeft(2, '0')}';
}

bool isSameLocalDay(DateTime? a, DateTime? b) {
  if (a == null || b == null) return false;
  final left = a.toLocal();
  final right = b.toLocal();
  return left.year == right.year &&
      left.month == right.month &&
      left.day == right.day;
}

String capitalizeId(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) return trimmed;
  return '${trimmed[0].toUpperCase()}${trimmed.substring(1)}';
}

String prettifyProjectId(String? id) {
  if (id == null || id.trim().isEmpty) return 'Tanpa project';
  final spaced = id.trim().replaceAll(RegExp(r'[-_]+'), ' ');
  return spaced
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .map(capitalizeId)
      .join(' ');
}

String projectLabel(TaskEntities task) =>
    prettifyProjectId(task.metadata.projectId);

String priorityLabelId(Priority priority) => switch (priority) {
      Priority.low => 'Rendah',
      Priority.medium => 'Sedang',
      Priority.high => 'Tinggi',
    };

String statusLabelId(TaskStatus status) => switch (status) {
      TaskStatus.toDo => 'Belum dikerjakan',
      TaskStatus.inProgress => 'Sedang dikerjakan',
      TaskStatus.blocked => 'Tertahan',
      TaskStatus.done => 'Selesai',
      TaskStatus.cancelled => 'Dibatalkan',
    };

bool _hasClockTime(DateTime value, {bool dateOnly = false}) {
  if (dateOnly) return false;
  final local = value.toLocal();
  return local.hour != 0 || local.minute != 0;
}

String taskMetaLine(TaskEntities task, DateTime now) {
  final parts = <String>[];
  if (task.metadata.projectId != null &&
      task.metadata.projectId!.trim().isNotEmpty) {
    parts.add(projectLabel(task));
  }
  final planned = task.effectivePlanned;
  final deadline = task.effectiveDeadline;
  if (task.status == TaskStatus.done) {
    final completedAt = task.metadata.completedAt;
    if (completedAt != null) {
      parts.add(
        isSameLocalDay(completedAt, now)
            ? 'Selesai ${formatTimeId(completedAt)}'
            : 'Selesai ${formatShortDateId(completedAt)}',
      );
    } else {
      parts.add('Selesai');
    }
  } else if (task.status == TaskStatus.cancelled) {
    parts.add('Dibatalkan');
  } else if (task.isOverdueAt(now) && deadline != null) {
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    parts.add(
      isSameLocalDay(deadline, yesterday)
          ? 'Tenggat kemarin'
          : 'Tenggat ${formatShortDateId(deadline)}',
    );
  } else if (planned != null && isSameLocalDay(planned, now)) {
    parts.add(
      _hasClockTime(planned, dateOnly: task.metadata.plannedDateOnly)
          ? 'Rencana ${formatTimeId(planned)}'
          : 'Rencana hari ini',
    );
  } else if (deadline != null && isSameLocalDay(deadline, now)) {
    parts.add(
      _hasClockTime(deadline, dateOnly: task.metadata.deadlineDateOnly)
          ? 'Tenggat ${formatTimeId(deadline)}'
          : 'Tenggat hari ini',
    );
  } else if (planned != null) {
    final sameTime = _hasClockTime(
      planned,
      dateOnly: task.metadata.plannedDateOnly,
    );
    parts.add(
      sameTime
          ? 'Rencana ${formatShortDateId(planned)} · ${formatTimeId(planned)}'
          : 'Rencana ${formatShortDateId(planned)}',
    );
  } else if (deadline != null) {
    final sameTime = _hasClockTime(
      deadline,
      dateOnly: task.metadata.deadlineDateOnly,
    );
    parts.add(
      sameTime
          ? 'Tenggat ${formatShortDateId(deadline)} · ${formatTimeId(deadline)}'
          : 'Tenggat ${formatShortDateId(deadline)}',
    );
  } else {
    parts.add('Belum dijadwalkan');
  }
  if (task.metadata.blocked && task.status != TaskStatus.done) {
    parts.add('Tertahan');
  }
  return parts.isEmpty ? 'Belum dijadwalkan' : parts.join(' · ');
}

String relativeDayLabel(DateTime day, DateTime now) {
  final today = taskDay(now);
  final target = taskDay(day);
  if (target == today) return 'Hari ini';
  if (target == DateTime(today.year, today.month, today.day - 1)) {
    return 'Kemarin';
  }
  if (target == DateTime(today.year, today.month, today.day + 1)) {
    return 'Besok';
  }
  return formatDayDateId(target);
}

String scheduleDescription(TaskEntities task) {
  final planned = task.effectivePlanned;
  final deadline = task.effectiveDeadline;
  if (planned == null && deadline == null) return 'Belum dijadwalkan';
  final parts = <String>[];
  if (planned != null) {
    final time = _hasClockTime(
      planned,
      dateOnly: task.metadata.plannedDateOnly,
    );
    parts.add(
      time
          ? '${formatDayDateId(planned)} · ${formatTimeId(planned)}'
          : formatDayDateId(planned),
    );
  }
  if (deadline != null) {
    final time = _hasClockTime(
      deadline,
      dateOnly: task.metadata.deadlineDateOnly,
    );
    parts.add(
      time
          ? '${formatDayDateId(deadline)} · ${formatTimeId(deadline)}'
          : formatDayDateId(deadline),
    );
  }
  return parts.join(' · ');
}

/// Square 48 dp icon button used by Dayline app bars and headers.
class DaylineSquareIconButton extends StatelessWidget {
  const DaylineSquareIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.label,
    this.tooltip,
    this.radius = 12,
    this.borderColor = DaylineColors.border,
    this.backgroundColor = DaylineColors.surface,
    this.iconColor = DaylineColors.text,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? label;
  final String? tooltip;
  final double radius;
  final Color borderColor;
  final Color backgroundColor;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    final semantics = label ?? tooltip ?? '';
    final button = Semantics(
      button: true,
      enabled: onPressed != null,
      label: semantics,
      child: Material(
        color: backgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: BorderSide(color: borderColor),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox(
            width: DaylineSpacing.touchTarget,
            height: DaylineSpacing.touchTarget,
            child: Icon(icon, size: 22, color: iconColor),
          ),
        ),
      ),
    );
    return tooltip == null
        ? button
        : Tooltip(message: tooltip!, child: button);
  }
}

/// Search action with the shared Dayline square box.
class CoreSearchButton extends StatelessWidget {
  const CoreSearchButton({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => DaylineSquareIconButton(
        icon: LucideIcons.search,
        label: 'Cari task',
        tooltip: 'Cari task',
        onPressed: onPressed ?? () => context.push('/search'),
      );
}

/// Account avatar that opens the auth or guest account popper.
class CoreAccountButton extends StatelessWidget {
  const CoreAccountButton({super.key});

  @override
  Widget build(BuildContext context) => const DaylineAccountMenuButton();
}

/// Menu action that opens the core navigation sheet.
class CoreMenuButton extends StatelessWidget {
  const CoreMenuButton({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => DaylineSquareIconButton(
        icon: LucideIcons.list,
        label: 'Buka menu',
        tooltip: 'Buka menu',
        radius: 14,
        onPressed: onPressed ?? () => showCoreMenu(context),
      );
}

/// Large root-screen header with subtitle above the display title.
class CoreRootHeader extends StatelessWidget {
  const CoreRootHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const <Widget>[],
    this.padding = const EdgeInsets.fromLTRB(16, 8, 16, 12),
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (subtitle != null) ...[
                  Text(
                    subtitle!,
                    style: DaylineTypography.meta.copyWith(
                      color: DaylineColors.muted,
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
                Text(
                  title,
                  style: DaylineTypography.display.copyWith(
                    color: DaylineColors.heading,
                  ),
                ),
              ],
            ),
          ),
          if (actions.isNotEmpty) ...[
            const SizedBox(width: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < actions.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  actions[i],
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Compact app bar with a square back control and optional actions.
class CoreAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CoreAppBar({
    super.key,
    this.title,
    this.showBack = true,
    this.onBack,
    this.actions = const <Widget>[],
    this.bottom,
  });

  final String? title;
  final bool showBack;
  final VoidCallback? onBack;
  final List<Widget> actions;
  final PreferredSizeWidget? bottom;

  @override
  Size get preferredSize =>
      Size.fromHeight(56 + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) {
    final navigator = Navigator.of(context);
    return DaylineAppBar(
      automaticallyImplyLeading: false,
      leading: showBack
          ? Center(
              child: DaylineSquareIconButton(
                icon: LucideIcons.arrowLeft,
                label: 'Kembali',
                tooltip: 'Kembali',
                radius: 16,
                onPressed: onBack ??
                    () {
                      if (navigator.canPop()) {
                        navigator.pop();
                      } else {
                        context.go('/homepage');
                      }
                    },
              ),
            )
          : null,
      title: title == null
          ? null
          : Text(
              title!,
              style: DaylineTypography.section.copyWith(
                color: DaylineColors.text,
              ),
            ),
      actions: actions.isEmpty
          ? null
          : [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < actions.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      actions[i],
                    ],
                  ],
                ),
              ),
            ],
      bottom: bottom,
    );
  }
}

/// Shows an offline or pending-sync banner from the active account session.
class CoreSyncBanner extends StatelessWidget {
  const CoreSyncBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final session = AccountSessionScope.service?.current;
    if (session == null) return const SizedBox.shrink();
    return StreamBuilder<String>(
      stream: session.statusChanges,
      initialData: session.status,
      builder: (context, snapshot) {
        final status = (snapshot.data ?? session.status).toLowerCase();
        final pending = status.contains('pending');
        final offline = status.contains('offline') || status.contains('cache');
        if (!pending && !offline) return const SizedBox.shrink();
        final message = pending
            ? 'Menunggu sinkronisasi · perubahan tersimpan di perangkat ini'
            : 'Offline · perubahan tersimpan di perangkat ini';
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: DaylineBanner(message: message),
        );
      },
    );
  }
}

/// Section unit that keeps the heading and content together.
class CoreSection extends StatelessWidget {
  const CoreSection({
    super.key,
    required this.title,
    required this.child,
    this.trailing,
    this.padding = const EdgeInsets.only(bottom: 16),
  });

  final String title;
  final Widget child;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DaylineSectionHeading(title: title, trailing: trailing),
          const SizedBox(height: DaylineSpacing.sectionGap),
          child,
        ],
      ),
    );
  }
}

/// Surface panel with the Dayline card radius and subtle border.
class CorePanel extends StatelessWidget {
  const CorePanel({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.margin = EdgeInsets.zero,
    this.backgroundColor = DaylineColors.surface,
    this.borderColor = DaylineColors.border,
    this.radius = DaylineRadius.card,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final Color backgroundColor;
  final Color borderColor;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: margin,
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: borderColor),
        ),
        child: child,
      ),
    );
  }
}

/// Compact metric card used by Today and Insights summaries.
class CoreSummaryMetric extends StatelessWidget {
  const CoreSummaryMetric({
    super.key,
    required this.label,
    required this.value,
    required this.valueColor,
    this.backgroundColor = DaylineColors.surface,
    this.borderColor = DaylineColors.inkLine,
  });

  final String label;
  final String value;
  final Color valueColor;
  final Color backgroundColor;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1.1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: DaylineTypography.section.copyWith(color: valueColor),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: DaylineTypography.meta.copyWith(
              fontSize: 11,
              height: 15 / 11,
              color: DaylineColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}

/// Shimmer placeholders for a loading task screen.
class CoreLoadingList extends StatelessWidget {
  const CoreLoadingList({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: const [
          Row(
            children: [
              Expanded(child: DaylineShimmerCard(height: 68)),
              SizedBox(width: 16),
              Expanded(child: DaylineShimmerCard(height: 68)),
              SizedBox(width: 16),
              Expanded(child: DaylineShimmerCard(height: 68)),
            ],
          ),
          SizedBox(height: 20),
          DaylineShimmerLine(width: 132),
          SizedBox(height: 12),
          DaylineShimmerCard(height: 152),
          SizedBox(height: 20),
          DaylineShimmerLine(width: 112),
          SizedBox(height: 12),
          DaylineShimmerCard(height: 120),
        ],
      ),
    );
  }
}

/// Centered error state with the offline illustration and retry action.
class CoreErrorState extends StatelessWidget {
  const CoreErrorState({
    super.key,
    this.title = 'Gagal memuat task',
    this.description =
        'Koneksi terputus. Task yang belum tersinkron tetap tersimpan di perangkat ini.',
    this.onRetry,
    this.retryLabel = 'Coba lagi',
  });

  final String title;
  final String description;
  final VoidCallback? onRetry;
  final String retryLabel;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              'assets/illustrations/offline-cloud.svg',
              width: 170,
              height: 134,
              semanticsLabel: 'Koneksi terputus',
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: DaylineTypography.title.copyWith(
                color: DaylineColors.heading,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              description,
              textAlign: TextAlign.center,
              style: DaylineTypography.body.copyWith(
                color: DaylineColors.muted,
              ),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 20),
              DaylineButton(
                label: retryLabel,
                expand: true,
                onPressed: onRetry,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Centered empty state using the shared illustration and title styling.
class CoreEmptyState extends StatelessWidget {
  const CoreEmptyState({
    super.key,
    required this.title,
    this.description,
    this.action,
    this.icon,
    this.illustration,
    this.padding = const EdgeInsets.fromLTRB(24, 24, 24, 32),
  });

  final String title;
  final String? description;
  final Widget? action;
  final IconData? icon;
  final Widget? illustration;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final visual = illustration ??
        (icon != null
            ? DaylineIconBox(icon: icon!, size: 64, iconSize: 30)
            : SvgPicture.asset(
                'assets/illustrations/offline-cloud.svg',
                width: 170,
                height: 134,
                semanticsLabel: title,
              ));
    return Center(
      child: Padding(
        padding: padding,
        child: DaylineEmptyState(
          title: title,
          description: description,
          illustration: visual,
          action: action,
          padding: EdgeInsets.zero,
        ),
      ),
    );
  }
}

/// Toggles a task between done and todo through the guarded domain action.
void toggleTaskCompletion(BuildContext context, TaskEntities task) {
  final next = task.complete ? TaskStatus.toDo : TaskStatus.done;
  final result = changeStatus(task, next);
  if (!result.isSuccess) {
    DaylineSnackbar.show(
      context,
      message: result.error ?? 'Tidak dapat mengubah status task.',
      showIcon: false,
    );
    return;
  }
  if (task.id == null) return;
  final bloc = context.read<TaskBloc>();
  bloc.add(UpdateTasksEvemts(update: result.task!));
  if (next == TaskStatus.done) {
    showTaskCompleteSnackbar(
      context,
      onUndo: () => bloc.add(UpdateTasksEvemts(update: task)),
    );
  }
}

/// Grouped card of Dayline task rows wired to detail and completion.
class CoreTaskRows extends StatelessWidget {
  const CoreTaskRows({
    super.key,
    required this.tasks,
    required this.now,
    this.showCheckbox = true,
    this.onToggle,
    this.onTap,
    this.subtitleBuilder,
    this.trailingBuilder,
  });

  final List<TaskEntities> tasks;
  final DateTime now;
  final bool showCheckbox;
  final ValueChanged<TaskEntities>? onToggle;
  final ValueChanged<TaskEntities>? onTap;
  final String Function(TaskEntities task)? subtitleBuilder;
  final Widget Function(TaskEntities task)? trailingBuilder;

  @override
  Widget build(BuildContext context) {
    return DaylineGroupedCard(
      children: [
        for (final task in tasks)
          DaylineTaskRow(
            title: task.task.title,
            subtitle: subtitleBuilder?.call(task) ??
                taskMetaLine(task, now),
            completed: task.status == TaskStatus.done,
            overdue: task.isOverdueAt(now),
            showCheckbox: showCheckbox,
            onToggle: showCheckbox
                ? (_) {
                    if (onToggle != null) {
                      onToggle!(task);
                    } else {
                      toggleTaskCompletion(context, task);
                    }
                  }
                : null,
            onTap: () {
              if (onTap != null) {
                onTap!(task);
              } else if (task.id != null) {
                context.push(
                  '/task/${Uri.encodeComponent(task.id!)}',
                );
              }
            },
            trailing: trailingBuilder?.call(task),
          ),
      ],
    );
  }
}

class _MenuEntry {
  const _MenuEntry({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.route,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String route;
}

const List<_MenuEntry> _coreMenuEntries = [
  _MenuEntry(
    icon: LucideIcons.trendingUp,
    title: 'Insights',
    subtitle: 'Ringkasan penyelesaian dan rentetan',
    route: '/analytics',
  ),
  _MenuEntry(
    icon: LucideIcons.timer,
    title: 'Focus View',
    subtitle: 'Kerjakan satu task yang paling mendesak',
    route: '/focus',
  ),
  _MenuEntry(
    icon: LucideIcons.clock,
    title: 'Aktivitas',
    subtitle: 'Riwayat perubahan status task',
    route: '/activity',
  ),
  _MenuEntry(
    icon: LucideIcons.trash2,
    title: 'Sampah',
    subtitle: 'Task yang sudah dibuang',
    route: '/trash',
  ),
  _MenuEntry(
    icon: LucideIcons.users,
    title: 'Akun & ruang',
    subtitle: 'Masuk, workspace, dan impor task guest',
    route: '/account',
  ),
  _MenuEntry(
    icon: LucideIcons.user,
    title: 'Profil & pengaturan',
    subtitle: 'Ringkasan dan preferensi pengingat',
    route: '/profile',
  ),
];

const List<_MenuEntry> _productivityEntries = [
  _MenuEntry(
    icon: LucideIcons.timer,
    title: 'Pomodoro',
    subtitle: 'Sesi fokus dan jeda',
    route: '/tools/focus',
  ),
  _MenuEntry(
    icon: LucideIcons.checkCircle,
    title: 'Kebiasaan',
    subtitle: 'Kebiasaan harian mingguan',
    route: '/tools/habits',
  ),
  _MenuEntry(
    icon: LucideIcons.grid,
    title: 'Matriks',
    subtitle: 'Urgensi dan kepentingan',
    route: '/tools/matrix',
  ),
  _MenuEntry(
    icon: LucideIcons.squareKanban,
    title: 'Kanban',
    subtitle: 'Papan kerja per tahap',
    route: '/tools/kanban',
  ),
  _MenuEntry(
    icon: LucideIcons.flag,
    title: 'Tujuan',
    subtitle: 'Target mingguan dan bulanan',
    route: '/tools/goals',
  ),
  _MenuEntry(
    icon: LucideIcons.stickyNote,
    title: 'Catatan',
    subtitle: 'Catatan cepat untuk task',
    route: '/tools/notes',
  ),
  _MenuEntry(
    icon: LucideIcons.users,
    title: 'Workspace',
    subtitle: 'Kolaborasi, peran, dan undangan',
    route: '/workspace',
  ),
  _MenuEntry(
    icon: LucideIcons.flag,
    title: 'Milestone & perencanaan',
    subtitle: 'Dependensi, beban kerja, dan laporan tim',
    route: '/planning',
  ),
];

Future<void> _openShareToTask(BuildContext context) async {
  final state = context.read<TaskBloc>().state;
  final ids = <String>{};
  if (state is TaskSuccess) {
    for (final task in state.task!) {
      final id = task.metadata.projectId;
      if (id != null && id.trim().isNotEmpty) ids.add(id);
    }
  }
  final sorted = ids.toList()..sort();
  final draft = await showShareToTaskSheet(
    context,
    projects: [
      for (final id in sorted)
        DaylineProjectOption(id: id, name: prettifyProjectId(id)),
    ],
  );
  if (draft == null || !context.mounted) return;
  final task = quickCreateTask(draft.title, projectId: draft.projectId);
  context.read<TaskBloc>().add(AddTasksEvents(task: task));
  DaylineSnackbar.show(
    context,
    message: 'Task disimpan ke Inbox',
  );
}

/// Opens the shared Dayline navigation sheet.
Future<void> showCoreMenu(BuildContext context) {
  final router = GoRouter.of(context);
  final hostContext = context;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: DaylineColors.surface,
    barrierColor: DaylineColors.scrim,
    shape: const RoundedRectangleBorder(borderRadius: DaylineRadius.sheetTop),
    builder: (sheetContext) {
      Widget row(_MenuEntry entry) => DaylineGroupedRow(
            icon: entry.icon,
            title: entry.title,
            subtitle: entry.subtitle,
            onTap: () {
              Navigator.of(sheetContext).pop();
              router.push(entry.route);
            },
          );

      return ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(sheetContext).size.height * 0.86,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const DaylineBottomSheetHeader(title: 'Menu'),
              const SizedBox(height: 16),
              DaylineGroupedCard(
                children: [for (final entry in _coreMenuEntries) row(entry)],
              ),
              const SizedBox(height: 16),
              const DaylineSectionHeading(title: 'Alat produktivitas'),
              const SizedBox(height: DaylineSpacing.sectionGap),
              DaylineGroupedCard(
                children: [
                  for (final entry in _productivityEntries) row(entry),
                ],
              ),
              const SizedBox(height: 16),
              DaylineGroupedCard(
                children: [
                  DaylineGroupedRow(
                    icon: LucideIcons.share2,
                    title: 'Simpan dari share',
                    subtitle: 'Tempel tautan atau judul dari browser',
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      _openShareToTask(hostContext);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Convenience grouping of visible tasks by local planned/deadline day.
Map<DateTime, List<TaskEntities>> groupedUpcomingTasks(
  List<TaskEntities> tasks,
  DateTime now,
) {
  final groups = <DateTime, List<TaskEntities>>{};
  for (final task in upcomingTasks(tasks, now)) {
    final day = taskDayOf(task);
    if (day == null) continue;
    groups.putIfAbsent(day, () => []).add(task);
  }
  return groups;
}

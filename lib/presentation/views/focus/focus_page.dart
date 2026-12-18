import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:task_management/presentation/components/components.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/tokens/tokens.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/focus.dart';
import 'package:task_management/domain/entities/task/task_actions.dart';
import 'package:task_management/domain/entities/task/task_checklist.dart';
import 'package:task_management/domain/entities/task/task_lifecycle.dart';
import 'package:task_management/domain/entities/task/task_schedule.dart';
import 'package:task_management/presentation/components/sheets/task_sheet_actions.dart';
import 'package:task_management/presentation/viewmodel/task/export.dart';
import 'package:task_management/presentation/components/task/core_widgets.dart';
import 'package:task_management/l10n/l10n_extension.dart';
import 'package:task_management/l10n/labels.dart';

/// A small, ordered set of work that needs attention now.
///
/// Focus View is intentionally narrower than Today: overdue work comes first,
/// then in-progress work, then tasks planned for or due today. It reads the
/// same task BLoC snapshot as the other views, so completing an item updates
/// every view without a separate subscription.
class FocusPage extends StatefulWidget {
  const FocusPage({super.key});

  @override
  State<FocusPage> createState() => _FocusPageState();
}

class _FocusPageState extends State<FocusPage> {
  String? _selectedId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TaskBloc, TaskState>(
      builder: (context, state) {
        const appBar = CoreAppBar(actions: [CoreMenuButton()]);
        if (state is TaskFailed) {
          return Scaffold(
            backgroundColor: DaylineColors.canvas,
            appBar: appBar,
            body: CoreErrorState(
              title: context.l10n.couldnTLoadFocus,
              onRetry: () => context.read<TaskBloc>().add(GetTasksEvents()),
            ),
          );
        }
        if (state is! TaskSuccess) {
          return const Scaffold(
            backgroundColor: DaylineColors.canvas,
            appBar: appBar,
            body: CoreLoadingList(kind: DaylineShimmerKind.taskDetail),
          );
        }
        final now = DateTime.now();
        final entries = focusTasks(state.task!, now);
        if (entries.isEmpty) {
          return Scaffold(
            backgroundColor: DaylineColors.canvas,
            appBar: appBar,
            body: CoreEmptyState(
              title: context.l10n.nothingNeedsFocus,
              description: context.l10n.planOrStartTasksToSee,
              icon: LucideIcons.flag,
              action: DaylineButton(
                label: context.l10n.back,
                variant: DaylineButtonVariant.outline,
                expand: true,
                onPressed: () => _exit(context),
              ),
            ),
          );
        }
        var selected = entries.first;
        if (_selectedId != null) {
          for (final entry in entries) {
            if (entry.task.id == _selectedId) {
              selected = entry;
              break;
            }
          }
        }
        final checklist = selected.task.metadata.checklist;
        return Scaffold(
          backgroundColor: DaylineColors.canvas,
          appBar: appBar,
          bottomNavigationBar: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: DaylineButton(
                      label: context.l10n.exitFocus,
                      variant: DaylineButtonVariant.outline,
                      expand: true,
                      onPressed: () => _exit(context),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DaylineButton(
                      label: context.l10n.markDone,
                      expand: true,
                      onPressed: () => _complete(context, selected.task),
                    ),
                  ),
                ],
              ),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              const CoreSyncBanner(),
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      context.l10n.focus,
                      style: DaylineTypography.title.copyWith(
                        color: DaylineColors.heading,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${projectLabel(context.l10n, selected.task)} · '
                      '${_reasonLabel(selected.reason)}',
                      style: DaylineTypography.body.copyWith(
                        color: DaylineColors.muted,
                      ),
                    ),
                    if (entries.length > 1) ...[
                      const SizedBox(height: 4),
                      Text(
                        context.l10n.ofTasks((entries.indexOf(selected) + 1).toString(), context.l10n.formatNumber(entries.length)),
                        style: DaylineTypography.meta.copyWith(
                          color: DaylineColors.muted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              CoreSection(
                title: selected.task.task.title,
                child: Text(
                  _scheduleLine(selected.task),
                  style: DaylineTypography.meta.copyWith(
                    color: DaylineColors.muted,
                  ),
                ),
              ),
              CoreSection(
                title: checklist.isEmpty ? context.l10n.focusSteps : context.l10n.checklist,
                child: DaylineGroupedCard(
                  children: [
                    for (final item in checklist)
                      DaylineTaskRow(
                        title: item.title,
                        subtitle: item.done
                            ? context.l10n.done
                            : item.required
                                ? context.l10n.requiredLabel
                                : context.l10n.nextSteps,
                        completed: item.done,
                        showCheckbox: true,
                        onToggle: (_) =>
                            _toggleChecklist(context, selected.task, item),
                      ),
                    DaylineGroupedRow(
                      icon: LucideIcons.arrowRight,
                      title: context.l10n.changeFocusTask,
                      subtitle: entries.length > 1
                          ? context.l10n.pickAnotherActiveTask
                          : context.l10n.onlyOneActiveTask,
                      showChevron: true,
                      onTap: entries.length > 1
                          ? () => _pick(context, entries)
                          : null,
                    ),
                    DaylineGroupedRow(
                      icon: LucideIcons.flag,
                      title: context.l10n.openTaskDetails,
                      subtitle: context.l10n.seeAllSettings,
                      showChevron: true,
                      onTap: selected.task.id == null
                          ? null
                          : () => context.push(
                                '/task/${Uri.encodeComponent(selected.task.id!)}',
                              ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _scheduleLine(TaskEntities task) {
    final deadline = task.effectiveDeadline;
    if (deadline != null) {
      return context.l10n.due((formatDayDate(context.l10n, deadline.toLocal())).toString());
    }
    final planned = task.effectivePlanned;
    if (planned != null) {
      return context.l10n.planned2((formatDayDate(context.l10n, planned.toLocal())).toString());
    }
    return context.l10n.notScheduled;
  }

  String _reasonLabel(FocusReason reason) => switch (reason) {
        FocusReason.overdue => context.l10n.overdue,
        FocusReason.inProgress => context.l10n.inProgress2,
        FocusReason.today => context.l10n.today,
      };

  void _exit(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      context.go('/homepage');
    }
  }

  Future<void> _toggleChecklist(
    BuildContext context,
    TaskEntities task,
    ChecklistItem item,
  ) async {
    if (task.id == null) return;
    final bloc = context.read<TaskBloc>();
    final updated = await bloc.toggleChecklist(task, item.id, done: !item.done);
    bloc.add(UpdateTasksEvemts(update: updated));
  }

  Future<void> _pick(BuildContext context, List<FocusEntry> entries) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: DaylineColors.surface,
      barrierColor: DaylineColors.scrim,
      shape: const RoundedRectangleBorder(borderRadius: DaylineRadius.sheetTop),
      builder: (sheetContext) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DaylineBottomSheetHeader(title: context.l10n.pickFocusTask),
            const SizedBox(height: 16),
            DaylineGroupedCard(
              children: [
                for (final entry in entries)
                  DaylineGroupedRow(
                    icon: LucideIcons.flag,
                    title: entry.task.task.title,
                    subtitle: '${projectLabel(context.l10n, entry.task)} · '
                        '${_reasonLabel(entry.reason)}',
                    onTap: () {
                      setState(() => _selectedId = entry.task.id);
                      Navigator.of(sheetContext).pop();
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _complete(BuildContext context, TaskEntities task) async {
    final result =
        await context.read<TaskBloc>().transitionTask(task, TaskStatus.done);
    if (!context.mounted) return;
    if (!result.isSuccess) {
      DaylineSnackbar.show(
        context,
        message: result.error == null
                            ? context.l10n.couldnTCompleteTask
                            : localizedErrorMessage(context.l10n, result.error!),
        showIcon: false,
      );
      return;
    }
    final bloc = context.read<TaskBloc>();
    if (task.id != null) {
      bloc.add(UpdateTasksEvemts(update: result.task!));
    }
    setState(() => _selectedId = null);
    showTaskCompleteSnackbar(
      context,
      onUndo: () {
        if (task.id == null) return;
        bloc.add(UpdateTasksEvemts(update: task));
      },
    );
  }
}

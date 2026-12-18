import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:task_management/common/components/button/button.dart';
import 'package:task_management/common/components/chip/action_chip.dart';
import 'package:task_management/common/components/fab/fab.dart';
import 'package:task_management/common/components/grouped_card/grouped_card.dart';
import 'package:task_management/common/components/sheet/bottom_sheet_header.dart';
import 'package:task_management/common/components/text_field/text_field.dart';
import 'package:task_management/common/style/colors/colors.dart';
import 'package:task_management/common/style/font/font.dart';
import 'package:task_management/common/style/tokens/tokens.dart';
import 'package:task_management/domain/entities/task_entities.dart';
import 'package:task_management/domain/task/recurrence.dart';
import 'package:task_management/domain/task/task_metadata.dart';

/// Opens the task creation sheet with the existing form behavior.
Future<void> showAddTaskSheet(
  BuildContext context,
  void Function(TaskEntities) onCreate,
) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: DaylineColors.surface,
      barrierColor: DaylineColors.scrim,
      shape: const RoundedRectangleBorder(
        borderRadius: DaylineRadius.sheetTop,
      ),
      builder: (_) => _TaskForm(onCreate: onCreate),
    );

/// Opens the task creation form.
class AddButton extends StatelessWidget {
  const AddButton({super.key, required this.onCreate});

  /// Receives a submitted task for the owning presentation layer.
  final void Function(TaskEntities) onCreate;

  @override
  Widget build(BuildContext context) => DaylineFab(
        tooltip: 'Tambah task',
        semanticLabel: 'Tambah task',
        onPressed: () => showAddTaskSheet(context, onCreate),
      );
}

class _TaskForm extends StatefulWidget {
  const _TaskForm({required this.onCreate});
  final void Function(TaskEntities) onCreate;
  @override
  State<_TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends State<_TaskForm> {
  String title = '';
  Priority priority = Priority.medium;
  Recurrence? repeat;
  RecurrenceTiming timing = RecurrenceTiming.scheduleFollowing;
  DateTime due = DateTime.now().add(const Duration(hours: 1));

  String _priorityLabel(Priority value) => switch (value) {
        Priority.low => 'Rendah',
        Priority.medium => 'Sedang',
        Priority.high => 'Tinggi',
      };

  String _recurrenceLabel(Recurrence? value) => switch (value) {
        null => 'Tidak',
        Recurrence.daily => 'Harian',
        Recurrence.weekly => 'Mingguan',
        Recurrence.monthly => 'Bulanan',
      };

  String _timingLabel(RecurrenceTiming value) =>
      value == RecurrenceTiming.scheduleFollowing
          ? 'Ikuti jadwal'
          : 'Setelah selesai';

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final dateLabel = localizations.formatFullDate(due);
    final timeLabel = TimeOfDay.fromDateTime(due).format(context);

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        24 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const DaylineBottomSheetHeader(title: 'Tambah task'),
          const SizedBox(height: 16),
          DaylineTextField(
            autofocus: true,
            hintText: 'Judul task',
            textInputAction: TextInputAction.next,
            onChanged: (v) => setState(() => title = v.trim()),
          ),
          const SizedBox(height: 16),
          DaylineGroupedCard(
            children: [
              DaylineGroupedRow(
                icon: LucideIcons.calendar,
                title: dateLabel,
                showChevron: false,
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: due,
                    firstDate: DateTime(1900),
                    lastDate: DateTime(2200),
                  );
                  if (mounted && date != null) {
                    setState(
                      () => due = DateTime(
                        date.year,
                        date.month,
                        date.day,
                        due.hour,
                        due.minute,
                      ),
                    );
                  }
                },
              ),
              DaylineGroupedRow(
                icon: LucideIcons.clock,
                title: timeLabel,
                showChevron: false,
                onTap: () async {
                  final time = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.fromDateTime(due),
                  );
                  if (mounted && time != null) {
                    setState(
                      () => due = DateTime(
                        due.year,
                        due.month,
                        due.day,
                        time.hour,
                        time.minute,
                      ),
                    );
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Prioritas',
            style: DaylineTypography.section.copyWith(
              color: DaylineColors.text,
            ),
          ),
          const SizedBox(height: DaylineSpacing.sectionGap),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final p in Priority.values)
                DaylineActionChip(
                  label: _priorityLabel(p),
                  selected: p == priority,
                  onTap: () => setState(() => priority = p),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Ulangi',
            style: DaylineTypography.section.copyWith(
              color: DaylineColors.text,
            ),
          ),
          const SizedBox(height: DaylineSpacing.sectionGap),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final r in <Recurrence?>[null, ...Recurrence.values])
                DaylineActionChip(
                  label: _recurrenceLabel(r),
                  selected: r == repeat,
                  onTap: () => setState(() => repeat = r),
                ),
            ],
          ),
          if (repeat != null) ...[
            const SizedBox(height: 20),
            Text(
              'Terjadwal berikutnya',
              style: DaylineTypography.section.copyWith(
                color: DaylineColors.text,
              ),
            ),
            const SizedBox(height: DaylineSpacing.sectionGap),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final value in RecurrenceTiming.values)
                  DaylineActionChip(
                    label: _timingLabel(value),
                    selected: timing == value,
                    onTap: () => setState(() => timing = value),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 24),
          DaylineButton(
            label: 'Tambah task',
            icon: LucideIcons.plus,
            expand: true,
            onPressed: title.isEmpty
                ? null
                : () {
                    widget.onCreate(
                      TaskEntities(
                        priority: priority,
                        task: TaskData(
                          title: title,
                          dateTime: DateTime(
                            due.year,
                            due.month,
                            due.day,
                            due.hour,
                            due.minute,
                          ),
                          recurrence: repeat,
                          monthlyDay:
                              repeat == Recurrence.monthly ? due.day : null,
                        ),
                        metadata: TaskMetadata(recurrenceTiming: timing),
                      ),
                    );
                    Navigator.pop(context);
                  },
          ),
        ],
      ),
    );
  }
}

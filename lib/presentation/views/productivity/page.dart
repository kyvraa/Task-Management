import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:task_management/presentation/components/icon_box/icon_box.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/domain/entities/productivity/productivity.dart';
import 'package:task_management/presentation/viewmodel/habits/controller.dart';
import 'package:task_management/presentation/viewmodel/pomodoro/controller.dart';

/// Destinations available from My tasks.
enum Tool {
  focus('Pomodoro'),
  habits('Kebiasaan harian'),
  matrix('Matriks Eisenhower'),
  kanban('Kanban'),
  goals('Tujuan'),
  notes('Catatan cepat');

  final String label;
  const Tool(this.label);
}

/// Shows activity independently of task count.
class ActivityCard extends StatelessWidget {
  const ActivityCard({super.key});
  @override
  Widget build(BuildContext context) {
    final focus = context.watch<PomodoroCubit>().state;
    final habits = context.watch<HabitsCubit>().state;
    final message =
        focus.error ??
        habits.error ??
        (focus.items == null || habits.items == null
            ? 'Memuat aktivitas…'
            : activitySummary([
                ...focus.items!.values,
                ...habits.items!.values,
              ], DateTime.now()));
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: DaylineColors.surface,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: DaylineColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const DaylineIconBox(icon: LucideIcons.trendingUp),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: DaylineTypography.body.copyWith(
                color: DaylineColors.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:task_management/presentation/components/components.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/tokens/tokens.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/recurrence.dart';
import 'package:task_management/domain/entities/task/reminder_types.dart';
import 'package:task_management/domain/entities/task/task_schedule.dart';
import 'package:task_management/presentation/components/sheets/date_time_sheets.dart';
import 'package:task_management/presentation/components/sheets/sheet_frame.dart';
import 'package:task_management/l10n/app_localizations.dart';
import 'package:task_management/l10n/l10n_extension.dart';

part 'task_sheet_project_picker.dart';
part 'task_sheet_task_actions.dart';
part 'task_sheet_reminder_repeat.dart';
part 'task_sheet_assignee.dart';
part 'task_sheet_review_followup.dart';
part 'task_sheet_share.dart';

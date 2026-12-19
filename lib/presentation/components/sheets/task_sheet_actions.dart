import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:dayline/presentation/components/components.dart';
import 'package:dayline/presentation/themes/colors/colors.dart';
import 'package:dayline/presentation/themes/tokens/tokens.dart';
import 'package:dayline/presentation/themes/font/font.dart';
import 'package:dayline/domain/entities/task/task_entities.dart';
import 'package:dayline/domain/entities/task/recurrence.dart';
import 'package:dayline/domain/entities/task/reminder_types.dart';
import 'package:dayline/domain/entities/task/task_schedule.dart';
import 'package:dayline/presentation/components/sheets/date_time_sheets.dart';
import 'package:dayline/presentation/components/sheets/sheet_frame.dart';
import 'package:dayline/l10n/app_localizations.dart';
import 'package:dayline/l10n/l10n_extension.dart';

part 'task_sheet_project_picker.dart';
part 'task_sheet_task_actions.dart';
part 'task_sheet_reminder_repeat.dart';
part 'task_sheet_assignee.dart';
part 'task_sheet_review_followup.dart';
part 'task_sheet_share.dart';

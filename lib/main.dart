import 'package:task_management/data/datasources/local/session.dart';
import 'package:task_management/presentation/viewmodel/projects/controller.dart';
import 'package:task_management/presentation/viewmodel/workspace/controller.dart';
import 'package:task_management/presentation/viewmodel/planning/controller.dart';
import 'package:task_management/presentation/viewmodel/analytics/controller.dart';
import 'package:task_management/presentation/viewmodel/account/controller.dart';
import "package:task_management/domain/services/reminder_service.dart";
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:task_management/data/datasources/remote/messaging_service.dart';
import 'package:task_management/data/datasources/remote/notifications.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/reminder_types.dart';
import 'package:task_management/domain/repositories/task/tasks_repository.dart';
import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_management/presentation/themes/theme/theme.dart';
import 'package:task_management/firebase_options.dart';
import 'package:task_management/core/di/injection.dart';
import 'package:task_management/core/utils/observer.dart';
import 'package:task_management/presentation/viewmodel/task/export.dart';
import 'package:task_management/presentation/routes/route.dart';
import 'package:task_management/presentation/core/reminder_preferences_scope.dart';
import 'package:task_management/presentation/viewmodel/profile/settings_preferences.dart';
import 'package:task_management/domain/repositories/reminders/reminder_preferences_repository.dart';
import 'package:task_management/domain/repositories/account/account_session_service.dart';
import 'package:task_management/l10n/app_locale.dart';
import 'package:task_management/l10n/app_localizations.dart';
import 'package:task_management/l10n/l10n_extension.dart';

/// Initializes Firebase and dependencies before mounting the app.
void main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  Bloc.observer = MyBlocObserver();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  if (mobileMessaging) {
    FirebaseMessaging.onBackgroundMessage(messagingBackgroundHandler);
  }
  final sessionService = FirebaseAccountSessionService();
  AccountSessionScope.service = sessionService;
  await sessionService.open();
  // Restore the stored language (Hive) before the first frame; default id.
  // Read the device store directly because no session is active yet.
  try {
    DaylineLocale.setCode(DeviceStore.read('language')['code'] as String?);
  } catch (_) {
    DaylineLocale.setCode(null);
  }
  sessionService.start();

  runApp(
    ValueListenableBuilder<AccountSession?>(
      valueListenable: AccountSession.active,
      builder: (_, session, __) => session == null
          ? const SizedBox.shrink()
          : MyApp(key: ObjectKey(session)),
    ),
  );
}

/// Owns routing, messaging and reminder subscriptions.
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final ls = injectionInit();
  final _router = goRouter();

  MessagingService? _messaging;
  StreamSubscription<dynamic>? _tasks;
  late final LocalReminderService _reminders;
  late final ReminderPreferencesRepository _preferences;
  StreamSubscription<ReminderPreferences>? _preferenceChanges;
  final Set<String> _scheduled = {};
  List<TaskEntities> _latestTasks = const [];

  @override
  void initState() {
    super.initState();
    _reminders = ls<LocalReminderService>();
    _preferences = ls<ReminderPreferencesRepository>();
    _preferenceChanges = _preferences.changes.listen(
      (_) => _onPreferencesChanged(),
    );
    DaylineSettingsPreferences.instance.taskReminders
        .addListener(_onTaskRemindersChanged);
    if (mobileMessaging) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _initializeMessaging();
      });
    }
  }

  void _onTaskRemindersChanged() {
    if (!mobileMessaging) return;
    if (!DaylineSettingsPreferences.instance.taskReminders.value) {
      _reminders.plugin.cancelAll().catchError((Object _) {});
      _scheduled.clear();
    } else {
      _applyReminders(_latestTasks).catchError((Object _) {});
    }
  }

  void _onPreferencesChanged() {
    if (!mobileMessaging) return;
    _reminders.plugin.cancelAll().catchError((Object _) {});
    _applyReminders(_latestTasks).catchError((Object _) {});
  }

  Future<void> _applyReminders(List<TaskEntities> tasks) async {
    _latestTasks = tasks;
    if (!DaylineSettingsPreferences.instance.taskReminders.value) {
      await _reminders.plugin.cancelAll();
      _scheduled.clear();
      return;
    }
    final plan = reminderPlan(
      tasks,
      DateTime.now(),
      preferences: _preferences.current,
    );
    final ids = plan.keys.toSet();
    for (final id in _scheduled.difference(ids)) {
      await _reminders.cancel(id);
    }
    // Also remove schedules retained across a previous process launch.
    final pending = await _reminders.plugin.pendingNotificationRequests();
    for (final request in pending) {
      if (request.payload != null && !ids.contains(request.payload)) {
        await _reminders.cancel(request.payload!);
      }
    }
    for (final entry in plan.entries) {
      if (!mounted) return;
      await _reminders.schedule(entry.key, entry.value);
    }
    _scheduled
      ..clear()
      ..addAll(ids);
  }

  Future<void> _initializeMessaging() async {
    void open(String location) {
      if (mounted) _router.go(location);
    }

    try {
      await _reminders.initialize(open: open);
      if (!mounted) return;
      await _reminders.plugin.cancelAll();
      if (!mounted) return;
      _messaging = MessagingService(_reminders, open);
      await _messaging!.initialize();
      if (!mounted) return;
      _tasks = ls<TaskRepository>()
          .getTasks()
          .asyncMap(_applyReminders)
          .listen((_) {}, onError: (Object _) => _reminders.plugin.cancelAll());
    } catch (_) {
      /* Notifications must not prevent task access. */
    }
  }

  /// Cancels messaging subscriptions.
  @override
  void dispose() {
    DaylineSettingsPreferences.instance.taskReminders
        .removeListener(_onTaskRemindersChanged);
    _preferenceChanges?.cancel();
    _tasks?.cancel();
    if (mobileMessaging) {
      _reminders.plugin.cancelAll().catchError((Object _) {});
    }
    ls.reset();
    _messaging?.dispose();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<TaskBloc>(
          create: (context) => ls<TaskBloc>()..add(GetTasksEvents()),
        ),
        BlocProvider<ProjectsCubit>(create: (_) => ls<ProjectsCubit>()),
        BlocProvider<TemplatesCubit>(create: (_) => ls<TemplatesCubit>()),
        BlocProvider<CollaborationCubit>(
          create: (_) => ls<CollaborationCubit>(),
        ),
        BlocProvider<PlanningCubit>(
          create: (_) => ls<PlanningCubit>(),
        ),
        BlocProvider<AnalyticsCubit>(create: (_) => ls<AnalyticsCubit>()),
        BlocProvider<AccountCubit>(create: (_) => ls<AccountCubit>()),
      ],
      child: ValueListenableBuilder<Locale>(
        valueListenable: DaylineLocale.current,
        builder: (context, locale, _) => MaterialApp.router(
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          onGenerateTitle: (context) => context.l10n.taskManagement,
          theme: themeData(),
          debugShowCheckedModeBanner: false,
          routerConfig: _router,
          builder: (context, child) => ListenableBuilder(
            listenable: Listenable.merge([
              DaylineSettingsPreferences.instance.textSizeIndex,
              DaylineSettingsPreferences.instance.reduceMotion,
            ]),
            builder: (context, _) {
              final settings = DaylineSettingsPreferences.instance;
              final media = MediaQuery.of(context);
              return MediaQuery(
                data: media.copyWith(
                  textScaler: TextScaler.linear(settings.textScale),
                  disableAnimations: settings.reduceMotion.value,
                ),
                child: ReminderPreferencesScope(
                  repository: _preferences,
                  child: BlocListener<TaskBloc, TaskState>(
                    listenWhen: (_, state) => state is TaskFailed,
                    listener: (context, state) {
                      final error = state is TaskFailed ? state.err : null;
                      final conflict = error != null &&
                          error.contains('changed on another device');
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            conflict
                                ? context.l10n.taskConflictMessage
                                : context.l10n.couldNotSyncTasksCheckYour,
                          ),
                        ),
                      );
                    },
                    child: child!,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:task_management/presentation/components/components.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/domain/entities/productivity/productivity.dart';
import 'package:task_management/presentation/viewmodel/notes/controller.dart';
import 'package:task_management/presentation/viewmodel/task/export.dart';
import 'package:task_management/presentation/components/task/core_widgets.dart';

/// Live notes workspace.
class NotesPage extends StatefulWidget {
  const NotesPage({super.key});

  @override
  State<NotesPage> createState() => _Page();
}

class _Page extends State<NotesPage> {
  String? selected;
  final input = TextEditingController();

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<NotesCubit>();
    final state = store.state;
    final items = state.items ?? <String, Memo>{};
    final tasks = context.watch<TaskBloc>().state.task ?? const [];
    final names = {
      for (final t in tasks)
        if (t.id != null) t.id!: t.task.title,
    };
    final dates = MaterialLocalizations.of(context);
    final loading = state.items == null && state.error == null;

    return Scaffold(
      backgroundColor: DaylineColors.canvas,
      appBar: const CoreAppBar(title: 'Catatan cepat'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          const CoreSyncBanner(),
          if (state.error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: DaylineBanner(
                type: DaylineBannerType.error,
                message: state.error!,
              ),
            ),
          if (loading) ...[
            const DaylineShimmerCard(height: 168),
            const SizedBox(height: 16),
            const DaylineShimmerCard(height: 120),
          ] else ...[
            CoreSection(
              title: 'Catatan baru',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DaylineTextField(
                    controller: input,
                    maxLines: 3,
                    hintText: 'Tulis catatan',
                  ),
                  const SizedBox(height: 8),
                  CorePanel(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: DropdownButton<String>(
                      isExpanded: true,
                      underline: const SizedBox.shrink(),
                      value: names.containsKey(selected) ? selected : null,
                      hint: Text(
                        'Pilih task',
                        style: DaylineTypography.body.copyWith(
                          color: DaylineColors.muted,
                        ),
                      ),
                      items: [
                        for (final entry in names.entries)
                          DropdownMenuItem(
                            value: entry.key,
                            child: Text(
                              entry.value,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (id) => setState(() => selected = id),
                    ),
                  ),
                  const SizedBox(height: 8),
                  DaylineButton(
                    label: 'Simpan catatan',
                    expand: true,
                    onPressed: () {
                      final value = input.text.trim();
                      final date = DateTime.now();
                      if (value.isEmpty || !names.containsKey(selected)) {
                        DaylineSnackbar.show(
                          context,
                          message: 'Isi catatan dan pilih task terlebih dahulu',
                          showIcon: false,
                        );
                        return;
                      }
                      store.save(Memo(date, value, selected!));
                      setState(() {
                        input.clear();
                      });
                    },
                  ),
                ],
              ),
            ),
            CoreSection(
              title: 'Daftar catatan',
              child: items.isEmpty
                  ? const DaylineEmptyState(
                      title: 'Belum ada catatan',
                      description:
                          'Catatan yang ditautkan ke task akan muncul di sini.',
                      icon: LucideIcons.stickyNote,
                      padding: EdgeInsets.symmetric(vertical: 16),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final memo in items.values)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: CorePanel(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SelectableText(
                                    memo.text,
                                    style: DaylineTypography.body.copyWith(
                                      color: DaylineColors.text,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Align(
                                          alignment: Alignment.centerLeft,
                                          child: TextButton(
                                            onPressed:
                                                names.containsKey(memo.taskId)
                                                    ? () => context.push(
                                                          '/task/'
                                                          '${Uri.encodeComponent(memo.taskId)}',
                                                        )
                                                    : null,
                                            style: TextButton.styleFrom(
                                              padding: const EdgeInsets
                                                  .symmetric(horizontal: 8),
                                              minimumSize:
                                                  const Size(48, 48),
                                            ),
                                            child: Text(
                                              names[memo.taskId] ??
                                                  'Task tidak tersedia',
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        dates.formatShortDate(memo.date),
                                        style: DaylineTypography.meta.copyWith(
                                          color: DaylineColors.muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
            ),
          ],
        ],
      ),
    );
  }
}

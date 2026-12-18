import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:task_management/presentation/components/app_bar/app_bar.dart';
import 'package:task_management/presentation/components/grouped_card/grouped_card.dart';
import 'package:task_management/presentation/components/section_heading/section_heading.dart';
import 'package:task_management/presentation/components/snackbar/snackbar.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/domain/entities/account/account_session.dart';
import 'package:task_management/presentation/viewmodel/account/controller.dart';
import 'package:task_management/presentation/components/sheets/account_overlays.dart';
import 'package:task_management/presentation/components/sheets/task_sheet_actions.dart';
import 'package:task_management/presentation/components/sheets/workspace_sheets.dart';
import 'package:task_management/presentation/viewmodel/task/export.dart';
import 'package:task_management/domain/repositories/account/account_session_service.dart';

/// Shows the current list and pending cloud changes.
class SpaceTitle extends StatelessWidget {
  const SpaceTitle({super.key});
  @override
  Widget build(BuildContext context) {
    final s = AccountSessionScope.instance.current!;
    return StreamBuilder<String>(
      stream: s.statusChanges,
      initialData: s.status,
      builder: (_, snapshot) => Text(
        s.space.uid == null
            ? s.label
            : '${s.space.workspace ?? "Personal"} · ${snapshot.data ?? s.status}',
        maxLines: 2,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: DaylineColors.muted,
            ),
      ),
    );
  }
}

Future<void> _run(
  BuildContext context,
  Future<void> Function() action, [
  String? impact,
]) async {
  if (impact != null) {
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        content: Text(impact),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Lanjutkan'),
          ),
        ],
      ),
    );
    if (yes != true || !context.mounted) return;
  }
  try {
    await action();
    if (context.mounted) {
      DaylineSnackbar.show(context, message: 'Selesai');
    }
  } catch (_) {
    if (context.mounted) {
      DaylineSnackbar.show(
        context,
        message:
            'Tidak bisa menyelesaikan. Periksa koneksi dan akses akun, lalu coba lagi.',
        showIcon: false,
      );
    }
  }
}

/// Account access, explicit import and membership controls.
class GuestPage extends StatefulWidget {
  const GuestPage({super.key, this.welcome = false});
  final bool welcome;
  @override
  State<GuestPage> createState() => _GuestState();
}

class _GuestState extends State<GuestPage> {
  late final AccountSessionView s;
  late final Future<Map<String, bool>> teams;

  @override
  void initState() {
    super.initState();
    s = AccountSessionScope.instance.current!;
    teams = s.teams();
  }

  Future<void> _importGuest(BuildContext context) async {
    try {
      final count = await context.read<AccountCubit>().importGuest(s);
      if (!context.mounted) return;
      if (count == 0) {
        DaylineSnackbar.show(
          context,
          message: 'Tidak ada task guest baru untuk diimpor',
          showIcon: false,
        );
        return;
      }
      await showImportCompleteSheet(
        context,
        summary: DaylineImportSummary(importedCount: count),
        onOpenInbox: () {
          if (context.mounted) context.go('/inbox');
        },
      );
    } catch (_) {
      if (context.mounted) {
        DaylineSnackbar.show(
          context,
          message:
              'Tidak bisa menyelesaikan. Periksa koneksi dan akses akun, lalu coba lagi.',
          showIcon: false,
        );
      }
    }
  }

  Future<void> _logout(BuildContext context) async {
    final confirmed = await showLogoutConfirmDialog(context);
    if (!confirmed || !context.mounted) return;
    try {
      await s.logout();
      if (context.mounted) {
        DaylineSnackbar.show(context, message: 'Selesai');
      }
    } catch (_) {
      if (context.mounted) {
        DaylineSnackbar.show(
          context,
          message:
              'Tidak bisa menyelesaikan. Periksa koneksi dan akses akun, lalu coba lagi.',
          showIcon: false,
        );
      }
    }
  }

  Future<void> _deleteAccount(BuildContext context) async {
    final confirmed = await showDeleteAccountDialog(context);
    if (!confirmed || !context.mounted) return;
    try {
      await s.deleteLogin();
      if (context.mounted) {
        DaylineSnackbar.show(context, message: 'Selesai');
      }
    } catch (_) {
      if (context.mounted) {
        DaylineSnackbar.show(
          context,
          message:
              'Tidak bisa menyelesaikan. Periksa koneksi dan akses akun, lalu coba lagi.',
          showIcon: false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: DaylineAppBar(
        title: Text(widget.welcome ? 'Mulai' : 'Akun & ruang'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(
            s.label,
            style: DaylineTypography.title.copyWith(
              color: DaylineColors.heading,
            ),
          ),
          const SizedBox(height: 4),
          const SpaceTitle(),
          const SizedBox(height: 16),
          if (s.space.uid == null) ...[
            Text(
              'Mode guest menyimpan task di perangkat ini. Masuk untuk sinkronisasi dan workspace.',
              style: DaylineTypography.body.copyWith(
                color: DaylineColors.muted,
              ),
            ),
            const SizedBox(height: 16),
            DaylineGroupedCard(
              children: [
                DaylineGroupedRow(
                  icon: LucideIcons.logIn,
                  title: 'Masuk',
                  onTap: () => context.push('/login'),
                ),
                DaylineGroupedRow(
                  icon: LucideIcons.userPlus,
                  title: 'Buat akun',
                  onTap: () => context.push('/register'),
                ),
                DaylineGroupedRow(
                  icon: LucideIcons.arrowRight,
                  title: 'Lanjut sebagai guest',
                  onTap: () => context.go('/homepage'),
                ),
              ],
            ),
          ] else ...[
            const DaylineSectionHeading(title: 'Ruang kerja'),
            const SizedBox(height: 12),
            DaylineGroupedCard(
              children: [
                DaylineGroupedRow(
                  icon: LucideIcons.user,
                  title: 'Task pribadi',
                  subtitle: 'Personal',
                  onTap: () => AccountSessionScope.instance.select(null),
                ),
                if (s.space.workspace == null)
                  DaylineGroupedRow(
                    icon: LucideIcons.download,
                    title: 'Impor task guest',
                    onTap: () => _importGuest(context),
                  ),
                FutureBuilder<Map<String, bool>>(
                  future: teams,
                  builder: (_, result) {
                    if (result.hasError) {
                      return const DaylineGroupedRow(
                        title: 'Daftar workspace tidak tersedia',
                        showChevron: false,
                      );
                    }
                    final entries = result.data?.entries.toList() ??
                        const <MapEntry<String, bool>>[];
                    if (entries.isEmpty) {
                      return const DaylineGroupedRow(
                        title: 'Belum ada workspace',
                        showChevron: false,
                      );
                    }
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final team in entries)
                          DaylineGroupedRow(
                            icon: LucideIcons.users,
                            title: team.key,
                            subtitle: team.value ? 'Pemilik' : 'Anggota',
                            showChevron: false,
                            onTap: () =>
                                AccountSessionScope.instance.select(team.key),
                            trailing: TextButton(
                              child: Text(team.value ? 'Hapus' : 'Keluar'),
                              onPressed: () => _run(
                                context,
                                () async {
                                  await s.remove(team.key, team.value);
                                  if (mounted) {
                                    AccountSessionScope.instance.select(null);
                                  }
                                },
                                team.value
                                    ? 'Hapus ${team.key}? Semua anggota kehilangan akses. Data tetap tersimpan untuk pembersihan administratif. Task pribadi tetap aman.'
                                    : 'Keluar dari ${team.key}? Kamu kehilangan akses. Task tetap ada untuk anggota lain. Task pribadi tetap aman.',
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            const DaylineSectionHeading(title: 'Akun'),
            const SizedBox(height: 12),
            DaylineGroupedCard(
              children: [
                DaylineGroupedRow(
                  icon: LucideIcons.logOut,
                  title: 'Keluar / ganti akun',
                  onTap: () => _logout(context),
                ),
                DaylineGroupedRow(
                  icon: LucideIcons.trash2,
                  title: 'Hapus akun',
                  onTap: () => _deleteAccount(context),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Confirms task visibility and trash changes in the detail view.
class SpaceActions extends StatelessWidget {
  final String id;
  const SpaceActions(this.id, {super.key});
  @override
  Widget build(BuildContext context) {
    final s = AccountSessionScope.instance.current!;
    return Column(
      children: [
        const SpaceTitle(),
        if (s.space.uid != null && s.space.workspace == null)
          TextButton(
            child: const Text('Pindah ke workspace'),
            onPressed: () => _run(context, () async {
              final teams = await s.teams();
              if (!context.mounted) return;
              final team = await showDialog<String>(
                context: context,
                builder: (c) => SimpleDialog(
                  title: Text(
                    teams.isEmpty ? 'Belum ada workspace' : 'Pilih workspace',
                  ),
                  children: [
                    for (final name in teams.keys)
                      SimpleDialogOption(
                        onPressed: () => Navigator.pop(c, name),
                        child: Text(name),
                      ),
                  ],
                ),
              );
              if (team != null && context.mounted) {
                await _run(
                  context,
                  () => s.move(id, team),
                  'Pindahkan dari Personal ke $team? Semua anggota sekarang dan nanti bisa membaca, mengubah, dan membuang task ini. Task keluar dari daftar pribadimu.',
                );
              }
            }),
          ),
        TextButton(
          child: const Text('Buang ke sampah'),
          onPressed: () async {
            final confirmed = await showTrashConfirmDialog(context);
            if (!confirmed || !context.mounted) return;
            try {
              context.read<TaskBloc>().add(DeleteTasksEvents(id: id));
              DaylineSnackbar.show(context, message: 'Task dipindahkan ke Sampah');
            } catch (_) {
              if (context.mounted) {
                DaylineSnackbar.show(
                  context,
                  message: 'Tidak bisa memindahkan task ke Sampah',
                  showIcon: false,
                );
              }
            }
          },
        ),
      ],
    );
  }
}

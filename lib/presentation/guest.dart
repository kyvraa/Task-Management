import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:task_management/common/components/app_bar/app_bar.dart';
import 'package:task_management/common/components/grouped_card/grouped_card.dart';
import 'package:task_management/common/components/section_heading/section_heading.dart';
import 'package:task_management/common/components/snackbar/snackbar.dart';
import 'package:task_management/common/style/colors/colors.dart';
import 'package:task_management/common/style/font/font.dart';
import 'package:task_management/domain/account_session.dart';
import 'package:task_management/presentation/task/bloc/export.dart';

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
                    onTap: () => _run(
                      context,
                      s.importGuest,
                      'Salin task guest yang aktif dari perangkat ini ke Personal untuk ${s.label}? Salinan guest tetap di sini. Task yang sudah pernah diimpor dilewati.',
                    ),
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
                  onTap: () => _run(
                    context,
                    s.logout,
                    'Kembali ke mode guest. Perubahan tertunda tetap bersama ${s.label}. Masuk lagi untuk melanjutkan sinkronisasi.',
                  ),
                ),
                DaylineGroupedRow(
                  icon: LucideIcons.trash2,
                  title: 'Hapus akun',
                  onTap: () => _run(
                    context,
                    s.deleteLogin,
                    'Hapus permanen login ${s.label}? Data pribadi menjadi tidak bisa diakses dan tetap tersimpan. Data guest dan workspace tetap ada. Pindahkan kepemilikan workspace lebih dulu.',
                  ),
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
          onPressed: () => _run(
            context,
            () async {
              context.read<TaskBloc>().add(DeleteTasksEvents(id: id));
            },
            'Buang task ini dari daftar aktif dan pengingat untuk semua orang di ${s.space.workspace ?? s.label}? Data tetap ada di sampah.',
          ),
        ),
      ],
    );
  }
}

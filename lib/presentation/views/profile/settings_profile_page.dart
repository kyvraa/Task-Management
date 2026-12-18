import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:task_management/presentation/components/components.dart';
import 'package:task_management/domain/entities/account/account_session.dart';
import 'package:task_management/domain/entities/task/task_lifecycle.dart';
import 'package:task_management/domain/entities/task/task_schedule.dart';
import 'package:task_management/presentation/views/profile/settings_scaffold.dart';
import 'package:task_management/presentation/components/sheets/account_overlays.dart';
import 'package:task_management/presentation/viewmodel/task/export.dart';
import 'package:task_management/presentation/components/task/core_widgets.dart';
import 'package:task_management/domain/repositories/account/account_session_service.dart';

/// Profile identity, security and account danger-zone settings.
class SettingsProfilePage extends StatelessWidget {
  const SettingsProfilePage({super.key});

  String _initials(String label) {
    final cleaned = label.split('@').first.trim();
    final parts = cleaned.split(RegExp(r'[\s._-]+'));
    final letters = parts.where((part) => part.isNotEmpty).toList();
    if (letters.isEmpty) return '?';
    if (letters.length == 1) return letters.first.substring(0, 1).toUpperCase();
    return '${letters.first.substring(0, 1)}${letters[1].substring(0, 1)}'
        .toUpperCase();
  }

  String _emailLabel(AccountSessionView session, bool guest) {
    if (guest) return 'Belum masuk';
    return session.label;
  }

  Future<void> _logout(BuildContext context, AccountSessionView session) async {
    final confirmed = await showLogoutConfirmDialog(context);
    if (!confirmed || !context.mounted) return;
    try {
      await session.logout();
      if (context.mounted) {
        DaylineSnackbar.show(context, message: 'Berhasil keluar');
      }
    } catch (_) {
      if (context.mounted) {
        DaylineSnackbar.show(
          context,
          message: 'Tidak bisa keluar. Coba lagi.',
          showIcon: false,
        );
      }
    }
  }

  Future<void> _deleteAccount(
    BuildContext context,
    AccountSessionView session,
  ) async {
    final confirmed = await showDeleteAccountDialog(context);
    if (!confirmed || !context.mounted) return;
    try {
      await session.deleteLogin();
      if (context.mounted) {
        DaylineSnackbar.show(context, message: 'Akun dihapus');
      }
    } catch (_) {
      if (context.mounted) {
        DaylineSnackbar.show(
          context,
          message: 'Tidak bisa menghapus akun. Coba lagi.',
          showIcon: false,
        );
      }
    }
  }

  Future<void> _editName(
    BuildContext context,
    AccountSessionView session,
  ) async {
    final controller = TextEditingController(text: session.displayName);
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Nama tampilan'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textInputAction: TextInputAction.done,
          decoration: const InputDecoration(labelText: 'Nama'),
          onSubmitted: (value) => Navigator.of(dialogContext).pop(value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(controller.text),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name == null || !context.mounted) return;
    if (name.trim().isEmpty) {
      DaylineSnackbar.show(
        context,
        message: 'Nama tidak boleh kosong',
        showIcon: false,
      );
      return;
    }
    try {
      await session.updateDisplayName(name);
      if (context.mounted) {
        DaylineSnackbar.show(context, message: 'Nama disimpan');
      }
    } catch (_) {
      if (context.mounted) {
        DaylineSnackbar.show(
          context,
          message: 'Tidak bisa menyimpan nama. Coba lagi.',
          showIcon: false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = AccountSessionScope.instance.current!;
    final guest = session.space.uid == null;
    final initials = _initials(session.displayName);
    final email = _emailLabel(session, guest);
    return SettingsPageScaffold(
      title: 'Profil',
      subtitle: 'Akun kamu',
      children: [
        CoreSection(
          title: 'Identitas',
          child: DaylineGroupedCard(
            children: [
              DaylineGroupedRow(
                leading: DaylineAvatar(name: session.displayName, size: 36),
                title: 'Nama',
                subtitle: session.displayName,
                onTap: () => _editName(context, session),
              ),
              DaylineGroupedRow(
                icon: LucideIcons.mail,
                title: 'Email',
                subtitle: email,
                showChevron: false,
              ),
              DaylineGroupedRow(
                leading: DaylineAvatar(
                  name: session.displayName,
                  size: 36,
                ),
                title: 'Foto profil',
                subtitle: 'Inisial $initials',
                showChevron: false,
              ),
            ],
          ),
        ),
        CoreSection(
          title: 'Keamanan',
          child: DaylineGroupedCard(
            children: [
              DaylineGroupedRow(
                icon: LucideIcons.lock,
                title: 'Kata sandi',
                subtitle: guest
                    ? 'Masuk untuk mengatur'
                    : 'Kirim tautan reset ke email',
                onTap: () =>
                    context.push(guest ? '/login' : '/forgot-password'),
              ),
              DaylineGroupedRow(
                icon: LucideIcons.refreshCw,
                title: 'Sesi perangkat',
                subtitle: guest
                    ? 'Perangkat ini saja'
                    : 'Perangkat ini aktif',
                showChevron: false,
              ),
            ],
          ),
        ),
        CoreSection(
          title: 'Zona berbahaya',
          child: DaylineGroupedCard(
            children: [
              DaylineGroupedRow(
                icon: LucideIcons.logOut,
                title: 'Keluar',
                subtitle: guest
                    ? 'Belum masuk'
                    : 'Task workspace tetap di workspace',
                showChevron: !guest,
                onTap: guest ? null : () => _logout(context, session),
              ),
              DaylineGroupedRow(
                icon: LucideIcons.trash2,
                title: 'Hapus akun',
                subtitle: guest
                    ? 'Belum masuk'
                    : 'Permanen, perlu konfirmasi',
                showChevron: !guest,
                onTap: guest ? null : () => _deleteAccount(context, session),
              ),
            ],
          ),
        ),
        CoreSection(
          title: 'Ringkasan',
          child: BlocBuilder<TaskBloc, TaskState>(
            builder: (context, state) {
              if (state is TaskFailed) {
                return const DaylineBanner(
                  type: DaylineBannerType.error,
                  message: 'Gagal memuat ringkasan task.',
                );
              }
              if (state is! TaskSuccess) {
                return const DaylineShimmerCard(height: 120);
              }
              final tasks = state.task!
                  .where(
                    (task) =>
                        !task.isHidden && task.status != TaskStatus.cancelled,
                  )
                  .toList();
              final now = DateTime.now();
              return DaylineGroupedCard(
                children: [
                  DaylineGroupedRow(
                    icon: LucideIcons.list,
                    title: 'Total task',
                    subtitle: tasks.isEmpty
                        ? 'Belum ada task'
                        : '${tasks.length} task',
                    showChevron: false,
                  ),
                  DaylineGroupedRow(
                    icon: LucideIcons.checkCircle,
                    title: 'Selesai',
                    subtitle: '${tasks.where((task) => task.complete).length}',
                    showChevron: false,
                  ),
                  DaylineGroupedRow(
                    icon: LucideIcons.circle,
                    title: 'Tertunda',
                    subtitle: '${tasks.where((task) => !task.complete).length}',
                    showChevron: false,
                  ),
                  DaylineGroupedRow(
                    icon: LucideIcons.alertTriangle,
                    title: 'Terlambat',
                    subtitle:
                        '${tasks.where((task) => task.isOverdueAt(now)).length}',
                    showChevron: false,
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

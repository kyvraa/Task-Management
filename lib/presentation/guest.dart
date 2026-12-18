import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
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
        style: Theme.of(context).textTheme.bodyMedium,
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
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    if (yes != true || !context.mounted) return;
  }
  try {
    await action();
    if (context.mounted)
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Done')));
  } catch (_) {
    if (context.mounted)
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not finish. Check connection and account access, then retry.',
          ),
        ),
      );
  }
}

/// Account access, explicit import and membership controls.
class GuestPage extends StatefulWidget {
  const GuestPage({super.key, required this.welcome});
  final bool welcome;
  @override
  State<GuestPage> createState() => _GuestState();
}

class _GuestState extends State<GuestPage> {
  String email = '', password = '';
  final s = AccountSessionScope.instance.current!;
  late final teams = s.teams();
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.welcome ? 'Plan your day' : 'Account and spaces'),
    ),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(s.label, style: Theme.of(context).textTheme.titleLarge),
        const SpaceTitle(),
        if (s.space.uid == null) ...[
          const Text(
            'Guest data stays on this device and is visible to anyone using guest mode. Signing in does not import it.',
          ),
          TextField(
            decoration: const InputDecoration(labelText: 'Email'),
            onChanged: (v) => email = v.trim(),
          ),
          TextField(
            decoration: const InputDecoration(labelText: 'Password'),
            obscureText: true,
            onChanged: (v) => password = v,
          ),
          for (final register in [false, true])
            FilledButton(
              onPressed: () =>
                  _run(context, () => s.login(email, password, register)),
              child: Text(register ? 'Create account' : 'Sign in'),
            ),
          TextButton(
            onPressed: () => context.go('/homepage'),
            child: const Text('Continue as guest'),
          ),
        ] else ...[
          ListTile(
            title: const Text('Personal tasks'),
            onTap: () => AccountSessionScope.instance.select(null),
          ),
          if (s.space.workspace == null)
            ListTile(
              title: const Text('Import guest tasks'),
              onTap: () => _run(
                context,
                s.importGuest,
                'Copy active guest tasks from this device to Personal for ${s.label}? Guest copies stay here. Previously imported tasks are skipped.',
              ),
            ),
          FutureBuilder<Map<String, bool>>(
            future: teams,
            builder: (_, result) => Column(
              children: [
                if (result.hasError) const Text('Workspace list unavailable.'),
                for (final team
                    in result.data?.entries ?? const <MapEntry<String, bool>>[])
                  ListTile(
                    title: Text(team.key),
                    onTap: () => AccountSessionScope.instance.select(team.key),
                    trailing: TextButton(
                      child: Text(team.value ? 'Delete workspace' : 'Leave'),
                      onPressed: () => _run(
                        context,
                        () async {
                          await s.remove(team.key, team.value);
                          if (mounted) AccountSessionScope.instance.select(null);
                        },
                        team.value
                            ? 'Delete ${team.key}? Everyone loses access. Stored records remain for administrative cleanup. Personal tasks stay.'
                            : 'Leave ${team.key}? You lose access. Tasks remain for other members. Personal tasks stay.',
                      ),
                    ),
                  ),
              ],
            ),
          ),
          ListTile(
            title: const Text('Sign out / switch account'),
            onTap: () => _run(
              context,
              s.logout,
              'Return to guest mode. Pending writes stay with ${s.label}. Sign back in to resume sync.',
            ),
          ),
          ListTile(
            title: const Text('Delete account'),
            onTap: () => _run(
              context,
              s.deleteLogin,
              'Permanently delete the login for ${s.label}? Personal records become inaccessible and remain stored. Guest data and workspaces remain. Transfer workspace ownership first.',
            ),
          ),
        ],
      ],
    ),
  );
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
            child: const Text('Move to workspace'),
            onPressed: () => _run(context, () async {
              final teams = await s.teams();
              if (!context.mounted) return;
              final team = await showDialog<String>(
                context: context,
                builder: (c) => SimpleDialog(
                  title: Text(
                    teams.isEmpty ? 'No workspaces' : 'Choose workspace',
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
              if (team != null && context.mounted)
                await _run(
                  context,
                  () => s.move(id, team),
                  'Move from Personal to $team? All current and future members can read, edit and trash this task. It leaves your personal list.',
                );
            }),
          ),
        TextButton(
          child: const Text('Move to trash'),
          onPressed: () => _run(
            context,
            () async {
              context.read<TaskBloc>().add(DeleteTasksEvents(id: id));
            },
            'Remove this task from active lists and reminders for everyone in ${s.space.workspace ?? s.label}? The record stays in trash.',
          ),
        ),
      ],
    );
  }
}

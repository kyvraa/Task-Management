import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Shows onboarding or account information for guests.
class GuestPage extends StatelessWidget {
  const GuestPage({super.key, required this.welcome});
  final bool welcome;
  @override
  Widget build(BuildContext context) => Scaffold(
      appBar:
          AppBar(title: Text(welcome ? 'Getting started' : 'Account access')),
      body: ListView(padding: const EdgeInsets.all(24), children: [
        CircleAvatar(
            radius: 40,
            child: Icon(welcome ? Icons.checklist : Icons.person_outline,
                size: 40)),
        const SizedBox(height: 24),
        Text(welcome ? 'Plan your day' : 'Guest workspace',
            style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 16),
        if (welcome) ...[
          const ListTile(
              leading: Icon(Icons.add),
              title: Text('Use + to set a due date and repeat schedule.')),
          const ListTile(
              leading: Icon(Icons.done),
              title: Text('Open a task to complete it or reopen it.'))
        ] else
          const Card(
              child: ListTile(
                  title: Text('Sign-in is unavailable'),
                  subtitle: Text(
                      'Tasks use a shared collection. Avoid entering private information.'))),
        const SizedBox(height: 24),
        FilledButton(
            onPressed: () => context.go(welcome ? '/auth' : '/homepage'),
            child: Text(welcome ? 'Account options' : 'Continue as guest'))
      ]));
}

import 'package:material_ui/material_ui.dart';

import '../../auth/data/auth_service.dart';

/// Placeholder screen for signed-in users until projects and tasks exist.
class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.authService, required this.user});

  final AuthService authService;
  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('TaskFlow'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout_rounded),
            onPressed: authService.signOut,
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('You are signed in', style: textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(user.email ?? '', style: textTheme.bodyLarge),
            ],
          ),
        ),
      ),
    );
  }
}

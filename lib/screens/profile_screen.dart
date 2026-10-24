import '../assignment_state.dart';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../auth_session.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _confirmExit(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Выйти из деморежима?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Выйти'),
          ),
        ],
      ),
    );
    if (context.mounted && confirmed == true) {
      final session = context.read<AuthSession>();
      final state = context.read<AssignmentState>();
      if (session.token != null) {
        session.token = null;
        await state.clearSavedSchedule();
      }
      if (!context.mounted) return;
      state.disconnect();
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Профиль')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Анна Русу', style: Theme.of(context).textTheme.headlineMedium),
          const Text('Демонстрационный профиль'),
          const SizedBox(height: 16),
          const ListTile(title: Text('Группа'), subtitle: Text('TI-231')),
          const ListTile(
            title: Text('Электронная почта'),
            subtitle: Text('anna@example.com'),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () => _confirmExit(context),
            child: const Text('Выйти из демо'),
          ),
        ],
      ),
    ),
  );
}

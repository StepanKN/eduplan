import 'package:material_ui/material_ui.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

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
            onPressed: () =>
                Navigator.of(context).popUntil((route) => route.isFirst),
            child: const Text('Выйти из демо'),
          ),
        ],
      ),
    ),
  );
}

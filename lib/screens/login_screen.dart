import 'package:material_ui/material_ui.dart';

import 'schedule_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool registering = false;
  bool hidePassword = true;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('EduPlan')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            registering ? 'Регистрация' : 'Вход в EduPlan',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          if (registering)
            const TextField(
              key: ValueKey('name'),
              decoration: InputDecoration(labelText: 'Имя'),
            ),
          const TextField(
            key: ValueKey('email'),
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(labelText: 'Электронная почта'),
          ),
          TextField(
            key: const ValueKey('password'),
            obscureText: hidePassword,
            autocorrect: false,
            enableSuggestions: false,
            decoration: InputDecoration(
              labelText: 'Пароль',
              suffixIcon: IconButton(
                tooltip: hidePassword ? 'Показать пароль' : 'Скрыть пароль',
                icon: Icon(
                  hidePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: () => setState(() => hidePassword = !hidePassword),
              ),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: null,
            child: Text(registering ? 'Зарегистрироваться' : 'Войти'),
          ),
          TextButton(
            onPressed: () => setState(() {
              registering = !registering;
              hidePassword = true;
            }),
            child: Text(registering ? 'Вернуться ко входу' : 'Создать аккаунт'),
          ),
          OutlinedButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const ScheduleScreen()),
            ),
            child: const Text('Открыть демо'),
          ),
        ],
      ),
    ),
  );
}

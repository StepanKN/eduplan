import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final form = GlobalKey<FormState>();
  bool registering = false;
  bool hidePassword = true;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('EduPlan')),
    body: SafeArea(
      child: Form(
        key: form,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              registering ? 'Регистрация' : 'Вход в EduPlan',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            if (registering)
              TextFormField(
                key: const ValueKey('name'),
                decoration: const InputDecoration(labelText: 'Имя'),
                validator: (value) =>
                    (value ?? '').trim().isEmpty ? 'Введите имя' : null,
              ),
            TextFormField(
              key: const ValueKey('email'),
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Электронная почта'),
              validator: (value) =>
                  RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                      .hasMatch(value?.trim() ?? '')
                  ? null
                  : 'Введите корректный email',
            ),
            TextFormField(
              key: const ValueKey('password'),
              obscureText: hidePassword,
              autocorrect: false,
              enableSuggestions: false,
              validator: (value) =>
                  (value?.length ?? 0) < 8 || (value?.length ?? 0) > 128
                  ? 'Введите от 8 до 128 символов'
                  : null,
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
              onPressed: () {
                if (form.currentState!.validate()) context.go('/schedule');
              },
              child: Text(registering ? 'Зарегистрироваться' : 'Войти'),
            ),
            TextButton(
              onPressed: () => setState(() {
                registering = !registering;
                hidePassword = true;
              }),
              child: Text(
                registering ? 'Вернуться ко входу' : 'Создать аккаунт',
              ),
            ),
            OutlinedButton(
              onPressed: () => context.go('/schedule'),
              child: const Text('Открыть демо'),
            ),
          ],
        ),
      ),
    ),
  );
}

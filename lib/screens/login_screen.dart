import '../assignment_state.dart';
import '../data/http_repository.dart';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../auth_session.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.sessionExpired = false});

  final bool sessionExpired;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final form = GlobalKey<FormState>();
  bool registering = false;
  bool hidePassword = true;
  bool submitting = false;
  bool openingSchedule = false;
  late String? error = widget.sessionExpired
      ? 'Сессия истекла. Войдите снова.'
      : null;
  late String email;
  late String password;
  String? name;

  Future<void> openSavedSchedule() async {
    setState(() => openingSchedule = true);
    try {
      final lessons = await context
          .read<AssignmentState>()
          .scheduleCache
          .load();
      if (!mounted) return;
      if (lessons != null) {
        context.push('/offline-schedule', extra: lessons);
      } else {
        setState(() => error = 'Сохранённого расписания пока нет');
      }
    } on Exception {
      if (mounted)
        setState(() => error = 'Не удалось прочитать сохранённое расписание');
    } finally {
      if (mounted) setState(() => openingSchedule = false);
    }
  }

  Future<void> submit() async {
    final fields = form.currentState!;
    if (!fields.validate()) return;
    fields.save();
    setState(() {
      submitting = true;
      error = null;
    });
    final session = context.read<AuthSession>();
    final state = context.read<AssignmentState>();
    var message = await session.signIn(
      email: email,
      password: password,
      name: registering ? name : null,
    );
    if (message == null) {
      try {
        await state.connect();
      } on ApiException catch (failure) {
        session.token = null;
        message = failure.message;
      }
    }
    if (!mounted) return;
    setState(() {
      submitting = false;
      error = message;
    });
    if (message == null) context.go('/schedule');
  }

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
                onSaved: (value) => name = value?.trim(),
                decoration: const InputDecoration(labelText: 'Имя'),
                validator: (value) =>
                    (value ?? '').trim().isEmpty ? 'Введите имя' : null,
              ),
            TextFormField(
              key: const ValueKey('email'),
              onSaved: (value) => email = value!.trim(),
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
              onSaved: (value) => password = value!,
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
            if (submitting) const LinearProgressIndicator(),
            if (error case final message?)
              Text(
                message,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            FilledButton(
              onPressed: submitting ? null : submit,
              child: Text(registering ? 'Зарегистрироваться' : 'Войти'),
            ),
            TextButton(
              onPressed: submitting
                  ? null
                  : () => setState(() {
                      registering = !registering;
                      hidePassword = true;
                      error = null;
                    }),
              child: Text(
                registering ? 'Вернуться ко входу' : 'Создать аккаунт',
              ),
            ),
            OutlinedButton(
              onPressed: submitting ? null : () => context.go('/schedule'),
              child: const Text('Открыть демо'),
            ),
            TextButton(
              onPressed: submitting || openingSchedule
                  ? null
                  : openSavedSchedule,
              child: const Text('Открыть расписание офлайн'),
            ),
          ],
        ),
      ),
    ),
  );
}

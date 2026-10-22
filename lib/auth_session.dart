import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class AuthSession {
  static const apiUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://10.0.2.2:8080',
  );

  String? token;

  Future<String?> signIn({
    required String email,
    required String password,
    String? name,
  }) async {
    final action = name == null ? 'login' : 'register';
    try {
      final response = await http
          .post(
            Uri.parse('$apiUrl/auth/$action'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'email': email,
              'password': password,
              if (name != null) 'name': name,
            }),
          )
          .timeout(const Duration(seconds: 8));
      if (response.statusCode == 401) return 'Неверный email или пароль';
      if (response.statusCode == 409) return 'Этот email уже зарегистрирован';
      if (response.statusCode == 400) return 'Проверьте данные аккаунта';
      if (response.statusCode != 200 && response.statusCode != 201) {
        return 'Сервер не смог выполнить запрос';
      }
      final data = jsonDecode(response.body);
      if (data is! Map ||
          data['token'] is! String ||
          (data['token'] as String).isEmpty) {
        return 'Сервер вернул некорректный ответ';
      }
      token = data['token'] as String;
      return null;
    } on TimeoutException {
      return 'Сервер не ответил вовремя';
    } on http.ClientException {
      return 'Не удалось подключиться к серверу';
    } on FormatException {
      return 'Сервер вернул некорректный ответ';
    }
  }
}

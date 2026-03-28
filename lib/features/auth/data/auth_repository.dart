import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../core/error/app_exception.dart';

// Використовуємо mock авторизацію локально
// бо ReqRes.in заблокований Cloudflare на Windows
class AuthRepository {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  // Список тестових користувачів (mock)
  static const List<Map<String, String>> _mockUsers = [
    {'email': 'test@test.com', 'password': '123456'},
    {'email': 'user@user.com', 'password': 'password'},
    {'email': 'admin@admin.com', 'password': 'admin123'},
  ];

  Future<void> login(String email, String password) async {
    // Імітуємо затримку мережі
    await Future.delayed(const Duration(milliseconds: 800));

    // Перевіряємо чи існує користувач
    final user = _mockUsers
        .where(
          (u) => u['email'] == email && u['password'] == password,
        )
        .firstOrNull;

    if (user == null) {
      throw AppException('Невірний email або пароль');
    }

    // Генеруємо mock токен
    final token =
        'mock_token_${email.hashCode}_${DateTime.now().millisecondsSinceEpoch}';
    await _storage.write(key: 'access_token', value: token);
    await _storage.write(key: 'user_email', value: email);
  }

  Future<void> register(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 800));

    // Перевіряємо чи email вже існує
    final exists = _mockUsers.any((u) => u['email'] == email);
    if (exists) {
      throw AppException('Користувач з таким email вже існує');
    }

    // Валідація
    if (!email.contains('@')) {
      throw AppException('Невірний формат email');
    }
    if (password.length < 6) {
      throw AppException('Пароль має бути мінімум 6 символів');
    }

    // Генеруємо токен для нового користувача
    final token =
        'mock_token_${email.hashCode}_${DateTime.now().millisecondsSinceEpoch}';
    await _storage.write(key: 'access_token', value: token);
    await _storage.write(key: 'user_email', value: email);
  }

  Future<void> logout() async {
    await _storage.deleteAll();
  }

  Future<bool> isLoggedIn() async {
    final token = await _storage.read(key: 'access_token');
    return token != null;
  }

  Future<String?> getUserEmail() async {
    return await _storage.read(key: 'user_email');
  }
}

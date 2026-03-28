import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:hive_flutter/hive_flutter.dart';

class CacheService {
  static const String _boxName = 'cache_box';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(_boxName);
  }

  Box get _box => Hive.box(_boxName);

  // ВИПРАВЛЕНО: правильна перевірка connectivity
  Future<bool> isOnline() async {
    final List<ConnectivityResult> results =
        await Connectivity().checkConnectivity();
    // Якщо хоча б один результат не є "none" — є інтернет
    return results.any((r) => r != ConnectivityResult.none);
  }

  Future<void> cache(String key, dynamic data) async {
    await _box.put(key, data);
  }

  dynamic getCached(String key) {
    return _box.get(key);
  }

  Future<void> clearAll() async {
    await _box.clear();
  }
}

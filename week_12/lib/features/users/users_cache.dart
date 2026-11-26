import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'user.dart';

class UsersCache {
  static const _webKey = 'usersCacheJson';

  Future<File> _file() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/users.json');
  }

  Future<void> save(List<User> users) async {
    final json = jsonEncode([for (final user in users) user.toJson()]);
    if (kIsWeb) {
      await SharedPreferencesAsync().setString(_webKey, json);
      return;
    }
    final file = await _file();
    await file.writeAsString(json);
  }

  Future<List<User>?> load() async {
    if (kIsWeb) {
      final json = await SharedPreferencesAsync().getString(_webKey);
      if (json == null) return null;
      return _decode(json);
    }
    final file = await _file();
    if (!await file.exists()) return null;
    return _decode(await file.readAsString());
  }

  List<User> _decode(String json) {
    final decoded = jsonDecode(json) as List<dynamic>;
    return decoded
        .map((item) => User.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'user.dart';
import 'users_cache.dart';

typedef UsersResult = ({List<User> items, bool fromCache});

abstract interface class UserRepository {
  Future<UsersResult> getAll();
  Future<User> getById(int id);
  Future<User> create(User draft);
}

class HttpUserRepository implements UserRepository {
  HttpUserRepository(this._api, this._cache);

  final ApiClient _api;
  final UsersCache _cache;

  @override
  Future<UsersResult> getAll() async {
    try {
      final r = await _api.get(Uri.https(_api.host, '/users'));
      final fresh = _parse<List<User>>(
        'users',
        r,
        (json) => (json as List<dynamic>)
            .map((e) => User.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
      await _cache.save(fresh);
      return (items: fresh, fromCache: false);
    } on NoConnectionException {
      final saved = await _cache.load();
      if (saved == null) rethrow;
      return (items: saved, fromCache: true);
    }
  }

  @override
  Future<User> getById(int id) async {
    final r = await _api.get(Uri.https(_api.host, '/users/$id'));
    return _parse(
      'users/$id',
      r,
      (json) => User.fromJson(json as Map<String, dynamic>),
    );
  }

  @override
  Future<User> create(User draft) async {
    final body = jsonEncode(draft.toJson()..remove('id'));
    final r = await _api.post(Uri.https(_api.host, '/users'), body);
    if (r.statusCode != 201) {
      throw BadResponseException('users: expected 201, got ${r.statusCode}');
    }
    return _parse(
      'users',
      r,
      (json) => User.fromJson(json as Map<String, dynamic>),
    );
  }

  T _parse<T>(String where, http.Response r, T Function(dynamic json) build) {
    final json = _api.decode(r);
    try {
      return build(json);
    } on TypeError catch (e) {
      throw BadResponseException('$where: $e');
    } on FormatException catch (e) {
      throw BadResponseException('$where: $e');
    }
  }
}

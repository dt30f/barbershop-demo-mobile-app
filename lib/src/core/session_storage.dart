import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

class SessionStorage {
  const SessionStorage();

  static const _sessionKey = 'customer_session';

  Future<CustomerSession?> readSession() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_sessionKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }

    return CustomerSession.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
  }

  Future<void> writeSession(CustomerSession? session) async {
    final preferences = await SharedPreferences.getInstance();
    if (session == null) {
      await preferences.remove(_sessionKey);
      return;
    }

    await preferences.setString(_sessionKey, jsonEncode(session.toJson()));
  }
}

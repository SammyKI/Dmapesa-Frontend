

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthProvider with ChangeNotifier {
  String? _crNumber;
  final _storage = const FlutterSecureStorage();

  String? get crNumber => _crNumber;
  bool get isLoggedIn => _crNumber != null;

  Future<void> login(String cr) async {
    _crNumber = cr;
    await _storage.write(key: 'crNumber', value: cr);
    notifyListeners();
  }

  Future<void> logout() async {
    _crNumber = null;
    await _storage.delete(key: 'crNumber');
    notifyListeners();
  }

  Future<void> loadAuth() async {
    _crNumber = await _storage.read(key: 'crNumber');
    notifyListeners();
  }
}
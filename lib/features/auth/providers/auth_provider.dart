import 'dart:convert';

import 'package:flutter/material.dart';

import '../../../core/data/demo_data_store.dart';
import '../../../core/models/user_model.dart';
import '../../../core/services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({required this.authService});

  final AuthService authService;

  UserModel? _user;
  UserModel? get user => _user;
  bool get isLoggedIn => _user != null;

  Future<void> hydrateFromDisk() async {
    final raw = await authService.readUserJson();
    if (raw == null || raw.isEmpty) return;
    try {
      _user = UserModel.fromJson(json.decode(raw) as Map<String, dynamic>);
      notifyListeners();
    } catch (_) {}
  }

  /// Static build: no server session — cached user from disk is enough.
  Future<void> restoreSessionFromServer() async {}

  Future<void> login(String email, String password, {UserRole? role}) async {
    final u = DemoDataStore.instance.login(email, password, role: role);
    _user = u;
    await authService.saveUserJson(json.encode(_user!.toJson()));
    notifyListeners();
  }

  Future<void> register({
    required String username,
    required String email,
    required String password,
    UserRole role = UserRole.donor,
  }) async {
    if (password.length < 6) throw Exception('Password must be at least 6 characters');
    final id = DemoDataStore.instance.allocateUserId();
    final u = UserModel(
      id: id,
      username: username.trim(),
      email: email.trim(),
      role: role,
      createdAt: DateTime.now(),
    );
    DemoDataStore.instance.registerUser(u, password);
    _user = u;
    await authService.saveUserJson(json.encode(_user!.toJson()));
    notifyListeners();
  }

  Future<void> logout() async {
    await authService.clearUser();
    _user = null;
    notifyListeners();
  }

  Future<void> applyUserFromServerMap(Map<String, dynamic> map) async {
    _user = UserModel.fromJson(map);
    await authService.saveUserJson(json.encode(_user!.toJson()));
    notifyListeners();
  }

  Future<void> updateDisplayName(String name) async {
    if (_user == null) return;
    DemoDataStore.instance.updateUserDisplayName(_user!.id, name.trim());
    _user = UserModel(
      id: _user!.id,
      username: name.trim(),
      email: _user!.email,
      role: _user!.role,
      profilePicture: _user!.profilePicture,
      createdAt: _user!.createdAt,
    );
    await authService.saveUserJson(json.encode(_user!.toJson()));
    notifyListeners();
  }
}

extension on UserModel {
  Map<String, dynamic> toJson() => {
        '_id': id,
        'username': username,
        'email': email,
        'role': role.name,
        if (profilePicture != null) 'profilePicture': profilePicture,
        if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      };
}

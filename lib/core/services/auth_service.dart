import 'package:hive_flutter/hive_flutter.dart';
import 'package:study_mate/core/storage/hive_storage.dart';

class AuthService {
  AuthService._();
  static final instance = AuthService._();
  Box<dynamic> get _box => Hive.box<dynamic>(HiveBoxes.auth);
  bool get isLoggedIn => _box.get('isLoggedIn', defaultValue: false) == true;
  String? get currentUser => _box.get('userEmail') as String?;
  bool get onboardingSeen =>
      _box.get('onboardingSeen', defaultValue: false) == true;
  Future<void> login(String email) => _box.putAll({
    'isLoggedIn': true,
    'userEmail': email,
    'lastLoginDate': DateTime.now(),
  });
  Future<void> logout() async {
    await _box.deleteAll(['userEmail', 'lastLoginDate']);
    await _box.put('isLoggedIn', false);
  }

  Future<void> markOnboardingSeen() => _box.put('onboardingSeen', true);
}

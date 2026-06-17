import 'package:firebase_auth/firebase_auth.dart';
import '../datasources/firebase_datasource.dart';
import '../models/user_model.dart';

class AuthRepository {
  final FirebaseDatasource _datasource;

  AuthRepository(this._datasource);

  Future<UserCredential> login(String email, String password) {
    return _datasource.login(email, password);
  }

  Future<void> logout() {
    return _datasource.logout();
  }

  Future<UserModel> getUserProfile(String userId) {
    return _datasource.getUserProfile(userId);
  }
}

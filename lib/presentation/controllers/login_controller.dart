import 'package:flutter/foundation.dart';

import '../../core/constants/app_strings.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/repositories.dart';
import '../../data/services/session.dart';

class LoginController extends ChangeNotifier {
  LoginController({AuthRepository? repository})
      : _repository = repository ?? Repositories.auth;

  final AuthRepository _repository;

  bool loading = false;
  String? errorMessage;

  /// Retorna true quando o login deu certo.
  Future<bool> login(String attendanceNumber) async {
    loading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final patient = await _repository.loginWithAttendance(attendanceNumber);
      Session.start(patient);
      return true;
    } on InvalidAttendanceException {
      errorMessage = AppStrings.attendanceNotFound;
      return false;
    } catch (_) {
      errorMessage = AppStrings.genericError;
      return false;
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}

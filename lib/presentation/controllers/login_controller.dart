import 'package:flutter/foundation.dart';

import '../../core/constants/app_strings.dart';
import '../../data/models/patient.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/repositories.dart';
import '../../data/services/session.dart';

class LoginController extends ChangeNotifier {
  LoginController({AuthRepository? repository})
      : _repository = repository ?? Repositories.auth;

  final AuthRepository _repository;

  bool loading = false;
  String? errorMessage;

  /// Paciente encontrado pelo número de atendimento; a sessão só começa
  /// depois que a pessoa informa o nome ([start]).
  Patient? _patient;

  /// Retorna true quando o número de atendimento existe.
  Future<bool> login(String attendanceNumber) async {
    loading = true;
    errorMessage = null;
    notifyListeners();

    try {
      _patient = await _repository.loginWithAttendance(attendanceNumber);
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

  /// Começa a sessão com o nome informado por quem recebeu a pulseira.
  /// O nome vale só no app (não altera o cadastro no Firestore) e é o que
  /// aparece na tela inicial e, só o primeiro nome, no painel da enfermagem.
  void start(String name) {
    final patient = _patient;
    if (patient == null) return;
    Session.start(patient.copyWith(name: name));
  }
}
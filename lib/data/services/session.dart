import '../models/patient.dart';

/// Guarda o paciente logado enquanto o app está aberto.
/// Quando o backend existir, aqui entra o token / armazenamento local.
class Session {
  Session._();

  static Patient? currentPatient;

  static bool get isLoggedIn => currentPatient != null;

  static void start(Patient patient) => currentPatient = patient;

  static void end() => currentPatient = null;
}

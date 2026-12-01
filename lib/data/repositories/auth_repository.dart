import '../models/patient.dart';

class InvalidAttendanceException implements Exception {
  const InvalidAttendanceException();
}

/// Contrato de autenticação por número de atendimento.
abstract class AuthRepository {
  /// Retorna o paciente do atendimento ou lança [InvalidAttendanceException].
  Future<Patient> loginWithAttendance(String attendanceNumber);
}

/// Versão fictícia: números de atendimento de teste.
///
/// Use no login:  123456  (Kaio, leito 204-A)
///                654321  (Maria, leito 101-B)
///                111111  (João, leito 305-C)
class MockAuthRepository implements AuthRepository {
  static final Map<String, Patient> _patients = {
    '123456': Patient(
      id: 'p1',
      name: 'Kaio',
      bed: '204-A',
      admissionDate: DateTime(2026, 11, 9),
      attendanceNumber: '123456',
    ),
    '654321': Patient(
      id: 'p2',
      name: 'Maria',
      bed: '101-B',
      admissionDate: DateTime(2026, 11, 20),
      attendanceNumber: '654321',
    ),
    '111111': Patient(
      id: 'p3',
      name: 'João',
      bed: '305-C',
      admissionDate: DateTime(2026, 11, 28),
      attendanceNumber: '111111',
    ),
  };

  @override
  Future<Patient> loginWithAttendance(String attendanceNumber) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    final patient = _patients[attendanceNumber.trim()];
    if (patient == null) throw const InvalidAttendanceException();
    return patient;
  }
}

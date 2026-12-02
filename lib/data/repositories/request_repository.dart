import 'dart:async';

import '../models/patient_request.dart';
import '../models/request_category.dart';

/// Contrato de acesso aos dados. Há duas implementações:
/// [MockRequestRepository] (dados em memória, para testes) e
/// `FirestoreRequestRepository` (tempo real, usada quando o Firebase está configurado).
/// (O paciente logado vem de [Session], preenchida no login.)
abstract class RequestRepository {
  Future<List<PatientRequest>> getRequests();

  /// Emite a lista do paciente logado sempre que algo muda
  /// (inclusive quando a enfermagem muda o status no painel).
  Stream<List<PatientRequest>> watchRequests();

  Future<PatientRequest> sendRequest({
    required RequestCategory category,
    required String description,
  });
  Future<PatientRequest> sendEmergency();
}

/// Falha ao enviar uma solicitação (sem internet, tempo esgotado, etc.).
class RequestSendException implements Exception {
  const RequestSendException([this.message = 'Não foi possível enviar.']);
  final String message;

  @override
  String toString() => 'RequestSendException: $message';
}

class MockRequestRepository implements RequestRepository {
  final List<PatientRequest> _requests = [
    PatientRequest(
      id: '1',
      category: RequestCategory.comodidade,
      description: 'Água solicitada',
      createdAt: DateTime.now().copyWith(hour: 9, minute: 15),
      status: RequestStatus.attended,
    ),
  ];
  final _changes = StreamController<void>.broadcast();

  @override
  Future<List<PatientRequest>> getRequests() async {
    final list = [..._requests];
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Stream<List<PatientRequest>> watchRequests() async* {
    yield await getRequests();
    await for (final _ in _changes.stream) {
      yield await getRequests();
    }
  }

  @override
  Future<PatientRequest> sendRequest({
    required RequestCategory category,
    required String description,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final request = PatientRequest(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      category: category,
      description: description,
      createdAt: DateTime.now(),
    );
    _requests.add(request);
    _changes.add(null);
    return request;
  }

  @override
  Future<PatientRequest> sendEmergency() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final request = PatientRequest(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      isEmergency: true,
      description: 'Emergência acionada',
      createdAt: DateTime.now(),
    );
    _requests.add(request);
    _changes.add(null);
    return request;
  }
}

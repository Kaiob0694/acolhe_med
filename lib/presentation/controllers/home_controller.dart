import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/models/patient.dart';
import '../../data/models/patient_request.dart';
import '../../data/models/request_category.dart';
import '../../data/repositories/repositories.dart';
import '../../data/repositories/request_repository.dart';
import '../../data/services/session.dart';

/// Resultado de tentar acionar a emergência.
enum EmergencyResult { sent, alreadyActive, failed }

/// Controller simples com ChangeNotifier (sem pacotes externos).
/// Quando o projeto crescer, dá para trocar por Provider/Riverpod/Bloc.
class HomeController extends ChangeNotifier {
  HomeController({RequestRepository? repository})
      : _repository = repository ?? Repositories.requests;

  final RequestRepository _repository;
  StreamSubscription<List<PatientRequest>>? _subscription;
  bool _disposed = false;

  Patient? patient;
  List<PatientRequest> requests = [];
  bool loading = true;
  int unreadNotifications = 1;

  /// `true` enquanto uma emergência está sendo enviada (bloqueia novos toques).
  bool sendingEmergency = false;

  /// Id da última emergência enviada por este aparelho. Cobre o curto intervalo
  /// em que o envio já terminou, mas a lista em tempo real ainda não a trouxe.
  String? _justSentEmergencyId;

  /// Já existe uma emergência deste paciente que a enfermagem ainda não
  /// atendeu (pendente ou em atendimento). Enquanto isso, não cria outra.
  bool get hasActiveEmergency =>
      requests.any(
        (r) => r.isEmergency && r.status != RequestStatus.attended,
      ) ||
      (_justSentEmergencyId != null &&
          !requests.any((r) => r.id == _justSentEmergencyId));

  /// Começa a acompanhar as solicitações do paciente em tempo real
  /// (a lista se atualiza sozinha, inclusive quando a enfermagem muda o status).
  void load() {
    loading = true;
    notifyListeners();
    patient = Session.currentPatient;
    _subscription?.cancel();
    _subscription = _repository.watchRequests().listen(
      (list) {
        requests = list;
        if (_justSentEmergencyId != null &&
            list.any((r) => r.id == _justSentEmergencyId)) {
          _justSentEmergencyId = null; // a lista já mostra a emergência
        }
        loading = false;
        notifyListeners();
      },
      onError: (Object error) {
        debugPrint('Erro ao carregar solicitações: $error');
        loading = false;
        notifyListeners();
      },
    );
  }

  /// Retorna `false` se não foi possível enviar (ex.: sem internet).
  Future<bool> sendRequest(RequestCategory category, String description) async {
    try {
      await _repository.sendRequest(category: category, description: description);
      return true;
    } catch (e) {
      debugPrint('Falha ao enviar solicitação: $e');
      return false;
    }
  }

  /// Aciona a emergência uma única vez: ignora toques enquanto há um envio em
  /// andamento ou uma emergência anterior ainda não atendida.
  Future<EmergencyResult> sendEmergency() async {
    if (sendingEmergency || hasActiveEmergency) {
      return EmergencyResult.alreadyActive;
    }
    sendingEmergency = true;
    notifyListeners();
    try {
      final request = await _repository.sendEmergency();
      _justSentEmergencyId = request.id;
      return EmergencyResult.sent;
    } catch (e) {
      debugPrint('Falha ao enviar emergência: $e');
      return EmergencyResult.failed;
    } finally {
      sendingEmergency = false;
      notifyListeners();
    }
  }

  void clearNotifications() {
    unreadNotifications = 0;
    notifyListeners();
  }

  @override
  void notifyListeners() {
    // O envio pode terminar depois que o paciente saiu da tela.
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _subscription?.cancel();
    super.dispose();
  }
}
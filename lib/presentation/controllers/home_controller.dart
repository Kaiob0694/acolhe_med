import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/models/patient.dart';
import '../../data/models/patient_request.dart';
import '../../data/models/request_category.dart';
import '../../data/repositories/repositories.dart';
import '../../data/repositories/request_repository.dart';
import '../../data/services/session.dart';

/// Controller simples com ChangeNotifier (sem pacotes externos).
/// Quando o projeto crescer, dá para trocar por Provider/Riverpod/Bloc.
class HomeController extends ChangeNotifier {
  HomeController({RequestRepository? repository})
      : _repository = repository ?? Repositories.requests;

  final RequestRepository _repository;
  StreamSubscription<List<PatientRequest>>? _subscription;

  Patient? patient;
  List<PatientRequest> requests = [];
  bool loading = true;
  int unreadNotifications = 1;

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

  /// Retorna `false` se a emergência não foi enviada.
  Future<bool> sendEmergency() async {
    try {
      await _repository.sendEmergency();
      return true;
    } catch (e) {
      debugPrint('Falha ao enviar emergência: $e');
      return false;
    }
  }

  void clearNotifications() {
    unreadNotifications = 0;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

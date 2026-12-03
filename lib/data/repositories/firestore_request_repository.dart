import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/patient.dart';
import '../models/patient_request.dart';
import '../models/request_category.dart';
import '../services/session.dart';
import 'request_repository.dart';

/// Guarda as solicitações no Cloud Firestore (coleção `requests`).
///
/// O painel da enfermagem (`dashboard/`) escuta essa mesma coleção e mostra
/// cada novo documento em tempo real. Os nomes dos campos e dos status
/// ('pending', 'inProgress', 'attended') precisam ficar iguais aos do painel
/// e aos de `firestore.rules`.
class FirestoreRequestRepository implements RequestRepository {
  FirestoreRequestRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _db = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  static const _sendTimeout = Duration(seconds: 8);

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection('requests');

  Patient _patient() {
    final patient = Session.currentPatient;
    if (patient == null) throw StateError('Nenhum paciente logado.');
    return patient;
  }

  /// O app entra no Firebase de forma anônima; o vínculo com o paciente
  /// é feito pelo campo `patientId` de cada solicitação.
  Future<String> _uid() async {
    final user = _auth.currentUser ?? (await _auth.signInAnonymously()).user;
    if (user == null) throw const RequestSendException('Sem acesso ao servidor.');
    return user.uid;
  }

  Query<Map<String, dynamic>> _mine(String uid, Patient patient) => _col
      .where('authUid', isEqualTo: uid)
      .where('patientId', isEqualTo: patient.id)
      .limit(50);

  List<PatientRequest> _toSortedList(QuerySnapshot<Map<String, dynamic>> snap) {
    final list = snap.docs.map(_fromDoc).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  PatientRequest _fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    final categoryName = data['category'] as String?;
    // Nome da enfermeira que aceitou o pedido (gravado pelo painel da enfermagem).
    final attendedBy = data['attendedBy'];
    return PatientRequest(
      id: doc.id,
      category: categoryName == null
          ? null
          : RequestCategory.values.asNameMap()[categoryName],
      isEmergency: data['isEmergency'] == true,
      description: (data['description'] as String?) ?? '',
      // Logo depois do envio o horário do servidor ainda não chegou (null).
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: RequestStatus.values.asNameMap()[data['status']] ??
          RequestStatus.pending,
      attendedBy: attendedBy is String ? attendedBy : null,
    );
  }

  @override
  Future<List<PatientRequest>> getRequests() async {
    final patient = _patient();
    final snap = await _mine(await _uid(), patient).get();
    return _toSortedList(snap);
  }

  @override
  Stream<List<PatientRequest>> watchRequests() async* {
    final patient = _patient();
    final uid = await _uid();
    yield* _mine(uid, patient).snapshots().map(_toSortedList);
  }

  @override
  Future<PatientRequest> sendRequest({
    required RequestCategory category,
    required String description,
  }) =>
      _create(category: category, description: description, emergency: false);

  @override
  Future<PatientRequest> sendEmergency() => _create(
        category: null,
        description: 'Emergência acionada',
        emergency: true,
      );

  Future<PatientRequest> _create({
    required RequestCategory? category,
    required String description,
    required bool emergency,
  }) async {
    final patient = _patient();
    final ref = _col.doc();
    try {
      final uid = await _uid().timeout(_sendTimeout);
      await ref.set({
        'authUid': uid,
        'patientId': patient.id,
        // Só o primeiro nome vai para o painel (minimiza dado pessoal).
        'patientName': patient.name.trim().split(' ').first,
        'bed': patient.bed,
        'category': category?.name,
        'isEmergency': emergency,
        'description': description,
        'status': RequestStatus.pending.name,
        'createdAt': FieldValue.serverTimestamp(),
      }).timeout(_sendTimeout);
    } on TimeoutException {
      throw const RequestSendException('Tempo esgotado ao enviar.');
    } on FirebaseException catch (e) {
      throw RequestSendException(e.message ?? 'Falha ao enviar.');
    }
    return PatientRequest(
      id: ref.id,
      category: category,
      isEmergency: emergency,
      description: description,
      createdAt: DateTime.now(),
    );
  }
}

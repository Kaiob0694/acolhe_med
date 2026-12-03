import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/patient.dart';
import 'auth_repository.dart';

/// Login por número de atendimento lendo a coleção `patients` do Firestore.
///
/// Cada documento tem como ID o número de atendimento (6 dígitos) e os campos
/// `attendanceNumber`, `name`, `bed` e `admissionDate` (Timestamp).
/// Para cadastrar pacientes use `dashboard/seed-patients.mjs`.
class FirestoreAuthRepository implements AuthRepository {
  FirestoreAuthRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _db = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  static const _timeout = Duration(seconds: 8);

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  @override
  Future<Patient> loginWithAttendance(String attendanceNumber) async {
    final number = attendanceNumber.trim();
    if (number.isEmpty) throw const InvalidAttendanceException();

    // As regras exigem usuário autenticado (o app entra de forma anônima).
    if (_auth.currentUser == null) {
      await _auth.signInAnonymously().timeout(_timeout);
    }

    final doc = await _db.collection('patients').doc(number).get().timeout(_timeout);
    final data = doc.data();
    if (!doc.exists || data == null) throw const InvalidAttendanceException();

    return Patient(
      id: doc.id,
      name: (data['name'] as String?) ?? '',
      bed: (data['bed'] as String?) ?? '',
      admissionDate:
          (data['admissionDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      attendanceNumber: number,
    );
  }
}

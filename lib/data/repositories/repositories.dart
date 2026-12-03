import '../services/firebase_bootstrap.dart';
import 'auth_repository.dart';
import 'firestore_auth_repository.dart';
import 'firestore_request_repository.dart';
import 'request_repository.dart';

/// Ponto único para obter os repositórios do app.
/// Usa o Firestore quando o Firebase está configurado; caso contrário,
/// cai nos dados de teste em memória (app continua rodando em desenvolvimento).
/// Ter uma instância só também faz Home e "Ver Todas" enxergarem os mesmos dados.
class Repositories {
  Repositories._();

  static RequestRepository? _requests;
  static AuthRepository? _auth;

  static RequestRepository get requests => _requests ??=
      FirebaseBootstrap.configured
          ? FirestoreRequestRepository()
          : MockRequestRepository();

  /// Login por número de atendimento: pacientes da coleção `patients`
  /// (Firestore) ou, sem Firebase, os 3 pacientes fictícios do mock.
  static AuthRepository get auth => _auth ??= FirebaseBootstrap.configured
      ? FirestoreAuthRepository()
      : MockAuthRepository();
}

import '../services/firebase_bootstrap.dart';
import 'firestore_request_repository.dart';
import 'request_repository.dart';

/// Ponto único para obter o repositório de solicitações.
/// Usa o Firestore quando o Firebase está configurado; caso contrário,
/// cai nos dados de teste em memória (app continua rodando em desenvolvimento).
/// Ter uma instância só também faz Home e "Ver Todas" enxergarem os mesmos dados.
class Repositories {
  Repositories._();

  static RequestRepository? _requests;

  static RequestRepository get requests => _requests ??=
      FirebaseBootstrap.configured
          ? FirestoreRequestRepository()
          : MockRequestRepository();
}

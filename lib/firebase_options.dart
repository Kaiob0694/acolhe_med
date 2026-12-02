// ARQUIVO PROVISÓRIO.
//
// Rode `flutterfire configure` na raiz do projeto: ele substitui este arquivo
// pelo real (com as chaves do seu projeto Firebase). Enquanto este provisório
// existir, o app roda com dados de teste em memória.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform => throw UnsupportedError(
        'Firebase ainda não configurado. Rode: flutterfire configure',
      );
}

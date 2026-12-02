import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../firebase_options.dart';

/// Inicializa o Firebase na abertura do app.
///
/// Se o projeto ainda não foi configurado (`flutterfire configure`),
/// [configured] fica `false` e o app usa os dados de teste em memória.
class FirebaseBootstrap {
  FirebaseBootstrap._();

  static bool configured = false;

  static Future<void> init() async {
    try {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
      configured = true;
    } on UnsupportedError {
      debugPrint(
        'Firebase não configurado: usando dados de teste. '
        'Rode "flutterfire configure" para ligar o painel em tempo real.',
      );
    }
  }
}

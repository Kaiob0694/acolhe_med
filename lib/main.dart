import 'package:flutter/material.dart';

import 'app.dart';
import 'data/services/firebase_bootstrap.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseBootstrap.init();
  runApp(const AcolheMedApp());
}

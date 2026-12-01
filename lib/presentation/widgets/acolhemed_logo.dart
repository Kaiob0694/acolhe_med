import 'package:flutter/material.dart';

import 'animated_logo.dart';

/// Logo estático (usa assets/images/logo.png, ou o provisório em código).
class AcolheMedLogo extends StatelessWidget {
  const AcolheMedLogo({super.key, this.height = 52});

  final double height;

  @override
  Widget build(BuildContext context) {
    return AnimatedAcolheMedLogo(height: height);
  }
}

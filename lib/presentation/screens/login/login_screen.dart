import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../controllers/login_controller.dart';
import '../../widgets/animated_logo.dart';
import '../../widgets/name_dialog.dart';
import '../../widgets/wave_header_painter.dart';
import 'qr_scan_screen.dart';

/// Abertura animada + login (conforme protótipo):
///
///  0.3–1.3s  ícone do coração aparece
///  1.9–2.9s  texto "AcolheMed" é revelado
///  4.2–4.8s  logo some
///  4.8–5.8s  gradiente azul/verde desce cobrindo a tela
///  7.0–8.0s  gradiente sobe e vira o cabeçalho claro do login
///  7.8–8.4s  formulário aparece
///
/// Toque na tela durante a abertura para pular.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  /// A abertura toca só uma vez por execução do app (não repete após "Sair").
  static bool _introPlayed = false;

  static const _total = 8.4; // segundos

  late final AnimationController _anim;
  final _controller = LoginController();
  final _attendance = TextEditingController();
  String? _localError;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 8400),
    );
    _anim.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _introPlayed = true;
        if (mounted) setState(() {});
      }
    });
    if (_introPlayed) {
      _anim.value = 1;
    } else {
      _anim.forward();
    }
  }

  @override
  void dispose() {
    _anim.dispose();
    _controller.dispose();
    _attendance.dispose();
    super.dispose();
  }

  bool get _introDone => _anim.isCompleted;

  void _skip() {
    _introPlayed = true;
    _anim.value = 1;
  }

  /// Progresso 0..1 de um trecho da linha do tempo (em segundos).
  double _seg(double from, double to, [Curve curve = Curves.linear]) {
    final t = ((_anim.value * _total - from) / (to - from)).clamp(0.0, 1.0);
    return curve.transform(t);
  }

  Future<void> _submit() async {
    final text = _attendance.text.trim();
    String? error;
    if (text.isEmpty) {
      error = AppStrings.attendanceRequired;
    } else if (text.length < 6) {
      error = AppStrings.attendanceTooShort;
    }
    if (error != null) {
      setState(() => _localError = error);
      return;
    }
    setState(() => _localError = null);
    FocusScope.of(context).unfocus();

    final ok = await _controller.login(text);
    if (!mounted || !ok) return;

    // Número válido (digitado ou lido do QR): pede o nome de quem usa a pulseira.
    final name = await NameDialog.show(context);
    if (!mounted || name == null) return; // cancelou: continua no login
    _controller.start(name);
    Navigator.pushReplacementNamed(context, AppRoutes.home);
  }

  /// Abre a câmera, lê o QR code da pulseira e segue o mesmo caminho do número digitado.
  Future<void> _scanQr() async {
    FocusScope.of(context).unfocus();
    final code = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const QrScanScreen()),
    );
    if (!mounted || code == null) return;
    _attendance.text = code;
    await _submit();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final w = size.width;
    final h = size.height;
    final headerH = (h * 0.41).clamp(300.0, 380.0);

    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false,
      body: AnimatedBuilder(
        animation: _anim,
        builder: (context, _) {
          final drop = _seg(4.8, 5.8, Curves.easeInOutCubic);
          final exit = _seg(7.0, 8.0, Curves.easeInOutCubic);
          final fullBottom = h + 80;
          final bottom = exit > 0
              ? lerpDouble(fullBottom, headerH, exit)!
              : fullBottom * drop;

          final splashOpacity = 1 - _seg(4.2, 4.8);
          final headerLogoOpacity = _seg(7.3, 8.0);
          final formOpacity = _seg(7.8, 8.4);

          return Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: WaveHeaderPainter(bottom: bottom, light: exit),
                ),
              ),

              // Logo da abertura (centralizado)
              if (splashOpacity > 0)
                Positioned.fill(
                  child: Center(
                    child: Opacity(
                      opacity: splashOpacity,
                      child: AnimatedAcolheMedLogo(
                        iconProgress: _seg(0.3, 1.3, Curves.easeOut),
                        wordProgress: _seg(1.9, 2.9, Curves.easeInOutCubic),
                        height: 64,
                      ),
                    ),
                  ),
                ),

              // Logo do cabeçalho do login
              if (headerLogoOpacity > 0)
                Positioned(
                  left: w * 0.10,
                  top: headerH * 0.35,
                  child: Opacity(
                    opacity: headerLogoOpacity,
                    child: const AnimatedAcolheMedLogo(height: 110),
                  ),
                ),

              // Formulário
              Positioned.fill(
                child: AbsorbPointer(
                  absorbing: !_introDone,
                  child: Opacity(
                    opacity: formOpacity,
                    child: _buildForm(headerH),
                  ),
                ),
              ),

              // Toque para pular a abertura
              if (!_introDone)
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _skip,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildForm(double headerH) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;

    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final error = _localError ?? _controller.errorMessage;
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(32, headerH + 48, 32, 24 + keyboard),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ShaderMask(
                shaderCallback: (rect) => const LinearGradient(
                  colors: [Color(0xFF1FA39B), Color(0xFF1B72B8)],
                ).createShader(rect),
                child: const Text(
                  AppStrings.loginTitle,
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              _GradientPill(
                child: TextField(
                  controller: _attendance,
                  enabled: !_controller.loading,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  textAlign: TextAlign.center,
                  maxLength: 6,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onSubmitted: (_) => _submit(),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 3,
                    color: AppColors.greenDark,
                  ),
                  decoration: const InputDecoration(
                    hintText: AppStrings.attendanceNumber,
                    hintStyle: TextStyle(
                      fontSize: 14,
                      letterSpacing: 0,
                      fontWeight: FontWeight.w400,
                      color: Color(0xFF555555),
                    ),
                    counterText: '',
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              if (error != null) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.error_outline,
                        size: 18, color: AppColors.badge),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        error,
                        style: const TextStyle(
                          color: AppColors.badge,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,   // ← largura total do campo (botão centralizado)
                height: 48,
                child: OutlinedButton(
                  onPressed: _controller.loading ? null : _submit,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.greenDark,
                    side: const BorderSide(color: AppColors.blueDark),
                    shape: const StadiumBorder(),
                  ),
                  child: _controller.loading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2.5),
                        )
                      : const Text(
                          AppStrings.enter,
                          style: TextStyle(fontSize: 15),
                        ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: TextButton.icon(
                  onPressed: _controller.loading ? null : _scanQr,
                  icon: const Icon(Icons.qr_code_scanner),
                  label: const Text(AppStrings.scanQr),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.blueDark,
                    shape: const StadiumBorder(),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                AppStrings.loginHelp,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: AppColors.textSubtitle),
              ),
              const SizedBox(height: 16),
              const _DemoHint(),
            ],
          ),
        );
      },
    );
  }
}

/// Campo com borda em gradiente (verde → azul) e cantos totalmente redondos.
class _GradientPill extends StatelessWidget {
  const _GradientPill({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(1.8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          colors: [Color(0xFF1DD3A0), AppColors.blueDark],
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
        ),
        child: child,
      ),
    );
  }
}

/// Dica visível só para testes (remover quando houver backend real).
class _DemoHint extends StatelessWidget {
  const _DemoHint();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.pendingBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Text(
        'Modo teste — números válidos: 123456, 654321 ou 111111',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 13, color: Color(0xFF5C4A00)),
      ),
    );
  }
}
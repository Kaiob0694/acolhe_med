import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../controllers/login_controller.dart';
import '../../widgets/acolhemed_logo.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _controller = LoginController();
  final _formKey = GlobalKey<FormState>();
  final _attendanceController = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    _attendanceController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final ok = await _controller.login(_attendanceController.text);
    if (!mounted || !ok) return;
    Navigator.pushReplacementNamed(context, AppRoutes.home);
  }

  String? _validate(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return AppStrings.attendanceRequired;
    if (text.length < 6) return AppStrings.attendanceTooShort;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.headerGradient),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: ListenableBuilder(
                  listenable: _controller,
                  builder: (context, _) => _buildContent(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Center(child: AcolheMedLogo(height: 72)),
        const SizedBox(height: 40),
        const Text(
          AppStrings.welcome,
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w800,
            color: AppColors.textTitle,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          AppStrings.loginSubtitle,
          style: TextStyle(fontSize: 16, color: AppColors.textSubtitle),
        ),
        const SizedBox(height: 28),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.10),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _attendanceController,
                  enabled: !_controller.loading,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  maxLength: 6,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 4,
                    color: AppColors.greenDark,
                  ),
                  decoration: const InputDecoration(
                    labelText: AppStrings.attendanceNumber,
                    hintText: '000000',
                    counterText: '',
                    prefixIcon: Icon(Icons.badge_outlined),
                  ),
                  validator: _validate,
                  onFieldSubmitted: (_) => _submit(),
                ),
                if (_controller.errorMessage != null) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.error_outline,
                          size: 18, color: AppColors.badge),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          _controller.errorMessage!,
                          style: const TextStyle(
                            color: AppColors.badge,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _controller.loading ? null : _submit,
                  child: _controller.loading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          AppStrings.enter,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          AppStrings.loginHelp,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: AppColors.textSubtitle),
        ),
        const SizedBox(height: 16),
        const _DemoHint(),
      ],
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

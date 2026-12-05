import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/request_category.dart';
import '../../../data/services/session.dart';
import '../../controllers/home_controller.dart';
import '../../widgets/category_card.dart';
import '../../widgets/emergency_button.dart';
import '../../widgets/entrance_animation.dart';
import '../../widgets/home_header.dart';
import '../../widgets/home_header_background.dart';
import '../../widgets/patient_info_card.dart';
import '../../widgets/request_tile.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _controller = HomeController();

  @override
  void initState() {
    super.initState();
    if (!Session.isLoggedIn) {
      // Sem login: volta para a tela de login.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          Navigator.pushReplacementNamed(context, AppRoutes.login);
        }
      });
      return;
    }
    _controller.load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(AppStrings.logoutTitle),
        content: const Text(AppStrings.logoutMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(110, 44)),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(AppStrings.logout),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    Session.end();
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);
  }

  Future<void> _openCategory(RequestCategory category) async {
    final result = await Navigator.pushNamed<Object?>(
      context,
      AppRoutes.categoryRequest,
      arguments: category,
    );
    if (result is String) {
      final ok = await _controller.sendRequest(category, result);
      if (!mounted) return;
      _showMessage(ok ? AppStrings.requestSent : AppStrings.sendFailed);
    }
  }

  /// `true` do primeiro toque até o fim do envio: toques seguidos no botão não
  /// empilham vários diálogos de confirmação nem disparam vários envios.
  bool _handlingEmergency = false;

  Future<void> _confirmEmergency() async {
    if (_handlingEmergency || _controller.sendingEmergency) return;
    if (_controller.hasActiveEmergency) {
      _showMessage(AppStrings.emergencyAlreadySent);
      return;
    }

    _handlingEmergency = true;
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text(AppStrings.emergencyTitle),
          content: const Text(AppStrings.emergencyMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text(AppStrings.cancel),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.badge,
                minimumSize: const Size(110, 44),
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text(AppStrings.confirm),
            ),
          ],
        ),
      );
      if (confirmed != true) return;

      final result = await _controller.sendEmergency();
      if (!mounted) return;
      _showMessage(
        switch (result) {
          EmergencyResult.sent => AppStrings.emergencySent,
          EmergencyResult.alreadyActive => AppStrings.emergencyAlreadySent,
          EmergencyResult.failed => AppStrings.emergencyFailed,
        },
      );
    } finally {
      _handlingEmergency = false;
    }
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: ListenableBuilder(
          listenable: _controller,
          builder: (context, _) {
            final patient = _controller.patient;
            if (_controller.loading || patient == null) {
              return const Center(child: CircularProgressIndicator());
            }

            final padding = MediaQuery.paddingOf(context);

            return SingleChildScrollView(
              padding: EdgeInsets.only(bottom: padding.bottom + 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Topo: fundo em gradiente + cabeçalho + card do leito
                  Stack(
                    children: [
                      Positioned.fill(
                        bottom: PatientInfoCard.height / 2,
                        child: const HomeHeaderBackground(),
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(20, padding.top + 22, 20, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            HomeHeader(
                              patientName: patient.name,
                              notifications: _controller.unreadNotifications,
                              onNotificationsTap:
                                  _controller.clearNotifications,
                              onLogoutTap: _logout,
                            ),
                            const SizedBox(height: 24),
                            EntranceAnimation(
                              child: PatientInfoCard(patient: patient),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 30),
                        EntranceAnimation(
                          delay: const Duration(milliseconds: 150),
                          child: EmergencyButton(
                            onPressed: _confirmEmergency,
                            busy: _controller.sendingEmergency,
                            sent: _controller.hasActiveEmergency,
                          ),
                        ),
                        const SizedBox(height: 48),
                        _CategoryGrid(onTap: _openCategory),
                        const SizedBox(height: 40),
                        _RequestsSection(controller: _controller),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({required this.onTap});

  final ValueChanged<RequestCategory> onTap;

  @override
  Widget build(BuildContext context) {
    const spacing = 14.0;
    return LayoutBuilder(
      builder: (context, constraints) {
        final itemWidth = (constraints.maxWidth - spacing) / 2;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final category in RequestCategory.values)
              SizedBox(
                width: itemWidth,
                child: EntranceAnimation(
                  delay: Duration(
                    milliseconds: 300 + category.index * 80,
                  ),
                  child: CategoryCard(
                    category: category,
                    onTap: () => onTap(category),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _RequestsSection extends StatelessWidget {
  const _RequestsSection({required this.controller});

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    final latest = controller.requests.take(3).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(AppStrings.myRequests, style: AppTextStyles.section),
            TextButton(
              onPressed: () =>
                  Navigator.pushNamed(context, AppRoutes.requests),
              child: const Row(
                children: [
                  Text(AppStrings.seeAll, style: AppTextStyles.link),
                  Icon(Icons.chevron_right, size: 18, color: AppColors.link),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (latest.isEmpty)
          const Text(AppStrings.noRequests)
        else
          for (final request in latest)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: RequestTile(request: request),
            ),
      ],
    );
  }
}
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/constants/app_strings.dart';

/// Lê o QR code da pulseira e devolve o número de atendimento (6 dígitos)
/// com `Navigator.pop`. Devolve `null` se a pessoa voltar sem ler nada.
class QrScanScreen extends StatefulWidget {
  const QrScanScreen({super.key});

  @override
  State<QrScanScreen> createState() => _QrScanScreenState();
}

class _QrScanScreenState extends State<QrScanScreen> {
  /// Aceita o QR só com o número (ex.: "123456") ou com um texto que o
  /// contenha (ex.: "acolhemed:123456").
  static final _attendancePattern = RegExp(r'(?<!\d)\d{6}(?!\d)');

  final _scanner = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  bool _done = false;
  String? _message;

  @override
  void dispose() {
    _scanner.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_done || !mounted) return;
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue;
      if (raw == null) continue;
      final match = _attendancePattern.firstMatch(raw);
      if (match != null) {
        _done = true;
        HapticFeedback.mediumImpact();
        Navigator.pop(context, match.group(0));
        return;
      }
    }
    setState(() => _message = AppStrings.qrInvalid);
  }

  /// Erro da câmera: só diz "sem acesso" quando a permissão foi mesmo negada;
  /// nos outros casos mostra o código do erro para facilitar o diagnóstico.
  Widget _buildError(MobileScannerException error) {
    final denied = error.errorCode == MobileScannerErrorCode.permissionDenied;
    final detail = error.errorDetails?.message;
    debugPrint('Erro da câmera: ${error.errorCode.name} ${detail ?? ''}');
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.no_photography_outlined,
                color: Colors.white, size: 48),
            const SizedBox(height: 16),
            Text(
              denied ? AppStrings.cameraDenied : AppStrings.cameraError,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 16),
            ),
            const SizedBox(height: 12),
            Text(
              'Código: ${error.errorCode.name}'
              '${detail == null ? '' : ' — $detail'}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(AppStrings.typeNumber),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
        title: const Text(AppStrings.scanQr),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: MobileScanner(
              controller: _scanner,
              onDetect: _onDetect,
              errorBuilder: (context, error, child) => _buildError(error),
            ),
          ),
          // Moldura para mirar no QR code
          Center(
            child: IgnorePointer(
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white, width: 3),
                ),
              ),
            ),
          ),
          Positioned(
            left: 24,
            right: 24,
            bottom: MediaQuery.paddingOf(context).bottom + 40,
            child: Text(
              _message ?? AppStrings.scanQrHint,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
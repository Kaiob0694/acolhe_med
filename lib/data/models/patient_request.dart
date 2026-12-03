import 'request_category.dart';

enum RequestStatus {
  pending('Solicitação enviada'),
  inProgress('Em atendimento'),
  attended('Solicitação atendida');

  final String label;
  const RequestStatus(this.label);
}

class PatientRequest {
  final String id;
  final RequestCategory? category; // null = emergência
  final bool isEmergency;
  final String description;
  final DateTime createdAt;
  final RequestStatus status;

  /// Nome gravado pelo painel da enfermagem quando alguém aceita o pedido
  /// (campo `attendedBy` do Firestore). Pode vir nulo ou até ser um e-mail;
  /// para mostrar ao paciente use [attendantFirstName].
  final String? attendedBy;

  const PatientRequest({
    required this.id,
    required this.description,
    required this.createdAt,
    this.category,
    this.isEmergency = false,
    this.status = RequestStatus.pending,
    this.attendedBy,
  });

  /// Primeiro nome de quem atende, pronto para mostrar ao paciente.
  ///
  /// Nunca devolve e-mail: se a conta da enfermeira ainda não tem nome, o painel
  /// grava o e-mail em `attendedBy`, e isso não deve aparecer para o paciente.
  /// Abreviações como "Enf." ou "Dra." são puladas quando há um nome depois.
  String? get attendantFirstName {
    final raw = attendedBy?.trim();
    if (raw == null || raw.isEmpty || raw.contains('@')) return null;
    final words = raw.split(RegExp(r'\s+'));
    final name = words.firstWhere((w) => !w.endsWith('.'), orElse: () => '');
    return name.isEmpty ? null : name;
  }

  PatientRequest copyWith({RequestStatus? status, String? attendedBy}) =>
      PatientRequest(
        id: id,
        category: category,
        isEmergency: isEmergency,
        description: description,
        createdAt: createdAt,
        status: status ?? this.status,
        attendedBy: attendedBy ?? this.attendedBy,
      );
}

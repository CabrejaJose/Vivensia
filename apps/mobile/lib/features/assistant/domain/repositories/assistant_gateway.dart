import '../entities/assistant_message.dart';

/// Respuesta del asistente (local o remota cuando se conecte IA en servidor).
class AssistantReply {
  const AssistantReply({required this.topic, this.customText});

  final AssistantTopic topic;

  /// Texto libre cuando responda un proveedor de IA remoto; `null` en local.
  final String? customText;
}

/// Contrato del asistente: permite conectar un proveedor de IA en servidor
/// (Edge Function) sin cambiar la app ni incluir claves en el cliente.
abstract interface class AssistantGateway {
  Future<AssistantReply> respond(String prompt);
}

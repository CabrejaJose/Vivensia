enum AssistantTopic {
  cleaning,
  shopping,
  finances,
  calendar,
  kitchen,
  maintenance,
  documents,
  general,
}

enum AssistantRole { user, assistant }

/// Mensaje del asistente. En modo local (sin IA) usa [topic] para que la UI
/// muestre la respuesta localizada y el acceso directo al módulo pertinente.
class AssistantMessage {
  const AssistantMessage({
    required this.id,
    required this.role,
    this.text,
    this.topic,
  });

  final String id;
  final AssistantRole role;
  final String? text;
  final AssistantTopic? topic;
}

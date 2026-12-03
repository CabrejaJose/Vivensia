import '../domain/assistant_rules.dart';
import '../domain/repositories/assistant_gateway.dart';

/// Asistente local determinista: funciona sin conexión ni claves de IA.
class LocalAssistantGateway implements AssistantGateway {
  const LocalAssistantGateway();

  @override
  Future<AssistantReply> respond(String prompt) async =>
      AssistantReply(topic: classifyAssistantQuery(prompt));
}

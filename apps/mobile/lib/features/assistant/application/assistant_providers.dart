import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/ids.dart';
import '../data/local_assistant_gateway.dart';
import '../domain/entities/assistant_message.dart';
import '../domain/repositories/assistant_gateway.dart';

final assistantGatewayProvider = Provider<AssistantGateway>(
  (_) => const LocalAssistantGateway(),
);

class AssistantChatController extends Notifier<List<AssistantMessage>> {
  @override
  List<AssistantMessage> build() => const [];

  Future<void> send(String prompt) async {
    final clean = prompt.trim();
    if (clean.isEmpty) return;
    final userMsg = AssistantMessage(
      id: newUuid(),
      role: AssistantRole.user,
      text: clean,
    );
    state = [...state, userMsg];
    final reply = await ref.read(assistantGatewayProvider).respond(clean);
    final botMsg = AssistantMessage(
      id: newUuid(),
      role: AssistantRole.assistant,
      text: reply.customText,
      topic: reply.topic,
    );
    state = [...state, botMsg];
  }
}

final assistantChatProvider =
    NotifierProvider<AssistantChatController, List<AssistantMessage>>(
      AssistantChatController.new,
    );

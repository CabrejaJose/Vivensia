import 'entities/assistant_message.dart';

/// Clasifica una consulta del hogar en español o inglés sin depender de IA.
AssistantTopic classifyAssistantQuery(String input) {
  final q = input
      .trim()
      .toLowerCase()
      .replaceAll('á', 'a')
      .replaceAll('é', 'e')
      .replaceAll('í', 'i')
      .replaceAll('ó', 'o')
      .replaceAll('ú', 'u');
  if (q.isEmpty) return AssistantTopic.general;

  bool hasAny(List<String> words) => words.any(q.contains);

  if (hasAny(['limpi', 'tarea', 'habitacion', 'clean', 'chore', 'bano'])) {
    return AssistantTopic.cleaning;
  }
  if (hasAny(['compr', 'super', 'lista', 'shop', 'grocer', 'mercado'])) {
    return AssistantTopic.shopping;
  }
  if (hasAny(['gast', 'presupuest', 'dinero', 'saldo', 'financ', 'budget'])) {
    return AssistantTopic.finances;
  }
  if (hasAny(['agenda', 'evento', 'calendario', 'cita', 'calendar', 'event'])) {
    return AssistantTopic.calendar;
  }
  if (hasAny([
    'receta',
    'menu',
    'despensa',
    'cocin',
    'cenar',
    'comer',
    'recipe',
    'pantry',
    'meal',
  ])) {
    return AssistantTopic.kitchen;
  }
  if (hasAny([
    'manten',
    'garantia',
    'revision',
    'filtro',
    'coche',
    'caldera',
    'maint',
    'warrant',
  ])) {
    return AssistantTopic.maintenance;
  }
  if (hasAny([
    'document',
    'contrato',
    'pasaporte',
    'poliza',
    'seguro',
    'factura',
    'passport',
  ])) {
    return AssistantTopic.documents;
  }
  return AssistantTopic.general;
}

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vivensia/app/router/app_router.dart';
import 'package:vivensia/app/router/app_routes.dart';
import 'package:vivensia/features/assistant/domain/assistant_rules.dart';
import 'package:vivensia/features/assistant/domain/entities/assistant_message.dart';
import 'package:vivensia/features/assistant/presentation/screens/assistant_screen.dart';
import 'package:vivensia/features/maintenance/presentation/screens/maintenance_screen.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('classifyAssistantQuery', () {
    test('clasifica consultas en español e inglés sin depender de IA', () {
      expect(
        classifyAssistantQuery('¿Qué toca limpiar hoy?'),
        AssistantTopic.cleaning,
      );
      expect(
        classifyAssistantQuery('Need to buy groceries'),
        AssistantTopic.shopping,
      );
      expect(
        classifyAssistantQuery('Cómo va el presupuesto'),
        AssistantTopic.finances,
      );
      expect(
        classifyAssistantQuery('Garantía de la lavadora'),
        AssistantTopic.maintenance,
      );
      expect(
        classifyAssistantQuery('Dónde guardé el pasaporte'),
        AssistantTopic.documents,
      );
      expect(
        classifyAssistantQuery('Hola'),
        AssistantTopic.general,
      );
    });
  });

  group('Asistente (modo local sin IA)', () {
    testWidgets('responde consultas y abre el módulo sugerido', (tester) async {
      await pumpVivensiaApp(tester, size: const Size(420, 1200));
      containerOf(tester).read(appRouterProvider).go(AppRoutes.assistant);
      await settle(tester);

      expect(find.byType(AssistantScreen), findsOneWidget);
      expect(find.text('Próximamente'), findsNothing);

      await tester.enterText(
        find.byType(TextField).first,
        'Revisar garantía de la caldera',
      );
      await tester.tap(find.byTooltip('Enviar'));
      await settle(tester);

      expect(find.text('Abrir Mantenimiento'), findsOneWidget);
      await tester.tap(find.text('Abrir Mantenimiento'));
      await settle(tester);
      expect(find.byType(MaintenanceScreen), findsOneWidget);
    });
  });
}

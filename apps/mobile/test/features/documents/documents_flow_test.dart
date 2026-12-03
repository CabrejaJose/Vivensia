import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vivensia/app/router/app_router.dart';
import 'package:vivensia/app/router/app_routes.dart';
import 'package:vivensia/features/documents/application/documents_providers.dart';
import 'package:vivensia/features/documents/data/repositories/in_memory_documents_repository.dart';
import 'package:vivensia/features/documents/domain/entities/document_item.dart';
import 'package:vivensia/features/documents/presentation/screens/document_detail_screen.dart';
import 'package:vivensia/features/documents/presentation/screens/documents_screen.dart';

import '../../helpers/pump_app.dart';

const _h = 'demo-household';

Future<InMemoryDocumentsRepository> openDocuments(
  WidgetTester tester,
  String route,
) async {
  final repo = InMemoryDocumentsRepository.demo(clock: () => fixedMorning);
  await pumpVivensiaApp(
    tester,
    size: const Size(420, 1400),
    overrides: [documentsRepositoryProvider.overrideWithValue(repo)],
  );
  containerOf(tester).read(appRouterProvider).go(route);
  await settle(tester);
  return repo;
}

void main() {
  group('Documentos', () {
    testWidgets('lista con avisos, filtro de privados y búsqueda', (
      tester,
    ) async {
      await openDocuments(tester, AppRoutes.documents);
      expect(find.byType(DocumentsScreen), findsOneWidget);
      expect(
        find.text('2 documentos caducados o por caducar'),
        findsOneWidget,
      );
      expect(find.text('Contrato de alquiler'), findsOneWidget);
      expect(find.text('Pasaporte'), findsOneWidget);
      expect(find.text('Próximamente'), findsNothing);

      // Filtrar solo privados.
      await tester.tap(find.text('Privados').first);
      await settle(tester);
      expect(find.text('Pasaporte'), findsOneWidget);
      expect(find.text('Contrato de alquiler'), findsNothing);

      // Volver a Todos y buscar por texto.
      await tester.tap(find.text('Todos'));
      await settle(tester);
      await tester.enterText(find.byType(TextField).first, 'alquiler');
      await settle(tester);
      expect(find.text('Contrato de alquiler'), findsOneWidget);
      expect(find.text('Pasaporte'), findsNothing);
    });

    testWidgets('crear un documento privado y verlo en detalle', (
      tester,
    ) async {
      final repo = await openDocuments(tester, AppRoutes.documents);
      await tester.tap(find.text('Nuevo documento'));
      await settle(tester);
      final fields = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(TextFormField),
      );
      await tester.enterText(fields.at(0), 'Tarjeta sanitaria');
      await tapInScreen<BottomSheet>(tester, 'Solo para mí');
      expect(
        find.text('Los documentos privados solo los ves tú dentro del hogar.'),
        findsOneWidget,
      );
      await tapInScreen<BottomSheet>(tester, 'Guardar');

      expect(find.byType(DocumentDetailScreen), findsOneWidget);
      final created = (await repo.fetchDocuments(_h)).firstWhere(
        (d) => d.title == 'Tarjeta sanitaria',
      );
      expect(created.visibility, DocumentVisibility.private);
    });

    testWidgets('detalle: muestra estado del adjunto y permite eliminar', (
      tester,
    ) async {
      final repo = await openDocuments(
        tester,
        AppRoutes.document('demo-d-lease'),
      );
      expect(find.byType(DocumentDetailScreen), findsOneWidget);
      expect(find.textContaining('305 KB'), findsOneWidget);

      await tester.tap(find.byTooltip('Eliminar documento'));
      await settle(tester);
      await tester.tap(find.text('Eliminar').last);
      await settle(tester);
      expect(
        (await repo.fetchDocuments(_h)).map((d) => d.id),
        isNot(contains('demo-d-lease')),
      );
    });
  });
}

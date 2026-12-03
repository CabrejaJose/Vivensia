import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/household_providers.dart';
import '../household_messages.dart';

/// Hoja para cambiar de hogar activo, crear uno o unirse con un código.
Future<void> showHouseholdSwitcher(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return showVivBottomSheet<void>(
    context,
    title: l10n.switchHousehold,
    builder: (sheetContext) => Consumer(
      builder: (context, ref, _) {
        final households = ref.watch(myHouseholdsProvider).value ?? const [];
        final active = ref.watch(activeHouseholdProvider);
        void go(String route) {
          Navigator.of(sheetContext).pop();
          context.push(route);
        }

        return SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final h in households)
                VivListTile(
                  icon: LucideIcons.house,
                  title: l10n.householdName(h),
                  subtitle: l10n.roleLabel(h.myRole),
                  trailing: h.id == active?.id
                      ? Icon(
                          LucideIcons.check,
                          color: Theme.of(context).colorScheme.primary,
                        )
                      : null,
                  onTap: () async {
                    await ref.read(householdActionsProvider).select(h.id);
                    if (sheetContext.mounted) Navigator.of(sheetContext).pop();
                  },
                ),
              const Divider(),
              VivListTile(
                icon: LucideIcons.users,
                title: l10n.manageHousehold,
                showChevron: true,
                onTap: () => go(AppRoutes.family),
              ),
              VivListTile(
                icon: LucideIcons.housePlus,
                title: l10n.createHouseholdOption,
                showChevron: true,
                onTap: () => go(AppRoutes.householdCreate),
              ),
              VivListTile(
                icon: LucideIcons.ticket,
                title: l10n.joinHouseholdOption,
                showChevron: true,
                onTap: () => go(AppRoutes.householdJoin),
              ),
            ],
          ),
        );
      },
    ),
  );
}

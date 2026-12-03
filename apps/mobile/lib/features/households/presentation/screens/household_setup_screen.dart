import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/application/auth_providers.dart';

/// Primer paso tras el onboarding cuando la cuenta no tiene hogar.
class HouseholdSetupScreen extends ConsumerWidget {
  const HouseholdSetupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final hasAuth = ref.watch(authRepositoryProvider) != null;
    return VivFormLayout(
      title: l10n.householdSetupTitle,
      subtitle: l10n.householdSetupSubtitle,
      children: [
        VivCard(
          onTap: () => context.push(AppRoutes.householdCreate),
          child: VivListTileContent(
            icon: LucideIcons.housePlus,
            title: l10n.createHouseholdOption,
            subtitle: l10n.createHouseholdOptionHint,
          ),
        ),
        const SizedBox(height: VivSpacing.md),
        VivCard(
          onTap: () => context.push(AppRoutes.householdJoin),
          child: VivListTileContent(
            icon: LucideIcons.ticket,
            title: l10n.joinHouseholdOption,
            subtitle: l10n.joinHouseholdOptionHint,
          ),
        ),
        if (hasAuth) ...[
          const SizedBox(height: VivSpacing.xxl),
          VivButton(
            label: l10n.signOut,
            variant: VivButtonVariant.tertiary,
            onPressed: () => ref.read(authActionsProvider).signOut(),
          ),
        ],
      ],
    );
  }
}

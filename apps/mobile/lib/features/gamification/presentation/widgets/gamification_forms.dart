import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/gamification_providers.dart';
import '../../domain/entities/gamification.dart';
import '../../domain/repositories/gamification_repository.dart';
import '../gamification_messages.dart';

/// Registrar puntos por una actividad doméstica (con deshacer en SnackBar).
Future<void> showAddPointsForm(BuildContext context, WidgetRef ref) {
  final l10n = AppLocalizations.of(context);
  final formKey = GlobalKey<FormState>();
  final points = TextEditingController(text: '15');
  final note = TextEditingController();
  var source = ActivitySource.cleaning;
  final digits = [FilteringTextInputFormatter.digitsOnly];

  return showVivBottomSheet<void>(
    context,
    title: l10n.addPoints,
    builder: (sheet) => StatefulBuilder(
      builder: (context, setState) => SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: VivSpacing.lg,
            children: [
              VivSectionHeader(title: l10n.pointsSourceLabel),
              VivChoiceChips<ActivitySource>(
                selected: source,
                onSelected: (v) => setState(() => source = v),
                options: [
                  for (final s in ActivitySource.values)
                    VivOption(
                      value: s,
                      label: l10n.activitySource(s),
                      icon: activitySourceIcon(s),
                    ),
                ],
              ),
              VivTextField(
                label: l10n.pointsAmountLabel,
                controller: points,
                prefixIcon: LucideIcons.award,
                keyboardType: TextInputType.number,
                inputFormatters: digits,
                validator: (v) {
                  final n = int.tryParse((v ?? '').trim());
                  return n == null || n < 1 || n > 500
                      ? l10n.pointsAmountError
                      : null;
                },
              ),
              VivTextField(
                label: l10n.pointsNoteLabel,
                controller: note,
                maxLines: 2,
              ),
              VivButton(
                label: l10n.save,
                expand: true,
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;
                  final messenger = ScaffoldMessenger.of(context);
                  final navigator = Navigator.of(sheet);
                  try {
                    final id = await ref
                        .read(gamificationActionsProvider)
                        .addPoints(
                          source: source,
                          points: int.parse(points.text.trim()),
                          note: note.text,
                        );
                    navigator.pop();
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text(l10n.pointsAdded),
                        action: SnackBarAction(
                          label: l10n.undo,
                          onPressed: () => ref
                              .read(gamificationActionsProvider)
                              .deletePoint(id),
                        ),
                      ),
                    );
                  } on GamificationFailure {
                    navigator.pop();
                    if (context.mounted) showGamificationError(context);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Personalizar el nombre y la meta semanal de la planta del hogar.
Future<void> showEditCompanionForm(
  BuildContext context,
  WidgetRef ref, {
  required HouseholdCompanion companion,
}) {
  final l10n = AppLocalizations.of(context);
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController(text: companion.name);
  final goal = TextEditingController(text: '${companion.weeklyGoal}');
  final digits = [FilteringTextInputFormatter.digitsOnly];

  return showVivBottomSheet<void>(
    context,
    title: l10n.editCompanion,
    builder: (sheet) => SingleChildScrollView(
      child: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: VivSpacing.lg,
          children: [
            VivTextField(
              label: l10n.companionNameLabel,
              controller: name,
              prefixIcon: LucideIcons.sprout,
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? l10n.errorNameRequired2 : null,
            ),
            VivTextField(
              label: l10n.companionGoalLabel,
              controller: goal,
              prefixIcon: LucideIcons.target,
              keyboardType: TextInputType.number,
              inputFormatters: digits,
              validator: (v) {
                final n = int.tryParse((v ?? '').trim());
                return n == null || n < 20 || n > 5000
                    ? l10n.companionGoalError
                    : null;
              },
            ),
            VivButton(
              label: l10n.save,
              expand: true,
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                final navigator = Navigator.of(sheet);
                try {
                  await ref
                      .read(gamificationActionsProvider)
                      .updateCompanion(
                        name: name.text,
                        weeklyGoal: int.parse(goal.text.trim()),
                      );
                  navigator.pop();
                } on GamificationFailure {
                  navigator.pop();
                  if (context.mounted) showGamificationError(context);
                }
              },
            ),
          ],
        ),
      ),
    ),
  );
}

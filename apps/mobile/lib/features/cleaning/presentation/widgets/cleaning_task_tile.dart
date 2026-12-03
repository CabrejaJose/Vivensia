import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/cleaning_status.dart';
import '../../domain/entities/cleaning.dart';
import '../cleaning_messages.dart';

/// Fila de tarea: botón para completarla, nombre, habitación, responsable,
/// frecuencia y estado.
class CleaningTaskTile extends StatelessWidget {
  const CleaningTaskTile({
    required this.task,
    required this.state,
    required this.assigneeName,
    required this.onComplete,
    required this.onTap,
    super.key,
    this.roomName,
  });

  final CleaningTask task;
  final CleaningState state;
  final String? roomName;
  final String assigneeName;
  final VoidCallback onComplete;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final viv = context.vivColors;
    final details = [
      ?roomName,
      l10n.frequency(task.frequencyDays),
      assigneeName,
    ].join(' · ');
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: VivSpacing.sm,
          vertical: VivSpacing.xs,
        ),
        child: Row(
          children: [
            IconButton(
              tooltip: l10n.completeTask,
              onPressed: onComplete,
              icon: Icon(
                LucideIcons.circle,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: VivSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(task.name, style: text.bodyLarge),
                    Text(
                      details,
                      style: text.bodySmall?.copyWith(color: viv.textSecondary),
                    ),
                    const SizedBox(height: VivSpacing.xs),
                    VivBadge(
                      label: l10n.level(state.level),
                      tone: levelTone(state.level),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: VivSpacing.sm),
          ],
        ),
      ),
    );
  }
}

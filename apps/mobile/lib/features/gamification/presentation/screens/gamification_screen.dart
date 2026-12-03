import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/clock.dart';
import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../households/application/household_providers.dart';
import '../../../profile/application/profile_providers.dart';
import '../../application/gamification_providers.dart';
import '../../domain/entities/gamification.dart';
import '../../domain/gamification_rules.dart';
import '../../domain/repositories/gamification_repository.dart';
import '../gamification_messages.dart';
import '../widgets/gamification_forms.dart';

/// Carga doméstica, planta colaborativa del hogar y logros.
class GamificationScreen extends ConsumerWidget {
  const GamificationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final pointsAsync = ref.watch(activityPointsProvider);
    final companion = ref.watch(householdCompanionProvider).value;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.gamificationTitle)),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: () => showAddPointsForm(context, ref),
        icon: const Icon(LucideIcons.plus),
        label: Text(l10n.addPoints),
      ),
      body: SafeArea(
        child: switch (pointsAsync) {
          AsyncData(:final value) => _GamificationBody(
            points: value,
            companion:
                companion ??
                HouseholdCompanion(
                  householdId:
                      ref.watch(activeHouseholdProvider)?.id ?? 'demo',
                ),
          ),
          AsyncError() => VivErrorState(
            title: l10n.errorGenericTitle,
            message: l10n.errorGenericMessage,
            retryLabel: l10n.retry,
            onRetry: () => ref.invalidate(activityPointsProvider),
          ),
          _ => VivLoadingState(label: l10n.loading),
        },
      ),
    );
  }
}

class _GamificationBody extends ConsumerWidget {
  const _GamificationBody({required this.points, required this.companion});

  final List<ActivityPoint> points;
  final HouseholdCompanion companion;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final viv = context.vivColors;
    final now = ref.watch(clockProvider)();
    final today = DateTime(now.year, now.month, now.day);
    final members = ref.watch(activeMembersProvider);
    final myId = ref.watch(householdRepositoryProvider).currentUserId;
    final myName = ref.watch(myProfileProvider).value?.displayName;

    String memberName(String userId) {
      for (final m in members) {
        if (m.userId == userId) {
          return m.displayName ??
              (userId == myId ? (myName ?? l10n.memberYou) : l10n.memberNoName);
        }
      }
      return userId == myId ? (myName ?? l10n.memberYou) : l10n.memberNoName;
    }

    final weekly = weeklyPointsOf(points, today);
    final stage = companionStageOf(weekly, companion.weeklyGoal);
    final progress = companionProgressOf(weekly, companion.weeklyGoal);
    final streak = streakDaysOf(points, today);
    final unlocked = unlockedAchievementsOf(points, today);
    final loads = householdLoadOf(points, members.map((m) => m.userId));

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: VivSize.maxContentWidth),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            VivSpacing.screenGutter,
            VivSpacing.sm,
            VivSpacing.screenGutter,
            96,
          ),
          children: [
            VivSectionHeader(title: l10n.companionSection),
            const SizedBox(height: VivSpacing.sm),
            VivCard(
              tone: VivCardTone.tonal,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: VivSpacing.md,
                children: [
                  Row(
                    children: [
                      Icon(
                        companionStageIcon(stage),
                        size: 32,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: VivSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: VivSpacing.xs,
                          children: [
                            Text(companion.name, style: text.titleLarge),
                            Wrap(
                              spacing: VivSpacing.xs,
                              runSpacing: VivSpacing.xs,
                              children: [
                                VivBadge(
                                  label: l10n.companionStage(stage),
                                  tone: companionStageTone(stage),
                                ),
                                VivBadge(
                                  label: l10n.streakDays(streak),
                                  icon: LucideIcons.flame,
                                  tone: streak > 0
                                      ? VivBadgeTone.warning
                                      : VivBadgeTone.neutral,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.editCompanion,
                        icon: const Icon(LucideIcons.pencil),
                        onPressed: () => showEditCompanionForm(
                          context,
                          ref,
                          companion: companion,
                        ),
                      ),
                    ],
                  ),
                  VivProgressBar(
                    value: progress,
                    label: l10n.companionWeeklyProgress(
                      weekly,
                      companion.weeklyGoal,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: VivSpacing.xl),
            VivSectionHeader(title: l10n.householdLoadSection),
            const SizedBox(height: VivSpacing.sm),
            VivCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: VivSpacing.md,
                children: [
                  for (final load in loads)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: VivSpacing.xs,
                      children: [
                        Row(
                          children: [
                            VivAvatar(name: memberName(load.userId)),
                            const SizedBox(width: VivSpacing.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    memberName(load.userId),
                                    style: text.bodyLarge,
                                  ),
                                  Text(
                                    l10n.householdLoadPoints(
                                      load.points,
                                      (load.share * 100).round(),
                                    ),
                                    style: text.labelMedium?.copyWith(
                                      color: viv.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        VivProgressBar(value: load.share),
                      ],
                    ),
                ],
              ),
            ),
            const SizedBox(height: VivSpacing.xl),
            VivSectionHeader(title: l10n.achievementsSection),
            const SizedBox(height: VivSpacing.sm),
            VivCard(
              child: Wrap(
                spacing: VivSpacing.sm,
                runSpacing: VivSpacing.sm,
                children: [
                  for (final ach in AchievementId.values)
                    VivBadge(
                      label: l10n.achievementLabel(ach),
                      icon: unlocked.contains(ach)
                          ? LucideIcons.award
                          : LucideIcons.lock,
                      tone: unlocked.contains(ach)
                          ? VivBadgeTone.success
                          : VivBadgeTone.neutral,
                    ),
                ],
              ),
            ),
            const SizedBox(height: VivSpacing.xl),
            VivSectionHeader(title: l10n.recentActivitySection),
            const SizedBox(height: VivSpacing.sm),
            if (points.isEmpty)
              VivCard(
                child: Text(
                  l10n.recentActivityEmpty,
                  style: text.bodyMedium?.copyWith(color: viv.textSecondary),
                ),
              )
            else
              VivCard(
                padding: const EdgeInsets.symmetric(vertical: VivSpacing.xs),
                child: Column(
                  children: [
                    for (final entry in points.take(15))
                      Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          VivSpacing.lg,
                          VivSpacing.sm,
                          VivSpacing.xs,
                          VivSpacing.sm,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              activitySourceIcon(entry.source),
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(width: VivSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: VivSpacing.xs / 2,
                                children: [
                                  Text(
                                    entry.note ??
                                        l10n.activitySource(entry.source),
                                    style: text.bodyLarge,
                                  ),
                                  Text(
                                    '${memberName(entry.userId)} · ${l10n.activityDate(entry.earnedOn)}',
                                    style: text.bodySmall?.copyWith(
                                      color: viv.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              l10n.pointsValue(entry.points),
                              style: text.labelLarge?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                            IconButton(
                              tooltip: l10n.deleteActivityPoint,
                              icon: const Icon(LucideIcons.trash2),
                              onPressed: () async {
                                try {
                                  await ref
                                      .read(gamificationActionsProvider)
                                      .deletePoint(entry.id);
                                } on GamificationFailure {
                                  if (context.mounted) {
                                    showGamificationError(context);
                                  }
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

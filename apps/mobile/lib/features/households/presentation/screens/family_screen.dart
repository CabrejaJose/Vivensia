import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../profile/application/profile_providers.dart';
import '../../application/household_providers.dart';
import '../../domain/entities/household.dart';
import '../../domain/household_validators.dart';
import '../../domain/repositories/household_repository.dart';
import '../household_messages.dart';
import '../widgets/household_fields.dart';

/// "Mi familia": datos del hogar activo, integrantes, roles e invitaciones.
class FamilyScreen extends ConsumerWidget {
  const FamilyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final household = ref.watch(activeHouseholdProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.moduleFamily)),
      body: SafeArea(
        child: household == null
            ? VivLoadingState(label: l10n.loading)
            : _FamilyContent(household: household),
      ),
    );
  }
}

class _FamilyContent extends ConsumerWidget {
  const _FamilyContent({required this.household});

  final Household household;

  Future<void> _run(
    BuildContext context,
    Future<void> Function() action, {
    String? success,
  }) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await action();
      if (success != null) {
        messenger.showSnackBar(SnackBar(content: Text(success)));
      }
    } on HouseholdFailure catch (f) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.householdFailure(f))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final members = ref.watch(householdMembersProvider(household.id));
    final invitations = household.myRole.canManage
        ? ref.watch(householdInvitationsProvider(household.id)).value ??
              const <HouseholdInvitation>[]
        : const <HouseholdInvitation>[];
    final actions = ref.read(householdActionsProvider);
    final myId = ref.watch(householdRepositoryProvider).currentUserId;
    final myName = ref.watch(myProfileProvider).value?.displayName;

    Widget section(String title, Widget child) => Padding(
      padding: const EdgeInsets.only(top: VivSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          VivSectionHeader(title: title),
          const SizedBox(height: VivSpacing.sm),
          child,
        ],
      ),
    );

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: VivSize.maxContentWidth),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            VivSpacing.screenGutter,
            0,
            VivSpacing.screenGutter,
            VivSpacing.xxl,
          ),
          children: [
            section(
              l10n.householdDetailsSection,
              VivCard(
                tone: VivCardTone.tonal,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.householdName(household),
                            style: text.titleLarge?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(height: VivSpacing.xs),
                          Wrap(
                            spacing: VivSpacing.sm,
                            runSpacing: VivSpacing.xs,
                            children: [
                              VivBadge(
                                label: household.currencyCode,
                                icon: LucideIcons.coins,
                              ),
                              VivBadge(
                                label: household.timeZone.replaceAll('_', ' '),
                                icon: LucideIcons.globe,
                              ),
                              VivBadge(
                                label: l10n.roleLabel(household.myRole),
                                icon: household.myRole == HouseholdRole.owner
                                    ? LucideIcons.crown
                                    : LucideIcons.user,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (household.myRole.canManage)
                      IconButton(
                        tooltip: l10n.editHousehold,
                        icon: const Icon(LucideIcons.pencil),
                        onPressed: () => _editHousehold(context, ref),
                      ),
                  ],
                ),
              ),
            ),
            section(l10n.membersSection, switch (members) {
              AsyncData(:final value) => VivCard(
                padding: const EdgeInsets.symmetric(vertical: VivSpacing.sm),
                child: Column(
                  children: [
                    for (final m in value)
                      _MemberTile(
                        member: m,
                        isMe: m.userId == myId,
                        name:
                            m.displayName ??
                            (m.userId == myId
                                ? (myName ?? l10n.memberYou)
                                : l10n.memberNoName),
                        onTap: _canActOn(m, myId)
                            ? () => _memberActions(context, ref, m, myId)
                            : null,
                      ),
                  ],
                ),
              ),
              AsyncError() => VivErrorState(
                title: l10n.errorGenericTitle,
                retryLabel: l10n.retry,
                onRetry: () =>
                    ref.invalidate(householdMembersProvider(household.id)),
              ),
              _ => const VivSkeletonListTile(),
            }),
            if (household.myRole.canManage) ...[
              const SizedBox(height: VivSpacing.md),
              VivButton(
                label: l10n.inviteMember,
                icon: LucideIcons.userPlus,
                variant: VivButtonVariant.secondary,
                expand: true,
                onPressed: () => _invite(context, ref),
              ),
            ],
            if (invitations.isNotEmpty)
              section(
                l10n.invitationsSection,
                VivCard(
                  padding: const EdgeInsets.symmetric(vertical: VivSpacing.sm),
                  child: Column(
                    children: [
                      for (final inv in invitations)
                        VivListTile(
                          icon: LucideIcons.ticket,
                          title: inv.code,
                          subtitle:
                              '${l10n.roleLabel(inv.role)} · ${l10n.invitationExpires(l10n.shortDate(inv.expiresAt))}',
                          trailing: TextButton(
                            onPressed: () => _run(
                              context,
                              () => actions.revokeInvitation(
                                household.id,
                                inv.id,
                              ),
                            ),
                            child: Text(l10n.revokeInvitation),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            section(
              l10n.dangerZone,
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: VivSpacing.md,
                children: [
                  VivButton(
                    label: l10n.leaveHousehold,
                    icon: LucideIcons.logOut,
                    variant: VivButtonVariant.secondary,
                    expand: true,
                    onPressed: () async {
                      final ok = await showVivConfirmDialog(
                        context,
                        title: l10n.leaveHouseholdConfirmTitle,
                        message: l10n.leaveHouseholdConfirmMessage,
                        confirmLabel: l10n.leave,
                        cancelLabel: l10n.cancel,
                        destructive: true,
                      );
                      if (ok && context.mounted) {
                        await _run(context, () => actions.leave(household.id));
                      }
                    },
                  ),
                  if (household.myRole == HouseholdRole.owner)
                    VivButton(
                      label: l10n.deleteHousehold,
                      icon: LucideIcons.trash2,
                      variant: VivButtonVariant.destructive,
                      expand: true,
                      onPressed: () async {
                        final ok = await showVivConfirmDialog(
                          context,
                          title: l10n.deleteHouseholdConfirmTitle,
                          message: l10n.deleteHouseholdConfirmMessage,
                          confirmLabel: l10n.delete,
                          cancelLabel: l10n.cancel,
                          destructive: true,
                        );
                        if (ok && context.mounted) {
                          await _run(
                            context,
                            () => actions.delete(household.id),
                          );
                        }
                      },
                    ),
                ],
              ),
            ),
            const SizedBox(height: VivSpacing.xl),
            VivCard(
              padding: const EdgeInsets.symmetric(vertical: VivSpacing.xs),
              child: VivListTile(
                icon: LucideIcons.sprout,
                title: l10n.gamificationTitle,
                subtitle: l10n.gamificationFamilySubtitle,
                showChevron: true,
                onTap: () => context.push(AppRoutes.familyProgress),
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _canActOn(HouseholdMember m, String? myId) => switch (household.myRole) {
    HouseholdRole.owner => true,
    HouseholdRole.admin => m.role == HouseholdRole.member && m.userId != myId,
    HouseholdRole.member => false,
  };

  Future<void> _memberActions(
    BuildContext context,
    WidgetRef ref,
    HouseholdMember m,
    String? myId,
  ) async {
    final l10n = AppLocalizations.of(context);
    final actions = ref.read(householdActionsProvider);
    final isOwner = household.myRole == HouseholdRole.owner;
    final name = m.displayName ?? l10n.memberNoName;
    await showVivBottomSheet<void>(
      context,
      title: name,
      builder: (sheet) {
        Future<void> pick(Future<void> Function() action) async {
          Navigator.of(sheet).pop();
          await _run(context, action);
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isOwner) ...[
              for (final role in HouseholdRole.values)
                if (role != m.role)
                  VivListTile(
                    icon: switch (role) {
                      HouseholdRole.owner => LucideIcons.crown,
                      HouseholdRole.admin => LucideIcons.shieldCheck,
                      HouseholdRole.member => LucideIcons.user,
                    },
                    title: switch (role) {
                      HouseholdRole.owner => l10n.makeOwner,
                      HouseholdRole.admin => l10n.makeAdmin,
                      HouseholdRole.member => l10n.makeMember,
                    },
                    onTap: () => pick(
                      () => actions.changeRole(household.id, m.userId, role),
                    ),
                  ),
            ],
            if (m.userId != myId)
              VivListTile(
                icon: LucideIcons.userMinus,
                title: l10n.removeFromHousehold,
                onTap: () async {
                  Navigator.of(sheet).pop();
                  final ok = await showVivConfirmDialog(
                    context,
                    title: l10n.removeMemberConfirmTitle(name),
                    message: l10n.removeMemberConfirmMessage,
                    confirmLabel: l10n.remove,
                    cancelLabel: l10n.cancel,
                    destructive: true,
                  );
                  if (ok && context.mounted) {
                    await _run(
                      context,
                      () => actions.removeMember(household.id, m.userId),
                    );
                  }
                },
              ),
          ],
        );
      },
    );
  }

  Future<void> _invite(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final canInviteAdmins = household.myRole == HouseholdRole.owner;
    var role = HouseholdRole.member;
    HouseholdInvitation? created;
    HouseholdFailure? failure;

    await showVivBottomSheet<void>(
      context,
      title: l10n.inviteMember,
      builder: (sheet) => StatefulBuilder(
        builder: (context, setState) {
          if (created != null) {
            final inv = created!;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.invitationCreatedTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: VivSpacing.md),
                SelectableText(
                  inv.code,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.displaySmall
                      ?.copyWith(letterSpacing: 4),
                ),
                const SizedBox(height: VivSpacing.md),
                Text(
                  l10n.invitationCreatedMessage(
                    l10n.roleLabel(inv.role),
                    l10n.shortDate(inv.expiresAt),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: VivSpacing.xl),
                VivButton(
                  label: l10n.copyCode,
                  icon: LucideIcons.copy,
                  expand: true,
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: inv.code));
                    if (context.mounted) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(l10n.codeCopied)));
                    }
                  },
                ),
                const SizedBox(height: VivSpacing.sm),
                VivButton(
                  label: l10n.done,
                  variant: VivButtonVariant.tertiary,
                  expand: true,
                  onPressed: () => Navigator.of(sheet).pop(),
                ),
              ],
            );
          }
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (canInviteAdmins) ...[
                VivSectionHeader(title: l10n.inviteAsLabel),
                const SizedBox(height: VivSpacing.sm),
                VivSegmentedControl<HouseholdRole>(
                  selected: role,
                  onChanged: (v) => setState(() => role = v),
                  options: [
                    VivOption(
                      value: HouseholdRole.member,
                      label: l10n.roleMember,
                    ),
                    VivOption(
                      value: HouseholdRole.admin,
                      label: l10n.roleAdmin,
                    ),
                  ],
                ),
                const SizedBox(height: VivSpacing.lg),
              ],
              if (failure != null) ...[
                VivNotice(
                  message: l10n.householdFailure(failure!),
                  tone: VivNoticeTone.error,
                ),
                const SizedBox(height: VivSpacing.lg),
              ],
              VivButton(
                label: l10n.inviteMember,
                icon: LucideIcons.ticket,
                expand: true,
                onPressed: () async {
                  try {
                    final inv = await ref
                        .read(householdActionsProvider)
                        .invite(household.id, role: role);
                    setState(() => created = inv);
                  } on HouseholdFailure catch (f) {
                    setState(() => failure = f);
                  }
                },
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _editHousehold(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final formKey = GlobalKey<FormState>();
    final name = TextEditingController(text: household.name);
    var currency = household.currencyCode;
    var timeZone = household.timeZone;

    await showVivBottomSheet<void>(
      context,
      title: l10n.editHousehold,
      builder: (sheet) => StatefulBuilder(
        builder: (context, setState) => SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: VivSpacing.lg,
              children: [
                VivTextField(
                  label: l10n.householdNameLabel,
                  controller: name,
                  prefixIcon: LucideIcons.house,
                  validator: (v) =>
                      l10n.householdNameError(validateHouseholdName(v ?? '')),
                ),
                CurrencyField(
                  value: currency,
                  onChanged: (v) => setState(() => currency = v),
                ),
                TimeZoneField(
                  value: timeZone,
                  onChanged: (v) => setState(() => timeZone = v),
                ),
                VivButton(
                  label: l10n.saveChanges,
                  expand: true,
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;
                    Navigator.of(sheet).pop();
                    await _run(
                      context,
                      () => ref
                          .read(householdActionsProvider)
                          .update(
                            household.id,
                            name: name.text,
                            currencyCode: currency,
                            timeZone: timeZone,
                          ),
                      success: l10n.householdSaved,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
    name.dispose();
  }
}

class _MemberTile extends StatelessWidget {
  const _MemberTile({
    required this.member,
    required this.isMe,
    required this.name,
    this.onTap,
  });

  final HouseholdMember member;
  final bool isMe;
  final String name;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListTile(
      onTap: onTap,
      leading: VivAvatar(name: name),
      title: Text(
        isMe && name != l10n.memberYou ? '$name ${l10n.youSuffix}' : name,
      ),
      subtitle: Text(l10n.roleLabel(member.role)),
      trailing: onTap == null
          ? null
          : Icon(
              LucideIcons.ellipsisVertical,
              color: context.vivColors.textSecondary,
            ),
    );
  }
}

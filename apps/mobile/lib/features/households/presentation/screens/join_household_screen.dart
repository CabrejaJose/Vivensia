import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/household_providers.dart';
import '../../domain/household_validators.dart';
import '../../domain/repositories/household_repository.dart';
import '../household_messages.dart';

class JoinHouseholdScreen extends ConsumerStatefulWidget {
  const JoinHouseholdScreen({super.key});

  @override
  ConsumerState<JoinHouseholdScreen> createState() =>
      _JoinHouseholdScreenState();
}

class _JoinHouseholdScreenState extends ConsumerState<JoinHouseholdScreen> {
  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();
  bool _saving = false;
  HouseholdFailure? _failure;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _failure = null;
    });
    try {
      await ref.read(householdActionsProvider).join(_code.text);
      if (mounted) context.go(AppRoutes.home);
    } on HouseholdFailure catch (f) {
      if (mounted) setState(() => _failure = f);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return VivFormLayout(
      title: l10n.joinHouseholdTitle,
      subtitle: l10n.joinHouseholdSubtitle,
      children: [
        Form(
          key: _formKey,
          child: VivTextField(
            label: l10n.invitationCodeLabel,
            hint: 'ABCD2345',
            controller: _code,
            prefixIcon: LucideIcons.ticket,
            textInputAction: TextInputAction.done,
            enabled: !_saving,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9\s-]')),
              LengthLimitingTextInputFormatter(12),
            ],
            onSubmitted: (_) => _submit(),
            validator: (v) => isValidInvitationCode(v ?? '')
                ? null
                : l10n.errorInvitationCodeFormat,
          ),
        ),
        if (_failure != null) ...[
          const SizedBox(height: VivSpacing.lg),
          VivNotice(
            message: l10n.householdFailure(_failure!),
            tone: VivNoticeTone.error,
          ),
        ],
        const SizedBox(height: VivSpacing.xl),
        VivButton(
          label: _saving ? l10n.joining : l10n.joinHouseholdAction,
          isLoading: _saving,
          expand: true,
          onPressed: _submit,
        ),
      ],
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/utils/device_defaults.dart';
import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/household_providers.dart';
import '../../domain/household_validators.dart';
import '../../domain/repositories/household_repository.dart';
import '../household_messages.dart';
import '../widgets/household_fields.dart';

class CreateHouseholdScreen extends ConsumerStatefulWidget {
  const CreateHouseholdScreen({super.key});

  @override
  ConsumerState<CreateHouseholdScreen> createState() =>
      _CreateHouseholdScreenState();
}

class _CreateHouseholdScreenState extends ConsumerState<CreateHouseholdScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  late String _currency = ref.read(deviceDefaultsProvider).currencyCode;
  late String _timeZone = ref.read(deviceDefaultsProvider).timeZone;
  bool _saving = false;
  HouseholdFailure? _failure;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _failure = null;
    });
    try {
      await ref
          .read(householdActionsProvider)
          .create(
            name: _name.text,
            currencyCode: _currency,
            timeZone: _timeZone,
          );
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
      title: l10n.createHouseholdTitle,
      subtitle: l10n.createHouseholdSubtitle,
      children: [
        Form(
          key: _formKey,
          child: VivTextField(
            label: l10n.householdNameLabel,
            hint: l10n.householdNameHint,
            controller: _name,
            prefixIcon: LucideIcons.house,
            textInputAction: TextInputAction.done,
            enabled: !_saving,
            validator: (v) =>
                l10n.householdNameError(validateHouseholdName(v ?? '')),
          ),
        ),
        const SizedBox(height: VivSpacing.lg),
        CurrencyField(
          value: _currency,
          enabled: !_saving,
          onChanged: (v) => setState(() => _currency = v),
        ),
        const SizedBox(height: VivSpacing.lg),
        TimeZoneField(
          value: _timeZone,
          enabled: !_saving,
          onChanged: (v) => setState(() => _timeZone = v),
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
          label: _saving ? l10n.creatingHousehold : l10n.createHouseholdAction,
          isLoading: _saving,
          expand: true,
          onPressed: _submit,
        ),
      ],
    );
  }
}

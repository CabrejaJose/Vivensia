import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/household_validators.dart';

/// Selector de moneda (ISO 4217) con sugerencias.
class CurrencyField extends StatelessWidget {
  const CurrencyField({
    required this.value,
    required this.onChanged,
    super.key,
    this.enabled = true,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final options = {value, ...suggestedCurrencies}.toList();
    return DropdownMenu<String>(
      initialSelection: value,
      enabled: enabled,
      expandedInsets: EdgeInsets.zero,
      label: Text(l10n.currencyLabel),
      leadingIcon: const Icon(LucideIcons.coins),
      trailingIcon: const Icon(LucideIcons.chevronDown),
      selectedTrailingIcon: const Icon(LucideIcons.chevronUp),
      onSelected: (v) {
        if (v != null) onChanged(v);
      },
      dropdownMenuEntries: [
        for (final code in options) DropdownMenuEntry(value: code, label: code),
      ],
    );
  }
}

/// Selector de zona horaria (IANA) con filtro de texto.
class TimeZoneField extends StatelessWidget {
  const TimeZoneField({
    required this.value,
    required this.onChanged,
    super.key,
    this.enabled = true,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final options = {value, ...suggestedTimeZones}.toList();
    return DropdownMenu<String>(
      initialSelection: value,
      enabled: enabled,
      enableFilter: true,
      requestFocusOnTap: true,
      expandedInsets: EdgeInsets.zero,
      menuHeight: 320,
      label: Text(l10n.timeZoneLabel),
      leadingIcon: const Icon(LucideIcons.globe),
      trailingIcon: const Icon(LucideIcons.chevronDown),
      selectedTrailingIcon: const Icon(LucideIcons.chevronUp),
      onSelected: (v) {
        if (v != null) onChanged(v);
      },
      dropdownMenuEntries: [
        for (final tz in options)
          DropdownMenuEntry(value: tz, label: tz.replaceAll('_', ' ')),
      ],
    );
  }
}

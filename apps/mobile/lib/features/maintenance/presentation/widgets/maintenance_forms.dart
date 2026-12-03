import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/clock.dart';
import '../../../../core/utils/money.dart';
import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/maintenance_providers.dart';
import '../../domain/entities/maintenance.dart';
import '../../domain/repositories/maintenance_repository.dart';
import '../maintenance_messages.dart';

/// Crear o editar un equipo del hogar. Devuelve el id guardado.
Future<String?> showAssetForm(
  BuildContext context,
  WidgetRef ref, {
  HomeAsset? asset,
}) {
  final l10n = AppLocalizations.of(context);
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController(text: asset?.name);
  final brand = TextEditingController(text: asset?.brand);
  final model = TextEditingController(text: asset?.model);
  final notes = TextEditingController(text: asset?.notes);
  var category = asset?.category ?? AssetCategory.appliance;
  var purchasedOn = asset?.purchasedOn;
  var warrantyUntil = asset?.warrantyUntil;
  String? dateError;

  return showVivBottomSheet<String>(
    context,
    title: asset == null ? l10n.addAsset : l10n.editAsset,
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
                label: l10n.assetNameLabel,
                controller: name,
                prefixIcon: LucideIcons.wrench,
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? l10n.errorNameRequired2 : null,
              ),
              VivSectionHeader(title: l10n.assetCategoryLabel),
              VivChoiceChips<AssetCategory>(
                selected: category,
                onSelected: (v) => setState(() => category = v),
                options: [
                  for (final c in AssetCategory.values)
                    VivOption(
                      value: c,
                      label: l10n.assetCategory(c),
                      icon: assetCategoryIcon(c),
                    ),
                ],
              ),
              VivTextField(label: l10n.assetBrandLabel, controller: brand),
              VivTextField(label: l10n.assetModelLabel, controller: model),
              VivListTile(
                icon: LucideIcons.calendarDays,
                title: l10n.assetPurchasedLabel,
                subtitle: purchasedOn == null
                    ? l10n.noExpiry
                    : l10n.maintenanceDate(purchasedOn!),
                showChevron: true,
                onTap: () async {
                  final now = ref.read(clockProvider)();
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: purchasedOn ?? now,
                    firstDate: DateTime(1970),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) {
                    setState(() {
                      purchasedOn = picked;
                      dateError = null;
                    });
                  }
                },
              ),
              if (purchasedOn != null)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton(
                    onPressed: () => setState(() {
                      purchasedOn = null;
                      dateError = null;
                    }),
                    child: Text(l10n.clearDate),
                  ),
                ),
              VivListTile(
                icon: LucideIcons.shieldCheck,
                title: l10n.assetWarrantyLabel,
                subtitle: warrantyUntil == null
                    ? l10n.noExpiry
                    : l10n.maintenanceDate(warrantyUntil!),
                showChevron: true,
                onTap: () async {
                  final now = ref.read(clockProvider)();
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: warrantyUntil ?? purchasedOn ?? now,
                    firstDate: DateTime(1970),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) {
                    setState(() {
                      warrantyUntil = picked;
                      dateError = null;
                    });
                  }
                },
              ),
              if (warrantyUntil != null)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton(
                    onPressed: () => setState(() {
                      warrantyUntil = null;
                      dateError = null;
                    }),
                    child: Text(l10n.clearDate),
                  ),
                ),
              if (dateError != null)
                VivNotice(message: dateError!, tone: VivNoticeTone.error),
              VivTextField(
                label: l10n.maintenanceNotesLabel,
                controller: notes,
                maxLines: 2,
              ),
              VivButton(
                label: l10n.save,
                expand: true,
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;
                  if (purchasedOn != null &&
                      warrantyUntil != null &&
                      warrantyUntil!.isBefore(purchasedOn!)) {
                    setState(() => dateError = l10n.assetWarrantyDateError);
                    return;
                  }
                  final navigator = Navigator.of(sheet);
                  try {
                    final id = await ref
                        .read(maintenanceActionsProvider)
                        .saveAsset(
                          id: asset?.id,
                          name: name.text,
                          category: category,
                          brand: brand.text,
                          model: model.text,
                          purchasedOn: purchasedOn,
                          warrantyUntil: warrantyUntil,
                          notes: notes.text,
                        );
                    navigator.pop(id);
                  } on MaintenanceFailure {
                    navigator.pop();
                    if (context.mounted) showMaintenanceError(context);
                  }
                },
              ),
              if (asset != null)
                VivButton(
                  label: l10n.deleteAsset,
                  variant: VivButtonVariant.destructive,
                  expand: true,
                  onPressed: () async {
                    final confirm = await showVivConfirmDialog(
                      context,
                      title: l10n.deleteAssetConfirm(asset.name),
                      message: l10n.deleteAssetMessage,
                      confirmLabel: l10n.delete,
                      cancelLabel: l10n.cancel,
                      destructive: true,
                    );
                    if (!confirm || !sheet.mounted) return;
                    Navigator.of(sheet).pop();
                    try {
                      await ref
                          .read(maintenanceActionsProvider)
                          .deleteAsset(asset.id);
                    } on MaintenanceFailure {
                      if (context.mounted) showMaintenanceError(context);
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

/// Crear o editar una revisión de mantenimiento. Devuelve el id guardado.
Future<String?> showMaintenanceTaskForm(
  BuildContext context,
  WidgetRef ref, {
  MaintenanceTask? task,
  required List<HomeAsset> assets,
  String? initialAssetId,
}) {
  final l10n = AppLocalizations.of(context);
  final formKey = GlobalKey<FormState>();
  final title = TextEditingController(text: task?.title);
  final interval = TextEditingController(
    text: task?.intervalMonths?.toString() ?? '',
  );
  final notes = TextEditingController(text: task?.notes);
  final now = ref.read(clockProvider)();
  var firstDue = task?.firstDueOn ?? DateTime(now.year, now.month, now.day);
  var assetId = task?.assetId ?? initialAssetId;
  final digits = [FilteringTextInputFormatter.digitsOnly];

  return showVivBottomSheet<String>(
    context,
    title: task == null ? l10n.addMaintenanceTask : l10n.editMaintenanceTask,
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
                label: l10n.maintenanceTaskTitleLabel,
                controller: title,
                prefixIcon: LucideIcons.wrench,
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? l10n.errorNameRequired2 : null,
              ),
              if (assets.isNotEmpty) ...[
                VivSectionHeader(title: l10n.maintenanceAssetOptionalLabel),
                VivChoiceChips<String?>(
                  selected: assetId,
                  onSelected: (v) => setState(() => assetId = v),
                  options: [
                    VivOption<String?>(value: null, label: l10n.maintenanceNoAsset),
                    for (final a in assets)
                      VivOption<String?>(
                        value: a.id,
                        label: a.name,
                        icon: assetCategoryIcon(a.category),
                      ),
                  ],
                ),
              ],
              VivTextField(
                label: l10n.maintenanceIntervalLabel,
                controller: interval,
                prefixIcon: LucideIcons.repeat,
                keyboardType: TextInputType.number,
                inputFormatters: digits,
                validator: (v) {
                  final raw = (v ?? '').trim();
                  if (raw.isEmpty) return null;
                  final n = int.tryParse(raw);
                  return n == null || n < 1 || n > 120
                      ? l10n.maintenanceIntervalError
                      : null;
                },
              ),
              VivListTile(
                icon: LucideIcons.calendarDays,
                title: l10n.maintenanceFirstDueLabel,
                subtitle: l10n.maintenanceDate(firstDue),
                showChevron: true,
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: firstDue,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) setState(() => firstDue = picked);
                },
              ),
              VivTextField(
                label: l10n.maintenanceNotesLabel,
                controller: notes,
                maxLines: 2,
              ),
              VivButton(
                label: l10n.save,
                expand: true,
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;
                  final navigator = Navigator.of(sheet);
                  try {
                    final id = await ref
                        .read(maintenanceActionsProvider)
                        .saveTask(
                          id: task?.id,
                          assetId: assetId,
                          title: title.text,
                          intervalMonths: int.tryParse(interval.text.trim()),
                          firstDueOn: firstDue,
                          notes: notes.text,
                        );
                    navigator.pop(id);
                  } on MaintenanceFailure {
                    navigator.pop();
                    if (context.mounted) showMaintenanceError(context);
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

/// Registrar que se hizo una revisión (fecha, coste exacto opcional y nota).
Future<void> showLogMaintenanceForm(
  BuildContext context,
  WidgetRef ref, {
  required MaintenanceTask task,
}) {
  final l10n = AppLocalizations.of(context);
  final formKey = GlobalKey<FormState>();
  final cost = TextEditingController();
  final note = TextEditingController();
  final now = ref.read(clockProvider)();
  var doneOn = DateTime(now.year, now.month, now.day);
  final decimals = [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))];

  return showVivBottomSheet<void>(
    context,
    title: l10n.logMaintenanceDone,
    builder: (sheet) => StatefulBuilder(
      builder: (context, setState) => SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: VivSpacing.lg,
            children: [
              VivListTile(
                icon: LucideIcons.calendarCheck,
                title: l10n.logDoneDateLabel,
                subtitle: l10n.maintenanceDate(doneOn),
                showChevron: true,
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: doneOn,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) setState(() => doneOn = picked);
                },
              ),
              VivTextField(
                label: l10n.logDoneCostLabel,
                controller: cost,
                prefixIcon: LucideIcons.receipt,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: decimals,
                validator: (v) {
                  final raw = (v ?? '').trim();
                  if (raw.isEmpty) return null;
                  return Money.parseCents(raw) == null
                      ? l10n.maintenanceCostError
                      : null;
                },
              ),
              VivTextField(
                label: l10n.logDoneNoteLabel,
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
                  final rawCost = cost.text.trim();
                  final cents = rawCost.isEmpty
                      ? null
                      : Money.parseCents(rawCost);
                  try {
                    final logId = await ref
                        .read(maintenanceActionsProvider)
                        .logDone(
                          taskId: task.id,
                          doneOn: doneOn,
                          costCents: cents,
                          note: note.text,
                        );
                    navigator.pop();
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text(l10n.maintenanceLogged),
                        action: SnackBarAction(
                          label: l10n.undo,
                          onPressed: () => ref
                              .read(maintenanceActionsProvider)
                              .deleteLog(taskId: task.id, logId: logId),
                        ),
                      ),
                    );
                  } on MaintenanceFailure {
                    navigator.pop();
                    if (context.mounted) showMaintenanceError(context);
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

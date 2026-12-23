import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/auth_providers.dart';
import '../../domain/auth_failure.dart';
import '../../domain/auth_validators.dart';
import '../auth_messages.dart';
import '../widgets/auth_wave_scaffold.dart';

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _submitting = false;
  bool _googleSubmitting = false;
  AuthFailure? _failure;

  bool get _busy => _submitting || _googleSubmitting;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    setState(() {
      _submitting = true;
      _failure = null;
    });
    try {
      await ref
          .read(authActionsProvider)
          .signIn(email: _email.text, password: _password.text);
      TextInput.finishAutofillContext();
      // La navegación la resuelve la guardia del router al cambiar la sesión.
    } on AuthFailure catch (failure) {
      if (mounted) setState(() => _failure = failure);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _submitGoogle() async {
    if (_busy) return;
    setState(() {
      _googleSubmitting = true;
      _failure = null;
    });
    try {
      await ref.read(authActionsProvider).signInWithGoogle();
    } on AuthFailure catch (failure) {
      if (mounted) setState(() => _failure = failure);
    } finally {
      if (mounted) setState(() => _googleSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AuthWaveScaffold(
      title: l10n.signInTitle,
      subtitle: l10n.signInSubtitle,
      children: [
        VivFadeSlideIn(
          index: 2,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: VivSpacing.lg,
              children: [
                VivTextField(
                  label: l10n.fieldEmailLabel,
                  controller: _email,
                  prefixIcon: LucideIcons.mail,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  enabled: !_submitting,
                  validator: (v) => l10n.emailError(validateEmail(v ?? '')),
                ),
                VivTextField.password(
                  label: l10n.fieldPasswordLabel,
                  controller: _password,
                  showPasswordLabel: l10n.showPassword,
                  hidePasswordLabel: l10n.hidePassword,
                  textInputAction: TextInputAction.done,
                  enabled: !_submitting,
                  onSubmitted: (_) => _submit(),
                  validator: (v) =>
                      l10n.passwordError(validatePasswordPresent(v ?? '')),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: VivSpacing.sm),
        VivFadeSlideIn(
          index: 3,
          child: Align(
            alignment: Alignment.centerRight,
            child: VivButton(
              label: l10n.forgotPasswordLink,
              variant: VivButtonVariant.tertiary,
              compact: true,
              onPressed: _submitting
                  ? null
                  : () => context.push(AppRoutes.forgotPassword),
            ),
          ),
        ),
        if (_failure != null) ...[
          const SizedBox(height: VivSpacing.md),
          VivFadeSlideIn(
            index: 0,
            child: VivNotice(
              message: l10n.authFailure(_failure!),
              tone: VivNoticeTone.error,
            ),
          ),
        ],
        const SizedBox(height: VivSpacing.xl),
        VivFadeSlideIn(
          index: 4,
          child: VivButton(
            label: _submitting ? l10n.signingIn : l10n.signInAction,
            isLoading: _submitting,
            expand: true,
            onPressed: _busy ? null : _submit,
          ),
        ),
        const SizedBox(height: VivSpacing.xl),
        VivFadeSlideIn(
          index: 5,
          child: AuthGoogleSection(
            isLoading: _googleSubmitting,
            enabled: !_busy,
            onPressed: _submitGoogle,
          ),
        ),
        const SizedBox(height: VivSpacing.md),
        VivFadeSlideIn(
          index: 6,
          child: VivButton(
            label: l10n.noAccountPrompt,
            variant: VivButtonVariant.tertiary,
            expand: true,
            onPressed: _busy
                ? null
                : () => context.pushReplacement(AppRoutes.signUp),
          ),
        ),
      ],
    );
  }
}

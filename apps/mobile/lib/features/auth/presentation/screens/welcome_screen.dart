import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/auth_providers.dart';
import '../../domain/auth_failure.dart';
import '../auth_messages.dart';
import '../widgets/auth_wave_scaffold.dart';

/// Pantalla inicial sin sesión con cabecera de ondas índigo animadas,
/// acceso con Google y CTAs táctiles.
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  bool _googleSubmitting = false;
  AuthFailure? _failure;

  Future<void> _submitGoogle() async {
    if (_googleSubmitting) return;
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
      title: l10n.welcomeTitle,
      subtitle: l10n.welcomeSubtitle,
      showBackButton: false,
      children: [
        const SizedBox(height: VivSpacing.md),
        VivFadeSlideIn(
          index: 2,
          child: Center(
            child: VivBadge(label: l10n.tagline, tone: VivBadgeTone.primary),
          ),
        ),
        if (_failure != null) ...[
          const SizedBox(height: VivSpacing.md),
          VivNotice(
            message: l10n.authFailure(_failure!),
            tone: VivNoticeTone.error,
          ),
        ],
        const SizedBox(height: VivSpacing.xl),
        VivFadeSlideIn(
          index: 3,
          child: VivButton(
            label: l10n.createAccount,
            expand: true,
            onPressed: _googleSubmitting
                ? null
                : () => context.push(AppRoutes.signUp),
          ),
        ),
        const SizedBox(height: VivSpacing.md),
        VivFadeSlideIn(
          index: 4,
          child: VivButton(
            label: l10n.haveAccount,
            variant: VivButtonVariant.secondary,
            expand: true,
            onPressed: _googleSubmitting
                ? null
                : () => context.push(AppRoutes.signIn),
          ),
        ),
        const SizedBox(height: VivSpacing.xl),
        VivFadeSlideIn(
          index: 5,
          child: AuthGoogleSection(
            isLoading: _googleSubmitting,
            enabled: !_googleSubmitting,
            onPressed: _submitGoogle,
          ),
        ),
      ],
    );
  }
}

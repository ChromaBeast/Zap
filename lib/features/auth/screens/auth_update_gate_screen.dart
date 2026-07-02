import 'package:flutter/material.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/features/auth/controllers/auth_update_gate_state.dart';

class AuthUpdateGateScreen extends StatelessWidget {
  const AuthUpdateGateScreen({
    super.key,
    required this.state,
  });

  final AuthUpdateGateState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              theme.colorScheme.surface,
              theme.colorScheme.surface.withValues(alpha: 0.96),
              AppTheme.primaryColor.withValues(alpha: 0.04),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: theme.cardColor,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: theme.dividerColor.withValues(alpha: 0.58),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.10),
                        blurRadius: 30,
                        offset: const Offset(0, 20),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 28, 22, 22),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _UpdateHeader(state: state),
                        const SizedBox(height: 24),
                        Text(
                          state.title,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          state.message,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(
                              alpha: 0.72,
                            ),
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 18),
                        _VersionChip(versionLabel: state.currentVersionLabel),
                        const SizedBox(height: 24),
                        if (state.isChecking)
                          const Padding(
                            padding: EdgeInsets.only(bottom: 18),
                            child: Center(child: CircularProgressIndicator()),
                          ),
                        FilledButton(
                          onPressed: state.primaryActionEnabled
                              ? state.onPrimaryAction
                              : null,
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(double.infinity, 52),
                          ),
                          child: Text(state.primaryActionLabel),
                        ),
                        if (state.showSecondaryAction) ...[
                          const SizedBox(height: 12),
                          TextButton(
                            onPressed: state.onSecondaryAction,
                            child: Text(state.secondaryActionLabel!),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _UpdateHeader extends StatelessWidget {
  const _UpdateHeader({required this.state});

  final AuthUpdateGateState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final iconColor = state.isBlockingUpdate
        ? AppTheme.primaryColor
        : theme.colorScheme.primary;

    return Column(
      children: [
        Container(
          width: 76,
          height: 76,
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(
            state.isBlockingUpdate
                ? Icons.system_update_alt_rounded
                : Icons.sync,
            size: 38,
            color: iconColor,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          state.isBlockingUpdate ? 'Zap update' : 'Update check',
          textAlign: TextAlign.center,
          style: theme.textTheme.labelLarge?.copyWith(
            color: iconColor,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }
}

class _VersionChip extends StatelessWidget {
  const _VersionChip({required this.versionLabel});

  final String versionLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Align(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color:
              theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.65),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          versionLabel.isEmpty
              ? 'Version unavailable'
              : 'Current version: $versionLabel',
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

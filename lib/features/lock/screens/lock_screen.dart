import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/motion/folio_motion.dart';
import '../../../core/theme/folio_colors.dart';
import '../../../core/theme/folio_theme.dart';

/// Sleek AMOLED biometric unlock gate rendered above the vault when locked.
class LockScreen extends StatelessWidget {
  const LockScreen({
    super.key,
    required this.onUnlockTap,
    this.authenticating = false,
    this.errorMessage,
  });

  final VoidCallback onUnlockTap;
  final bool authenticating;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.folioScaffold,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(FolioSpacing.xl + FolioSpacing.xxs),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: context.folioSurface1,
                  borderRadius: BorderRadius.circular(FolioRadius.card),
                  border: Border.all(
                    color: context.folioAccent.withValues(alpha: 0.4),
                    width: FolioBorders.hairline,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: context.folioAccent.withValues(alpha: 0.14),
                      blurRadius: 32,
                      spreadRadius: -6,
                    ),
                  ],
                ),
                child: Icon(
                  LucideIcons.lock,
                  size: 32,
                  color: context.folioAccent,
                ),
              ),
              const SizedBox(height: FolioSpacing.xl),
              Text(
                'Folio Vault Locked',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: FolioSpacing.xs),
              Text(
                'Authenticate with biometrics or device PIN to view your encrypted offline balances.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              if (errorMessage != null) ...[
                const SizedBox(height: FolioSpacing.sm),
                Text(
                  errorMessage!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: context.folioError,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const Spacer(),
              FolioPressScale(
                enabled: !authenticating,
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: authenticating
                        ? null
                        : () {
                            HapticFeedback.lightImpact();
                            onUnlockTap();
                          },
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        vertical: FolioSpacing.md,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(FolioRadius.md),
                      ),
                    ),
                    icon: const Icon(LucideIcons.fingerprintPattern, size: 20),
                    label: Text(
                      authenticating ? 'Verifying\u2026' : 'Unlock Folio',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: FolioSpacing.sm),
              Text(
                'AES-256 SQLCipher \u00B7 Zero Cloud',
                style: TextStyle(
                  color: context.folioTextMuted,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

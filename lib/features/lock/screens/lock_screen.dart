import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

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
          padding: const EdgeInsets.all(28),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 82,
                height: 82,
                decoration: BoxDecoration(
                  color: context.folioSurface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: FolioColors.champagneGold.withValues(alpha: 0.45),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: FolioColors.champagneGold.withValues(alpha: 0.14),
                      blurRadius: 34,
                      spreadRadius: -6,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.lock_outline_rounded,
                  size: 36,
                  color: FolioColors.champagneGold,
                ),
              ),
              const SizedBox(height: 22),
              Text(
                'Folio Vault Locked',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                'Authenticate with biometrics or device PIN to view your encrypted offline balances.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              if (errorMessage != null) ...[
                const SizedBox(height: 14),
                Text(
                  errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: FolioColors.crimson,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: authenticating
                      ? null
                      : () {
                          HapticFeedback.lightImpact();
                          onUnlockTap();
                        },
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: const Icon(Icons.fingerprint_rounded, size: 22),
                  label: Text(
                    authenticating ? 'Verifying\u2026' : 'Unlock Folio',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'AES-256 SQLCipher \u00B7 Zero Cloud',
                style: TextStyle(
                  color: context.folioTextMuted,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.6,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

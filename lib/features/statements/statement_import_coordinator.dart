import 'package:folio/core/motion/folio_transitions.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/services/platform_channel_service.dart';
import '../../core/ui/folio_toast.dart';
import '../../data/db/app_database.dart';
import '../../data/providers/folio_providers.dart';
import 'parser/statement_models.dart';
import 'parser/statement_parser.dart';
import 'screens/statement_overview_screen.dart';
import 'services/pdf_unlock_service.dart';
import 'widgets/pdf_password_sheet.dart';
import 'widgets/statement_review_sheet.dart';

/// Result of processing a PDF statement via SAF, Share-to-Folio, or IMAP.
enum StatementImportOutcome {
  imported,
  archived,
  dismissed,
  error,
}

/// Orchestrates the entire zero-disk-write Smart Statement import pipeline:
/// pick/receive PDF bytes -> try empty password -> try saved card password ->
/// prompt password sheet if locked -> isolate coordinate-sorted extraction
/// (with `layoutText` fallback) -> parse -> review & reconcile -> open overview.
abstract final class StatementImportCoordinator {
  static final PdfUnlockService _pdfService = PdfUnlockService();

  /// Opens Android SAF PDF picker and processes the selected statement.
  static Future<StatementImportOutcome> pickAndImport(
    BuildContext context,
    WidgetRef ref, {
    CreditCardEntry? preselectedCard,
  }) async {
    IncomingPdfPayload? payload;
    try {
      payload = await ref.read(platformChannelProvider).openPdfFile();
    } on UnsupportedError catch (e) {
      if (context.mounted) {
        FolioToast.warning(context, e.message ?? 'Unsupported platform.');
      }
      return StatementImportOutcome.error;
    } catch (e) {
      if (context.mounted) {
        FolioToast.error(context, 'Could not open PDF: $e');
      }
      return StatementImportOutcome.error;
    }

    if (payload == null || !context.mounted) {
      return StatementImportOutcome.dismissed;
    }
    return processPayload(
      context,
      ref,
      payload: payload,
      preselectedCard: preselectedCard,
    );
  }

  /// Processes an in-memory [IncomingPdfPayload] (from SAF, Share-to-Folio, or
  /// IMAP attachment) and wipes the byte buffer in a `finally` block.
  static Future<StatementImportOutcome> processPayload(
    BuildContext context,
    WidgetRef ref, {
    required IncomingPdfPayload payload,
    CreditCardEntry? preselectedCard,
    bool openOverviewAfterSave = true,
  }) async {
    // Wait for encrypted vault stream's first emission so cold-start PDF
    // intents never race ahead of saved cards loading.
    List<CreditCardEntry> cards;
    try {
      cards = await ref.read(creditCardsProvider.future);
    } catch (_) {
      cards = ref.read(creditCardsProvider).value ?? const [];
    }
    if (!context.mounted) {
      payload.clear();
      return StatementImportOutcome.dismissed;
    }

    String? usedPassword;
    bool rememberPassword = false;
    String? extractedText;
    String? fallbackLayoutText;
    int pageCount = 0;
    String extractionMode = 'lines';

    try {
      // 1. Try unlocking with no password first.
      var result = await _runWithSpinner(
        context,
        () => _pdfService.extractText(bytes: payload.bytes),
      );

      // 2. If encrypted and linked card has a saved password, try it automatically.
      if (result is PdfPasswordRequired &&
          preselectedCard?.pdfPassword != null &&
          preselectedCard!.pdfPassword!.isNotEmpty &&
          context.mounted) {
        final saved = preselectedCard.pdfPassword!;
        result = await _runWithSpinner(
          context,
          () => _pdfService.extractText(bytes: payload.bytes, password: saved),
        );
        if (result is PdfUnlockSuccess) {
          usedPassword = saved;
        }
      }

      // 3. Otherwise prompt user cleanly via the PDF Password sheet.
      while (result is PdfPasswordRequired) {
        if (!context.mounted) return StatementImportOutcome.dismissed;
        final submission = await PdfPasswordSheet.show(
          context,
          fileName: payload.fileName,
          cardLabel: preselectedCard != null
              ? '${preselectedCard.bankName} \u2022\u2022 ${preselectedCard.last4}'
              : null,
          showWrongPasswordError: result.wasWrongPassword,
        );
        if (submission == null || !context.mounted) {
          return StatementImportOutcome.dismissed;
        }

        result = await _runWithSpinner(
          context,
          () => _pdfService.extractText(
            bytes: payload.bytes,
            password: submission.password,
          ),
        );
        if (result is PdfUnlockSuccess) {
          usedPassword = submission.password;
          rememberPassword = submission.rememberForCard;
        }
      }

      if (result is PdfUnlockError) {
        if (context.mounted) FolioToast.error(context, result.message);
        return StatementImportOutcome.error;
      }

      if (result is PdfUnlockSuccess) {
        extractedText = result.text;
        fallbackLayoutText = result.fallbackLayoutText;
        pageCount = result.pageCount;
        extractionMode = result.extractionMode;
      }
    } finally {
      // Strict privacy rule: wipe raw PDF bytes from memory immediately.
      payload.clear();
    }

    if (extractedText == null || !context.mounted) {
      return StatementImportOutcome.error;
    }
    if (extractedText.trim().isEmpty &&
        (fallbackLayoutText == null || fallbackLayoutText.trim().isEmpty)) {
      FolioToast.warning(
        context,
        'No selectable text found. Scanned image PDFs are not supported yet.',
      );
      return StatementImportOutcome.error;
    }

    final candidates = cards
        .map(
          (c) => CardMatchCandidate(
            id: c.id,
            bankName: c.bankName,
            cardName: c.cardName,
            last4: c.last4,
          ),
        )
        .toList();

    var parsed = StatementParser.parse(
      extractedText: extractedText,
      fileName: payload.fileName,
      candidates: candidates,
      preferredCardId: preselectedCard?.id,
      extractionMode: extractionMode,
      pageCount: pageCount,
      includeDiagnosticPreview: true,
    );

    // Secondary layoutText fallback pass if coordinate-sorted pass missed dues or rows.
    if ((parsed.header.totalDue == null || parsed.transactions.isEmpty) &&
        fallbackLayoutText != null &&
        fallbackLayoutText.trim().isNotEmpty) {
      final alt = StatementParser.parse(
        extractedText: fallbackLayoutText,
        fileName: payload.fileName,
        candidates: candidates,
        preferredCardId: preselectedCard?.id,
        extractionMode: 'layout',
        pageCount: pageCount,
        includeDiagnosticPreview: true,
      );
      final altBetter = (parsed.transactions.isEmpty && alt.transactions.isNotEmpty) ||
          (parsed.header.totalDue == null && alt.header.totalDue != null) ||
          (alt.transactions.length > parsed.transactions.length);
      if (altBetter) {
        parsed = alt;
      }
    }

    HapticFeedback.lightImpact();

    bool wasArchivedOnly = false;
    final savedStatementId = await StatementReviewSheet.show(
      context,
      fileName: payload.fileName,
      result: parsed,
      cards: cards,
      initialCardId: preselectedCard?.id ?? parsed.matchedCard?.cardId,
      passwordToSave: rememberPassword ? usedPassword : null,
      extractedTextForMatching: extractedText,
      onArchiveOnlyChanged: (v) => wasArchivedOnly = v,
    );

    if (savedStatementId == null) {
      return StatementImportOutcome.dismissed;
    }

    if (context.mounted && openOverviewAfterSave) {
      final savedStmt = await ref
          .read(folioRepositoryProvider)
          .getStatementById(savedStatementId);
      final targetCardId = savedStmt?.cardId ??
          preselectedCard?.id ??
          parsed.matchedCard?.cardId;
      if (targetCardId != null && context.mounted) {
        if (wasArchivedOnly) {
          FolioToast.info(
            context,
            'Older statement archived \u2014 current bill unchanged.',
          );
        }
        Navigator.of(context).push(
          FolioSmoothRoute<void>(
            builder: (_) => StatementOverviewScreen(
              statementId: savedStatementId,
              cardId: targetCardId,
            ),
          ),
        );
      }
    }

    return wasArchivedOnly
        ? StatementImportOutcome.archived
        : StatementImportOutcome.imported;
  }

  static Future<PdfUnlockResult> _runWithSpinner(
    BuildContext context,
    Future<PdfUnlockResult> Function() work,
  ) async {
    var dialogOpen = true;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(strokeWidth: 2.5),
                SizedBox(height: 14),
                Text('Parsing statement offline\u2026'),
              ],
            ),
          ),
        ),
      ),
    ).whenComplete(() => dialogOpen = false);

    try {
      return await work();
    } finally {
      if (dialogOpen && context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }
    }
  }
}

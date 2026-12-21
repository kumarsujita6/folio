import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/ai_http_guard.dart';
import '../../../core/theme/folio_colors.dart';
import '../../../core/theme/folio_theme.dart';
import '../../../data/providers/folio_providers.dart';
import '../privacy/financial_anonymizer.dart';

class _ChatBubbleItem {
  const _ChatBubbleItem({required this.role, required this.content});
  final String role; // 'user' or 'model'
  final String content;
}

/// Optional BYOK Gemini AI Financial Brainstormer.
/// - Strictly opt-in (OFF by default).
/// - All outbound requests pass exclusively through [AiHttpGuard].
/// - Payloads are scrubbed on-device via [FinancialAnonymizer].
class AiBrainstormScreen extends ConsumerStatefulWidget {
  const AiBrainstormScreen({super.key});

  @override
  ConsumerState<AiBrainstormScreen> createState() => _AiBrainstormScreenState();
}

class _AiBrainstormScreenState extends ConsumerState<AiBrainstormScreen> {
  final _promptCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final List<_ChatBubbleItem> _ephemeralMessages = [];
  bool _sending = false;
  bool _showDataPreview = false;

  static const _systemInstruction =
      'You are Folio, a concise, practical personal finance brainstorming assistant for Indian credit cards, loans/EMIs, and bank cash-flow. '
      'You only receive anonymized summaries (Card A, Loan 1, aggregated category totals). '
      'Reply cleanly with bullet points and exact INR figures. Remind the user once if relevant that this is brainstorming, not licensed financial advice.';

  static const List<({String label, String prompt})> _quickPrompts = [
    (
      label: 'Cash-Flow Priority',
      prompt:
          'Can my liquid bank balances cover upcoming dues this month, and in what order should I pay cards and EMIs?',
    ),
    (
      label: 'Debt Payoff Plan',
      prompt:
          'Compare Avalanche vs Snowball payoff strategy across my loans and cards assuming I put an extra \u20B910,000/month toward debt.',
    ),
    (
      label: 'Audit My Latest Statement',
      prompt:
          'Spot potential fee leaks, spend spikes, and category imbalances from my anonymized statement aggregates.',
    ),
    (
      label: 'Cut Interest & Utilization',
      prompt:
          'Identify which anonymized cards exceed 30% utilization and suggest practical ways to lower utilization before the next statement date.',
    ),
  ];

  @override
  void dispose() {
    _promptCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<Map<String, dynamic>> _buildPreviewSnapshot() async {
    final cards = ref.read(creditCardsProvider).value ?? const [];
    final loans = ref.read(loansProvider).value ?? const [];
    final banks = ref.read(bankAccountsProvider).value ?? const [];
    final repo = ref.read(folioRepositoryProvider);
    final statements = await repo.getAllStatements();
    final txs = await repo.getAllStatementTransactions();
    return FinancialAnonymizer.buildAnonymizedSnapshot(
      cards: cards,
      loans: loans,
      banks: banks,
      statements: statements,
      transactions: txs,
    );
  }

  Future<void> _sendPrompt(String rawPrompt) async {
    final cleanPrompt = FinancialAnonymizer.scrubText(rawPrompt.trim());
    if (cleanPrompt.isEmpty || _sending) return;

    final settings = ref.read(appSettingsProvider);
    if (!settings.aiEnabled) {
      _showSnack(
        'Enable AI Assistant (Opt-In) in Settings first.',
      );
      return;
    }

    final apiKey = await ref.read(settingsServiceProvider).readGeminiApiKey();
    if (apiKey == null || apiKey.isEmpty) {
      _showSnack(
        'Add your Gemini API key in Settings -> AI Assistant first.',
      );
      return;
    }

    HapticFeedback.lightImpact();
    _promptCtrl.clear();
    setState(() => _sending = true);

    if (settings.persistAiChat) {
      await ref
          .read(folioRepositoryProvider)
          .saveAiMessage(role: 'user', content: cleanPrompt);
    } else {
      setState(() {
        _ephemeralMessages.add(
          _ChatBubbleItem(role: 'user', content: cleanPrompt),
        );
      });
    }
    _scrollToBottom();

    try {
      final snapshot = await _buildPreviewSnapshot();
      final reply = await ref.read(aiHttpGuardProvider).generateContent(
            aiEnabled: settings.aiEnabled,
            apiKey: apiKey,
            model: settings.geminiModel,
            systemInstruction: _systemInstruction,
            userPrompt: cleanPrompt,
            anonymizedContextJson: snapshot,
          );
      if (settings.persistAiChat) {
        await ref
            .read(folioRepositoryProvider)
            .saveAiMessage(role: 'model', content: reply);
      } else if (mounted) {
        setState(() {
          _ephemeralMessages.add(_ChatBubbleItem(role: 'model', content: reply));
        });
      }
      HapticFeedback.selectionClick();
    } on AiGuardException catch (e) {
      if (mounted) _showSnack(e.message);
    } catch (e) {
      if (mounted) _showSnack('AI request failed: $e');
    } finally {
      if (mounted) setState(() => _sending = false);
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider);
    final persisted = ref.watch(aiMessagesProvider).value ?? const [];
    final messages = settings.persistAiChat
        ? persisted
            .map((m) => _ChatBubbleItem(role: m.role, content: m.content))
            .toList()
        : _ephemeralMessages;

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Insights'),
        actions: [
          if (messages.isNotEmpty)
            IconButton(
              tooltip: 'Clear chat',
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () async {
                HapticFeedback.lightImpact();
                if (settings.persistAiChat) {
                  await ref.read(folioRepositoryProvider).clearAiMessages();
                } else {
                  setState(() => _ephemeralMessages.clear());
                }
              },
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Disabled / missing key status banner
            if (!settings.aiEnabled || !settings.hasGeminiApiKey)
              Container(
                margin: const EdgeInsets.fromLTRB(16, 8, 16, 6),
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: FolioColors.amber.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: FolioColors.amber.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.auto_awesome_outlined,
                      size: 18,
                      color: FolioColors.amber,
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        !settings.aiEnabled
                            ? 'AI Assistant is OFF by default. Enable it in Settings -> AI Assistant with your own Gemini API key.'
                            : 'Add your Gemini API key in Settings -> AI Assistant to start brainstorming.',
                        style: const TextStyle(
                          color: FolioColors.amber,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Expandable "Preview Data Sent to AI" strip
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
              child: InkWell(
                onTap: () {
                  HapticFeedback.lightImpact();
                  setState(() => _showDataPreview = !_showDataPreview);
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: context.folioSurface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: context.folioBorder),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.shield_outlined,
                        size: 16,
                        color: FolioColors.emerald,
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Preview Data Sent to AI (Anonymized JSON)',
                          style: TextStyle(
                            color: FolioColors.emerald,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Icon(
                        _showDataPreview
                            ? Icons.expand_less_rounded
                            : Icons.expand_more_rounded,
                        size: 18,
                        color: FolioColors.emerald,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (_showDataPreview)
              FutureBuilder<Map<String, dynamic>>(
                future: _buildPreviewSnapshot(),
                builder: (context, snap) {
                  if (!snap.hasData) {
                    return const Padding(
                      padding: EdgeInsets.all(10),
                      child: CircularProgressIndicator(strokeWidth: 2),
                    );
                  }
                  final pretty =
                      const JsonEncoder.withIndent('  ').convert(snap.data);
                  return Container(
                    constraints: const BoxConstraints(maxHeight: 160),
                    width: double.infinity,
                    margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: context.folioElevated,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: context.folioBorder),
                    ),
                    child: SingleChildScrollView(
                      child: SelectableText(
                        pretty,
                        style: TextStyle(
                          color: context.folioTextSecondary,
                          fontSize: 11,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                  );
                },
              ),

            // Quick-action prompt chips
            SizedBox(
              height: 44,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                scrollDirection: Axis.horizontal,
                itemCount: _quickPrompts.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, idx) {
                  final qp = _quickPrompts[idx];
                  return ActionChip(
                    label: Text(
                      qp.label,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onPressed: _sending ? null : () => _sendPrompt(qp.prompt),
                  );
                },
              ),
            ),

            // Chat stream
            Expanded(
              child: messages.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(28),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.auto_awesome_rounded,
                              size: 40,
                              color: context.folioAccent.withValues(alpha: 0.7),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Ask your anonymized wallet',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Names, last-4 digits, account numbers, VPAs, PDF passwords & raw SMS are stripped before anything leaves your phone.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.builder(
                      controller: _scrollCtrl,
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                      itemCount: messages.length + (_sending ? 1 : 0),
                      itemBuilder: (context, idx) {
                        if (idx >= messages.length) {
                          return const Align(
                            alignment: Alignment.centerLeft,
                            child: Padding(
                              padding: EdgeInsets.all(12),
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          );
                        }
                        final msg = messages[idx];
                        final isUser = msg.role == 'user';
                        return Align(
                          alignment: isUser
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(13),
                            constraints: BoxConstraints(
                              maxWidth:
                                  MediaQuery.of(context).size.width * 0.82,
                            ),
                            decoration: BoxDecoration(
                              color: isUser
                                  ? context.folioAccent.withValues(alpha: 0.16)
                                  : context.folioSurface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isUser
                                    ? context.folioAccent.withValues(alpha: 0.35)
                                    : context.folioBorder,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SelectableText(
                                  msg.content,
                                  style: TextStyle(
                                    color: context.folioTextPrimary,
                                    fontSize: 13.5,
                                    height: 1.42,
                                  ),
                                ),
                                if (!isUser) ...[
                                  const SizedBox(height: 6),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: InkWell(
                                      onTap: () {
                                        HapticFeedback.lightImpact();
                                        Clipboard.setData(
                                          ClipboardData(text: msg.content),
                                        );
                                        _showSnack('Copied action plan.');
                                      },
                                      child: Icon(
                                        Icons.copy_rounded,
                                        size: 15,
                                        color: context.folioTextMuted,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),

            // Input bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _promptCtrl,
                      minLines: 1,
                      maxLines: 3,
                      textInputAction: TextInputAction.send,
                      onSubmitted: _sendPrompt,
                      decoration: const InputDecoration(
                        hintText: 'Ask about cash flow, payoff, or fees\u2026',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed:
                        _sending ? null : () => _sendPrompt(_promptCtrl.text),
                    icon: const Icon(Icons.arrow_upward_rounded),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
              child: Text(
                'AI suggestions are for brainstorming only, not licensed financial advice.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: context.folioTextMuted,
                  fontSize: 10.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

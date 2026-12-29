import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import '../../core/network/network_policy_guard.dart';
import '../sms/parser/sms_models.dart';
import '../sms/parser/sms_parser.dart';

/// In-memory PDF attachment pulled from an IMAP email. Call [clear] right
/// after statement extraction so raw bytes are wiped from RAM.
class ImapPdfAttachment {
  ImapPdfAttachment({
    required this.uid,
    required this.fileName,
    required this.subject,
    required this.bytes,
  });

  final int uid;
  final String fileName;
  final String subject;
  final Uint8List bytes;

  void clear() {
    bytes.fillRange(0, bytes.length, 0);
  }
}

class ImapSyncBatchResult {
  const ImapSyncBatchResult({
    required this.scopeHash,
    required this.alertUpdates,
    required this.pdfAttachments,
    required this.maxUid,
    required this.scannedCount,
  });

  final String scopeHash;
  final List<SmsParsedUpdate> alertUpdates;
  final List<ImapPdfAttachment> pdfAttachments;
  final int maxUid;
  final int scannedCount;
}

/// Lightweight pure-Dart IMAP4rev1 TLS client for optional
/// power-user Gmail/Email statement & spend-alert sync.
///
/// Security contract:
/// - All TLS sockets are created exclusively through [NetworkPolicyGuard].
/// - Credentials (email + 16-char Google App Password) are supplied in memory
///   from Android Keystore and never logged or stored here.
/// - Raw email bodies are parsed in RAM and discarded immediately.
class ImapSyncService {
  ImapSyncService({NetworkPolicyGuard? policyGuard})
    : _guard = policyGuard ?? NetworkPolicyGuard();

  final NetworkPolicyGuard _guard;

  static int parseUidValidity(String selectResponse) {
    final match = RegExp(
      r'^\*\s+OK\s+\[UIDVALIDITY\s+(\d+)\]',
      caseSensitive: false,
      multiLine: true,
    ).firstMatch(selectResponse);
    final value = int.tryParse(match?[1] ?? '') ?? 0;
    if (value < 1 || value > 0xffffffff) {
      throw const NetworkPolicyException(
        'Could not verify the mailbox identity. Please retry sync.',
      );
    }
    return value;
  }

  static Future<String> mailboxScope({
    required String host,
    required String email,
    required int uidValidity,
    String folder = 'INBOX',
    int port = NetworkPolicyGuard.imapTlsPort,
  }) async {
    final identity = jsonEncode([
      host.trim().toLowerCase(),
      port,
      email.trim().toLowerCase(),
      folder.toUpperCase() == 'INBOX' ? 'INBOX' : folder,
      uidValidity,
    ]);
    final digest = await Sha256().hash(utf8.encode(identity));
    return digest.bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  static final List<String> bankKeywords = const [
    'statement',
    'credit card',
    'spent',
    'alert',
    'hdfc',
    'axis',
    'sbi',
    'icici',
    'kotak',
    'idfc',
    'amex',
  ];

  /// Selects up to [maxMessages] newest unseen IMAP UIDs in descending order
  /// (newest first), skipping any UID already in [processedUids] or `<= lastUid`.
  static List<int> selectNewestTargetUids(
    List<int> allUids, {
    Set<int> processedUids = const {},
    int lastUid = 0,
    int maxMessages = 25,
  }) {
    final filtered =
        allUids
            .where((u) => u > 0 && u > lastUid && !processedUids.contains(u))
            .toSet()
            .toList()
          ..sort((a, b) => b.compareTo(a));
    if (filtered.length > maxMessages) {
      return filtered.sublist(0, maxMessages);
    }
    return filtered;
  }

  Future<ImapSyncBatchResult> syncInbox({
    required bool imapEnabled,
    required String host,
    required String email,
    required String appPassword,
    required Future<int> Function(String scopeHash) readLastUid,
    required Future<Set<int>> Function(String scopeHash) readProcessedUids,
    int maxMessages = 25,
    int initialLookbackDays = 30,
  }) async {
    final cleanEmail = email.trim();
    final cleanPassword = appPassword.replaceAll(' ', '').trim();
    if (cleanEmail.isEmpty || cleanPassword.isEmpty) {
      throw const NetworkPolicyException(
        'Configure your email and 16-character App Password in Settings first.',
      );
    }

    SecureSocket? socket;
    _ImapConnection? conn;
    try {
      socket = await _guard.connectImapTls(
        imapEnabled: imapEnabled,
        configuredHost: host,
      );
      conn = _ImapConnection(socket);

      // Server greeting (* OK ...)
      await conn.readLine();

      final loginResp = await conn.sendCommand(
        'LOGIN ${_imapQuote(cleanEmail)} ${_imapQuote(cleanPassword)}',
      );
      if (!loginResp.ok) {
        throw const NetworkPolicyException(
          'IMAP login failed. Verify your email and 16-character App Password.',
        );
      }

      final selectResp = await conn.sendCommand('SELECT INBOX');
      if (!selectResp.ok) {
        throw const NetworkPolicyException('Could not open INBOX.');
      }

      // UID numbers only have meaning within this mailbox generation.
      final scopeHash = await mailboxScope(
        host: host,
        email: cleanEmail,
        uidValidity: parseUidValidity(selectResp.rawBody),
      );
      final lastUid = await readLastUid(scopeHash);
      final processedUids = await readProcessedUids(scopeHash);

      // Search incrementally by UID (or sensible capped lookback on first sync).
      final lookbackDays = initialLookbackDays.clamp(7, 45);
      final searchCmd = lastUid > 0
          ? 'UID SEARCH UID ${lastUid + 1}:*'
          : 'UID SEARCH SINCE ${_formatImapDate(DateTime.now().subtract(Duration(days: lookbackDays)))}';
      final searchResp = await conn.sendCommand(searchCmd);
      if (!searchResp.ok) {
        throw const NetworkPolicyException('Mail search failed. Try again.');
      }
      final rawUids = _parseSearchUids(searchResp.lines);
      // The initial window intentionally takes only the newest 25. Incremental
      // pages must consume contiguous UIDs before advancing their cursor.
      if (lastUid > 0) {
        rawUids.removeWhere(
          (uid) => uid <= lastUid || processedUids.contains(uid),
        );
        rawUids.sort();
        if (rawUids.length > maxMessages) rawUids.length = maxMessages;
      }
      final targetUids = selectNewestTargetUids(
        rawUids,
        processedUids: processedUids,
        lastUid: lastUid,
        maxMessages: maxMessages,
      );

      if (targetUids.isEmpty) {
        await conn.sendCommand('LOGOUT');
        return ImapSyncBatchResult(
          scopeHash: scopeHash,
          alertUpdates: const [],
          pdfAttachments: const [],
          maxUid: lastUid,
          scannedCount: 0,
        );
      }

      final alertUpdates = <SmsParsedUpdate>[];
      final pdfAttachments = <ImapPdfAttachment>[];
      var maxSeenUid = lastUid;

      for (final uid in targetUids) {
        if (uid > maxSeenUid) maxSeenUid = uid;

        // First peek Subject & From headers only so non-bank emails never download full bodies.
        final headerResp = await conn.sendCommand(
          'UID FETCH $uid (BODY.PEEK[HEADER.FIELDS (SUBJECT FROM DATE)])',
        );
        if (!headerResp.ok) {
          throw const NetworkPolicyException('Could not read mail headers.');
        }
        final headerText = headerResp.rawBody;
        final subject = _extractHeader(headerText, 'Subject');
        final from = _extractHeader(headerText, 'From');
        final dateHeader = _extractHeader(headerText, 'Date');

        if (!_matchesBankFilter(subject, from)) continue;

        final fullResp = await conn.sendCommand('UID FETCH $uid (BODY.PEEK[])');
        if (!fullResp.ok) {
          throw const NetworkPolicyException('Could not fetch message.');
        }
        final rawMessage = fullResp.rawBody;
        final msgDateMs = _tryParseRfcDate(dateHeader)?.millisecondsSinceEpoch;

        // Extract plain-text alert body (in memory only) for unbilled spend parsing.
        final plainText = _extractPlainTextBody(rawMessage);
        if (plainText.isNotEmpty && msgDateMs != null) {
          final parsed = BankSmsParser.parse(
            id: uid,
            sender: from,
            body: plainText,
            dateMs: msgDateMs,
            source: 'imap',
          );
          if (parsed != null) {
            alertUpdates.add(parsed);
          }
        }

        // Extract PDF attachments strictly into RAM.
        final pdfs = _extractPdfAttachments(uid, subject, rawMessage);
        pdfAttachments.addAll(pdfs);
      }

      await conn.sendCommand('LOGOUT');
      return ImapSyncBatchResult(
        scopeHash: scopeHash,
        alertUpdates: alertUpdates,
        pdfAttachments: pdfAttachments,
        maxUid: maxSeenUid,
        scannedCount: targetUids.length,
      );
    } finally {
      conn?.dispose();
      await socket?.close();
    }
  }

  static bool _matchesBankFilter(String subject, String from) {
    final hay = '${subject.toLowerCase()} ${from.toLowerCase()}';
    return bankKeywords.any(hay.contains);
  }

  static String _imapQuote(String value) {
    final escaped = value.replaceAll('\\', '\\\\').replaceAll('"', '\\"');
    return '"$escaped"';
  }

  static String _formatImapDate(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final day = dt.day.toString().padLeft(2, '0');
    return '$day-${months[dt.month - 1]}-${dt.year}';
  }

  static List<int> _parseSearchUids(List<String> lines) {
    final uids = <int>[];
    for (final line in lines) {
      if (!line.startsWith('* SEARCH')) continue;
      final parts = line
          .substring('* SEARCH'.length)
          .trim()
          .split(RegExp(r'\s+'));
      for (final p in parts) {
        final v = int.tryParse(p);
        if (v != null && v > 0) uids.add(v);
      }
    }
    return uids;
  }

  static String _extractHeader(String headers, String name) {
    final match = RegExp(
      '^$name:\\s*(.+?(?:\\r?\\n[ \\t].+?)*)\$',
      caseSensitive: false,
      multiLine: true,
    ).firstMatch(headers);
    if (match == null) return '';
    return match.group(1)!.replaceAll(RegExp(r'\r?\n[ \t]+'), ' ').trim();
  }

  static DateTime? _tryParseRfcDate(String raw) {
    if (raw.trim().isEmpty) return null;
    try {
      final zone = RegExp(r'([+-])(\d{2})(\d{2})(?:\s+\(.*\))?$')
          .firstMatch(raw.trim());
      if (zone == null) return HttpDate.parse(raw.trim());
      final utc = HttpDate.parse('${raw.trim().substring(0, zone.start)}GMT');
      final minutes = int.parse(zone[2]!) * 60 + int.parse(zone[3]!);
      return utc.subtract(
        Duration(minutes: zone[1] == '-' ? -minutes : minutes),
      );
    } catch (_) {
      return null;
    }
  }

  static String _extractPlainTextBody(String rawMime) {
    final normalized = rawMime.replaceAll('\r\n', '\n');
    final boundaryMatch = RegExp(
      r'boundary="?([^"\r\n;]+)"?',
      caseSensitive: false,
    ).firstMatch(normalized);

    if (boundaryMatch == null) {
      final sep = normalized.indexOf('\n\n');
      if (sep < 0) return '';
      return _stripTags(normalized.substring(sep + 2));
    }

    final boundary = '--${boundaryMatch.group(1)!}';
    final parts = normalized.split(boundary);
    for (final part in parts) {
      if (part.toLowerCase().contains('content-type: text/plain')) {
        final sep = part.indexOf('\n\n');
        if (sep < 0) continue;
        final body = part.substring(sep + 2).trim();
        if (part.toLowerCase().contains('base64')) {
          try {
            return utf8.decode(
              base64.decode(body.replaceAll(RegExp(r'\s+'), '')),
              allowMalformed: true,
            );
          } catch (_) {
            continue;
          }
        }
        return _decodeQuotedPrintable(body);
      }
    }
    for (final part in parts) {
      if (part.toLowerCase().contains('content-type: text/html')) {
        final sep = part.indexOf('\n\n');
        if (sep < 0) continue;
        return _stripTags(_decodeQuotedPrintable(part.substring(sep + 2)));
      }
    }
    return '';
  }

  static List<ImapPdfAttachment> _extractPdfAttachments(
    int uid,
    String subject,
    String rawMime,
  ) {
    final normalized = rawMime.replaceAll('\r\n', '\n');
    final boundaryMatch = RegExp(
      r'boundary="?([^"\r\n;]+)"?',
      caseSensitive: false,
    ).firstMatch(normalized);
    if (boundaryMatch == null) return const [];

    final boundary = '--${boundaryMatch.group(1)!}';
    final parts = normalized.split(boundary);
    final results = <ImapPdfAttachment>[];

    for (final part in parts) {
      final lower = part.toLowerCase();
      if (lower.contains('content-type: multipart/') &&
          part.contains('boundary=')) {
        results.addAll(_extractPdfAttachments(uid, subject, part));
        continue;
      }
      final isPdf =
          lower.contains('application/pdf') ||
          RegExp(
            r'filename="?[^"\n]+\.pdf"?',
            caseSensitive: false,
          ).hasMatch(part);
      if (!isPdf) continue;

      final sep = part.indexOf('\n\n');
      if (sep < 0) continue;
      final headerSection = part.substring(0, sep);
      final bodySection = part.substring(sep + 2).trim();

      final nameMatch = RegExp(
        r'(?:filename|name)="?([^"\r\n;]+\.pdf)"?',
        caseSensitive: false,
      ).firstMatch(headerSection);
      final fileName = nameMatch?.group(1)?.trim() ?? 'statement_$uid.pdf';

      if (!lower.contains('base64')) continue;
      try {
        final cleanB64 = bodySection
            .replaceAll(RegExp(r'\s+'), '')
            .replaceAll(RegExp(r'--$'), '');
        final bytes = Uint8List.fromList(base64.decode(cleanB64));
        if (bytes.length > 100) {
          results.add(
            ImapPdfAttachment(
              uid: uid,
              fileName: fileName,
              subject: subject,
              bytes: bytes,
            ),
          );
        }
      } catch (_) {
        continue;
      }
    }
    return results;
  }

  static String _decodeQuotedPrintable(String input) {
    return input.replaceAll('=\n', '').replaceAllMapped(
      RegExp(r'=([0-9A-Fa-f]{2})'),
      (m) {
        final code = int.tryParse(m.group(1)!, radix: 16);
        return code != null ? String.fromCharCode(code) : m.group(0)!;
      },
    );
  }

  static String _stripTags(String html) {
    return html
        .replaceAll(
          RegExp(r'<style[^>]*>[\s\S]*?</style>', caseSensitive: false),
          ' ',
        )
        .replaceAll(
          RegExp(r'<script[^>]*>[\s\S]*?</script>', caseSensitive: false),
          ' ',
        )
        .replaceAll(RegExp(r'<[^>]+>'), ' ')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}

class _ImapResponse {
  const _ImapResponse({
    required this.ok,
    required this.lines,
    required this.rawBody,
  });

  final bool ok;
  final List<String> lines;
  final String rawBody;
}

class _ImapConnection {
  _ImapConnection(this._socket) {
    _sub = _socket.listen(
      (chunk) {
        _buffer.addAll(chunk);
        _signal();
      },
      onError: (_) {
        _closed = true;
        _signal();
      },
      onDone: () {
        _closed = true;
        _signal();
      },
    );
  }

  final SecureSocket _socket;
  final List<int> _buffer = [];
  StreamSubscription<List<int>>? _sub;
  Completer<void>? _waiter;
  bool _closed = false;
  int _tagSeq = 0;

  void _signal() {
    final w = _waiter;
    _waiter = null;
    if (w != null && !w.isCompleted) w.complete();
  }

  Future<void> _waitForData() async {
    if (_closed) return;
    _waiter = Completer<void>();
    await _waiter!.future.timeout(const Duration(seconds: 25));
  }

  Future<String> readLine() async {
    while (true) {
      for (var i = 0; i < _buffer.length - 1; i++) {
        if (_buffer[i] == 13 && _buffer[i + 1] == 10) {
          final bytes = _buffer.sublist(0, i);
          _buffer.removeRange(0, i + 2);
          return utf8.decode(bytes, allowMalformed: true);
        }
      }
      if (_closed) {
        final rest = utf8.decode(_buffer, allowMalformed: true);
        _buffer.clear();
        return rest;
      }
      await _waitForData();
    }
  }

  Future<_ImapResponse> sendCommand(String command) async {
    _tagSeq++;
    final tag = 'A${_tagSeq.toString().padLeft(4, '0')}';
    _socket.write('$tag $command\r\n');
    await _socket.flush();

    final lines = <String>[];
    final bodyBuf = StringBuffer();

    while (true) {
      final line = await readLine();
      if (line.startsWith('$tag ')) {
        final ok = line
            .substring(tag.length + 1)
            .toUpperCase()
            .startsWith('OK');
        return _ImapResponse(ok: ok, lines: lines, rawBody: bodyBuf.toString());
      }
      lines.add(line);
      bodyBuf.writeln(line);

      // Handle IMAP literal byte counts `{NNN}` accurately for large MIME fetches.
      final litMatch = RegExp(r'\{(\d+)\}$').firstMatch(line);
      if (litMatch != null) {
        final len = int.parse(litMatch.group(1)!);
        final litBytes = await _readExact(len);
        bodyBuf.write(utf8.decode(litBytes, allowMalformed: true));
      }
      if (_closed && _buffer.isEmpty) {
        return _ImapResponse(
          ok: false,
          lines: lines,
          rawBody: bodyBuf.toString(),
        );
      }
    }
  }

  Future<List<int>> _readExact(int count) async {
    while (_buffer.length < count && !_closed) {
      await _waitForData();
    }
    final take = _buffer.length < count ? _buffer.length : count;
    final out = _buffer.sublist(0, take);
    _buffer.removeRange(0, take);
    return out;
  }

  void dispose() {
    _sub?.cancel();
  }
}

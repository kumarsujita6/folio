import 'dart:convert';

import 'package:cryptography/cryptography.dart';

import '../../core/network/network_policy_guard.dart';

/// Offline compatibility with archived mailbox keys. No protocol client.
abstract final class ImapSyncService {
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
    int port = 993,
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
}

import 'dart:typed_data';

import '../skins/card_network.dart';
import '../skins/card_skin.dart';

/// Sanitized NFC card read result -- strictly never holds full PAN or expiry.
class NfcCardResult {
  const NfcCardResult({
    required this.last4,
    required this.network,
    this.suggestedBankName,
    this.suggestedSkinId,
  });

  final String last4;
  final String network;
  final String? suggestedBankName;
  final String? suggestedSkinId;
}

/// Pure-Dart EMV TLV / AID / Track-2 parser enforcing strict in-memory
/// zeroing of full PAN and expiry bytes before returning.
abstract final class EmvApduParser {
  /// Detects the card network strictly from an EMV Application Identifier (AID).
  static String detectNetworkFromAid(String aidHex) {
    final upper = aidHex.trim().toUpperCase();
    if (upper.startsWith('A000000003')) return CardNetwork.visa.displayName;
    if (upper.startsWith('A000000004')) return CardNetwork.mastercard.displayName;
    if (upper.startsWith('A000000524')) return CardNetwork.rupay.displayName;
    if (upper.startsWith('A000000152')) return CardNetwork.dinersClub.displayName;
    if (upper.startsWith('A000000025')) return CardNetwork.amex.displayName;
    return CardNetwork.other.displayName;
  }

  /// Optional in-memory BIN cue helper suggesting bank name for common
  /// Indian issuer prefixes. Returns `null` when unknown.
  static String? suggestBankFromBin(String? bin) {
    if (bin == null || bin.length < 4) return null;
    if (bin.startsWith('4375') ||
        bin.startsWith('4854') ||
        bin.startsWith('4147') ||
        bin.startsWith('5522')) {
      return 'HDFC';
    }
    if (bin.startsWith('4514') || bin.startsWith('5412') || bin.startsWith('5241')) {
      return 'Axis';
    }
    if (bin.startsWith('4315') || bin.startsWith('4628') || bin.startsWith('5326')) {
      return 'ICICI';
    }
    if (bin.startsWith('4726') || bin.startsWith('4100') || bin.startsWith('5497')) {
      return 'SBI';
    }
    if (bin.startsWith('3747') || bin.startsWith('3769') || bin.startsWith('3771')) {
      return 'Amex';
    }
    return null;
  }

  /// Extracts ONLY `{last4, network, suggestedBankName, suggestedSkinId}` from
  /// a raw EMV READ RECORD / GPO APDU byte array (mutable bytes are zeroed
  /// immediately in a `finally` block).
  static NfcCardResult? parseRecordSafely({
    required Uint8List rawApduResponse,
    required String aidHex,
  }) {
    String? last4;
    String? bankSuggestion;
    final network = detectNetworkFromAid(aidHex);

    try {
      final limit = (rawApduResponse.length - 2).clamp(0, rawApduResponse.length);
      _scanTlv(rawApduResponse, 0, limit, (tag, value) {
        if (last4 != null) return;
        if (tag == 0x5A) {
          final digits = _bytesToHex(value).replaceAll(RegExp(r'[Ff]+$'), '');
          if (digits.length >= 12 && RegExp(r'^\d+$').hasMatch(digits)) {
            last4 = digits.substring(digits.length - 4);
            bankSuggestion = suggestBankFromBin(digits.substring(0, 6));
          }
          value.fillRange(0, value.length, 0);
        } else if (tag == 0x57) {
          final hex = _bytesToHex(value);
          final sep = hex.indexOf(RegExp(r'[Dd=]'));
          final digits = sep > 0 ? hex.substring(0, sep) : hex;
          if (digits.length >= 12 && RegExp(r'^\d+$').hasMatch(digits)) {
            last4 = digits.substring(digits.length - 4);
            bankSuggestion = suggestBankFromBin(digits.substring(0, 6));
          }
          value.fillRange(0, value.length, 0);
        }
      });
    } finally {
      // Strict guardrail: never leave raw Track-2 / PAN / expiry bytes in RAM.
      rawApduResponse.fillRange(0, rawApduResponse.length, 0);
    }

    if (last4 == null) return null;
    return NfcCardResult(
      last4: last4!,
      network: network,
      suggestedBankName: bankSuggestion,
      suggestedSkinId: bankSuggestion != null
          ? CardSkins.suggestSkinId(institutionName: bankSuggestion!)
          : null,
    );
  }

  /// Extracts EMV AIDs (`0x4F`) from a SELECT PPSE response.
  static List<String> extractAids(Uint8List ppseResponse) {
    final aids = <String>[];
    final limit = (ppseResponse.length - 2).clamp(0, ppseResponse.length);
    _scanTlv(ppseResponse, 0, limit, (tag, value) {
      if (tag == 0x4F) {
        aids.add(_bytesToHex(value));
      }
    });
    return aids;
  }

  /// Sanitizes a native-channel read envelope, resolving optional BIN cue
  /// strictly in memory and discarding the BIN immediately.
  static NfcCardResult fromRawRead({
    required String last4,
    required String network,
    String? temporaryBin,
  }) {
    final bank = suggestBankFromBin(temporaryBin);
    final normalizedNet = CardNetwork.normalizeLabel(network);
    return NfcCardResult(
      last4: last4.length > 4 ? last4.substring(last4.length - 4) : last4,
      network: normalizedNet,
      suggestedBankName: bank,
      suggestedSkinId:
          bank != null ? CardSkins.suggestSkinId(institutionName: bank) : null,
    );
  }

  static String _bytesToHex(List<int> bytes) {
    final sb = StringBuffer();
    for (final b in bytes) {
      sb.write((b & 0xFF).toRadixString(16).padLeft(2, '0').toUpperCase());
    }
    return sb.toString();
  }

  static void _scanTlv(
    Uint8List data,
    int start,
    int end,
    void Function(int tag, Uint8List value) visitor,
  ) {
    var i = start;
    while (i < end) {
      final b = data[i] & 0xFF;
      if (b == 0x00 || b == 0xFF) {
        i++;
        continue;
      }
      var tag = b;
      final isConstructed = (b & 0x20) != 0;
      i++;
      if ((b & 0x1F) == 0x1F && i < end) {
        tag = (tag << 8) | (data[i] & 0xFF);
        i++;
        if ((tag & 0x80) != 0 && i < end) {
          tag = (tag << 8) | (data[i] & 0xFF);
          i++;
        }
      }
      if (i >= end) break;
      var len = data[i++] & 0xFF;
      if ((len & 0x80) != 0) {
        final numBytes = len & 0x7F;
        if (numBytes == 0 || numBytes > 3 || i + numBytes > end) break;
        len = 0;
        for (var k = 0; k < numBytes; k++) {
          len = (len << 8) | (data[i++] & 0xFF);
        }
      }
      if (len < 0 || i + len > end) break;
      final valEnd = i + len;
      if (isConstructed) {
        _scanTlv(data, i, valEnd, visitor);
      } else {
        final slice = Uint8List.fromList(data.sublist(i, valEnd));
        visitor(tag, slice);
        slice.fillRange(0, slice.length, 0);
      }
      i = valEnd;
    }
  }
}

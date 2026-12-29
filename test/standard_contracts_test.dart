import 'dart:io';
import 'dart:async';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:folio/core/network/network_policy_guard.dart';
import 'package:folio/features/sms/parser/sms_parser.dart';
import 'package:folio/features/updates/app_update_models.dart';
import 'package:folio/features/updates/app_update_service.dart';

class _Client extends Mock implements HttpClient {}

class _Request extends Mock implements HttpClientRequest {}

class _Response extends Mock implements HttpClientResponse {}

class _Headers extends Mock implements HttpHeaders {}

class _Assets extends NetworkPolicyGuard {
  String? hash;
  @override
  Future<String> getGithubAssetText(Uri initialUri) async => hash ?? 'invalid';
  @override
  Future<void> downloadGithubAssetWithCallback({
    required Uri initialUri,
    required bool Function() isCancelled,
    required Future<void> Function(Stream<List<int>>, int) consume,
  }) async {
    await consume(Stream.value([1, 2, 3]), 3);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const issuers = {
    'SBIUPI': 'SBI',
    'IPPB': 'IPPB',
    'HDFCBK': 'HDFC',
    'ICICIB': 'ICICI',
    'AXISBK': 'Axis',
    'KOTAKB': 'Kotak',
    'IDFCFB': 'IDFC',
    'BOBTXN': 'BOB',
    'PNBSMS': 'PNB',
    'CANBNK': 'Canara',
    'UNIONB': 'Union',
    'FEDBNK': 'Federal',
    'AMEX': 'Amex',
    'INDUSB': 'IndusInd',
  };
  for (final i in issuers.entries) {
    test('10 synthetic multiline debit from ${i.value}', () {
      final u = BankSmsParser.parse(
        id: 1,
        sender: 'VM-${i.key}',
        body: 'Sent Rs.1,25,000.75\nFrom A/c *0001 To DEMO On 23/12/26 Ref 000000000001',
        dateMs: DateTime(2026, 12, 23, 12).millisecondsSinceEpoch,
      );
      expect(u?.bankName, i.value);
      expect(u?.amount, 125000.75);
      expect(u?.matchTail, '0001');
    });
  }
  const base =
      'https://github.com/kumarsujita6/folio/releases/download/v3.0.0/Folio-v3.0.0.apk';
  test(
    '16 rejects offsite redirects before a second GET and uses generic headers',
    () async {
      final client = _Client(),
          req = _Request(),
          res = _Response(),
          headers = _Headers(),
          reply = _Headers();
      final url = Uri.parse(base);
      when(() => client.getUrl(url)).thenAnswer((_) async => req);
      when(() => req.headers).thenReturn(headers);
      when(() => req.close()).thenAnswer((_) async => res);
      when(() => res.statusCode).thenReturn(302);
      when(() => res.headers).thenReturn(reply);
      when(() => res.drain<void>()).thenAnswer((_) async {});
      when(() => reply.value(HttpHeaders.locationHeader))
          .thenReturn('https://example.invalid/escape');
      await expectLater(
        NetworkPolicyGuard().openGithubAssetStream(
          client: client,
          initialUri: url,
        ),
        throwsA(isA<NetworkPolicyException>()),
      );
      verify(() => client.getUrl(url)).called(1);
      verifyNever(() => client.postUrl(url));
      verify(() => req.followRedirects = false).called(1);
      verify(() => headers.set(HttpHeaders.userAgentHeader, 'Folio-Android'))
          .called(1);
      verifyNoMoreInteractions(headers);
    },
  );
  test('16 mandatory paired hash, corrupt digest, package rejection, verified success', () async {
    final dir = await Directory.systemTemp.createTemp('folio-synthetic-');
    const channel = MethodChannel('com.folio.finance/app_updater');
    var valid = false, checked = 0;
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'getUpdatesCacheDir') return dir.path;
      if (call.method == 'verifyApk') {
        checked++;
        expect(call.arguments['version'], '3.0.0');
        return valid;
      }
      throw StateError('Unexpected method');
    });
    addTearDown(() async {
      messenger.setMockMethodCallHandler(channel, null);
      await dir.delete(recursive: true);
    });
    final fake = _Assets();
    Future<DownloadedUpdateResult> load(String? digest) =>
        AppUpdateService(policyGuard: fake).downloadAndVerify(
          info: AppUpdateInfo(
            tagName: 'v3.0.0',
            version: const SemVer(3, 0, 0),
            releaseNotes: '',
            apkFileName: 'Folio-v3.0.0.apk',
            apkDownloadUrl: base,
            apkSizeBytes: 3,
            sha256DownloadUrl: digest,
          ),
          cancelToken: UpdateCancelToken(),
          onProgress: (a, b) {},
        );

    const pair = '$base.sha256';
    for (final url in [null, '$base.bad', pair]) {
      await expectLater(load(url), throwsA(isA<AppUpdateException>()));
    }
    fake.hash = '0' * 64;
    await expectLater(load(pair), throwsA(isA<AppUpdateException>()));
    expect(checked, 0);
    fake.hash = (await Sha256().hash([1, 2, 3])).bytes
        .map((n) => n.toRadixString(16).padLeft(2, '0'))
        .join();
    await expectLater(load(pair), throwsA(isA<AppUpdateException>()));
    expect(checked, 1);
    expect(dir.listSync(), isEmpty);
    valid = true;
    expect((await load(pair)).checksumVerified, isTrue);
  });
}

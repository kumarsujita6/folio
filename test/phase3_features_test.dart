import 'dart:convert';

import 'package:drift/drift.dart' hide Column, isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:folio/core/services/notification_service.dart';
import 'package:folio/core/services/platform_channel_service.dart';
import 'package:folio/core/services/settings_service.dart';
import 'package:folio/data/db/app_database.dart';
import 'package:folio/data/providers/folio_providers.dart';
import 'package:folio/features/ai/privacy/financial_anonymizer.dart';
import 'package:folio/features/cards/nfc/emv_apdu_parser.dart';
import 'package:folio/features/cards/screens/cards_home_screen.dart';
import 'package:folio/features/cards/skins/card_network.dart';
import 'package:folio/features/cards/skins/card_skin.dart';
import 'package:folio/features/cards/skins/network_badge_widget.dart';
import 'package:folio/features/cards/upi/upi_quick_pay_service.dart';
import 'package:folio/features/sms/parser/sms_models.dart';
import 'package:folio/features/sms/parser/sms_parser.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

class _FakeSettingsService extends SettingsService {
  @override
  Future<ThemeMode> readThemeMode() async => ThemeMode.dark;
  @override
  Future<bool> readBiometricEnabled() async => false;
  @override
  Future<bool> readRemindersEnabled() async => false;
  @override
  Future<bool> readAiEnabled() async => false;
  @override
  Future<String?> readGeminiApiKey() async => null;
  @override
  Future<String> readGeminiModel() async => SettingsService.defaultGeminiModel;
  @override
  Future<bool> readPersistAiChat() async => false;
  @override
  Future<bool> readSmsSyncEnabled() async => false;
}

class _FakePlatformService extends PlatformChannelService {
  @override
  Future<bool> getAllowScreenshots() async => false;
  @override
  Future<String> getNfcStatus() async => 'unavailable';
  @override
  Future<List<UpiAppInfo>> getInstalledUpiApps() async => const [];
  @override
  Future<bool> hasSmsPermission() async => false;
}

void main() {
  group('Diners Club & NetworkBadgeWidget', () {
    test('orders networks canonically and normalizes legacy Diners aliases', () {
      expect(kCardNetworks, [
        'Visa',
        'Mastercard',
        'RuPay',
        'Diners Club',
        'Amex',
        'Other',
      ]);
      expect(CardNetwork.normalizeLabel('diners'), 'Diners Club');
      expect(CardNetwork.normalizeLabel('diners_club'), 'Diners Club');
      expect(CardNetwork.normalizeLabel('Diners Club'), 'Diners Club');
    });

    testWidgets('renders all 6 vector network emblems across dark and light skins', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                for (final net in kCardNetworks) ...[
                  NetworkBadgeWidget(network: net, skin: CardSkins.brushedObsidian),
                  NetworkBadgeWidget(
                    network: net,
                    skin: CardSkins.arcticSilver,
                    compact: true,
                  ),
                ],
              ],
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('DINERS'), findsOneWidget);
      expect(find.text('CLUB'), findsOneWidget);
    });
  });

  group('CardsHomeScreen vertical scroll regression', () {
    testWidgets('dragging vertically directly on hero card scrolls the page cleanly', (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final db = AppDatabase.forTesting(NativeDatabase.memory());

      for (var i = 0; i < 4; i++) {
        await db.into(db.creditCards).insert(
              CreditCardsCompanion.insert(
                bankName: i == 0 ? 'HDFC' : 'Axis',
                cardName: i == 0 ? 'Diners Black' : 'Card $i',
                network: Value(i == 0 ? 'Diners Club' : 'Visa'),
                last4: '468$i',
                statementDay: 10,
                dueDay: 25,
                totalDue: const Value(12500),
                minDue: const Value(650),
                sortOrder: Value(i),
              ),
            );
      }

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            settingsServiceProvider.overrideWithValue(_FakeSettingsService()),
            platformChannelProvider.overrideWithValue(_FakePlatformService()),
            notificationServiceProvider.overrideWithValue(NotificationService()),
          ],
          child: const MaterialApp(
            home: CardsHomeScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final listFinder = find.byType(ListView).first;
      final scrollable = tester.state<ScrollableState>(
        find.descendant(of: listFinder, matching: find.byType(Scrollable)).first,
      );
      final before = scrollable.position.pixels;

      // Drag upward starting directly over the center of the hero card.
      // ProceduralCardWidget is wrapped in IgnorePointer by design so pointer
      // drags hit StackedCardDeck / parent ListView directly.
      final heroCardCenter = tester.getCenter(find.text('Diners Black').first);
      await tester.dragFrom(heroCardCenter, const Offset(0, -260));
      await tester.pumpAndSettle();

      expect(scrollable.position.pixels, greaterThan(before + 40));
      expect(tester.takeException(), isNull);

      // Unmount ProviderScope and let Drift cancel watch() streams in FakeAsync
      // before closing the in-memory database (otherwise close() awaits them).
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await db.close();
    });
  });

  group('EmvApduParser (NFC strict zero-PAN guardrail)', () {
    test('extracts last4, network & bank suggestion and zeroes raw APDU bytes', () {
      // Tag 57 (Track 2 Equivalent): 4375123456784682D29122011234567890F
      final raw = Uint8List.fromList([
        0x70, 0x15, // Record template (21 bytes)
        0x57, 0x13, // Track 2 Equivalent (19 bytes -> truncated to 16 bytes for fixture)
        0x43, 0x75, 0x12, 0x34, 0x56, 0x78, 0x46, 0x82,
        0xD2, 0x91, 0x22, 0x01, 0x00, 0x00, 0x00, 0x00,
        0x00, 0x00, 0x0F,
        0x90, 0x00, // SW1 SW2 OK
      ]);

      final result = EmvApduParser.parseRecordSafely(
        rawApduResponse: raw,
        aidHex: 'A0000000031010',
      );

      expect(result, isNotNull);
      expect(result!.last4, '4682');
      expect(result.network, 'Visa');
      expect(result.suggestedBankName, 'HDFC');
      // Entire input APDU byte array must be wiped to zero!
      expect(raw.every((b) => b == 0), isTrue);
    });

    test('detects Diners Club, RuPay, Mastercard & Amex AIDs', () {
      expect(EmvApduParser.detectNetworkFromAid('A0000001523010'), 'Diners Club');
      expect(EmvApduParser.detectNetworkFromAid('A0000005241010'), 'RuPay');
      expect(EmvApduParser.detectNetworkFromAid('A0000000041010'), 'Mastercard');
      expect(EmvApduParser.detectNetworkFromAid('A0000000250108'), 'Amex');
    });
  });

  group('UpiQuickPayService', () {
    test('builds exact upi://pay URI and restricts auto-templates to last-4 issuers', () {
      final uri = UpiQuickPayService.buildUpiUri(
        vpa: 'CC.9198765432104682@axisbank',
        payeeName: 'Axis',
        amount: 26800.50,
        last4: '4682',
      );
      expect(uri.scheme, 'upi');
      expect(uri.host, 'pay');
      expect(uri.queryParameters['pa'], 'CC.9198765432104682@axisbank');
      expect(uri.queryParameters['am'], '26800.50');
      expect(uri.queryParameters['cu'], 'INR');
      expect(uri.queryParameters['tn'], 'Card Bill 4682');

      expect(
        UpiQuickPayService.suggestLast4Template(
          bankName: 'Axis',
          last4: '7194',
          mobile10Digits: '9876543210',
        ),
        'CC.9198765432107194@axisbank',
      );
      expect(
        UpiQuickPayService.suggestLast4Template(
          bankName: 'ICICI',
          last4: '5510',
          mobile10Digits: '9876543210',
        ),
        'ccpay.55109876543210@icici',
      );
      // Must NOT auto-generate templates for SBI, IDFC, Amex, or HDFC
      expect(
        UpiQuickPayService.suggestLast4Template(
          bankName: 'HDFC',
          last4: '4682',
          mobile10Digits: '9876543210',
        ),
        isNull,
      );
      expect(
        UpiQuickPayService.suggestLast4Template(
          bankName: 'SBI',
          last4: '8823',
          mobile10Digits: '9876543210',
        ),
        isNull,
      );
      expect(UpiQuickPayService.validateVpa('invalid-vpa'), isNotNull);
      expect(UpiQuickPayService.validateVpa('ccpay.55109876543210@icici'), isNull);
    });
  });

  group('FinancialAnonymizer', () {
    test('strips PII, last-4 digits, VPAs, PDF passwords & account names', () {
      final now = DateTime(2026, 12, 21);
      final snapshot = FinancialAnonymizer.buildAnonymizedSnapshot(
        cards: [
          CreditCardEntry(
            id: 1,
            bankName: 'HDFC SECRET BANK',
            cardName: 'My Personal Infinia',
            network: 'Diners Club',
            last4: '4682',
            creditLimit: 500000,
            statementDay: 15,
            dueDay: 4,
            totalDue: 48250,
            minDue: 2410,
            paidAmount: 0,
            isPaidThisCycle: false,
            skinId: 'brushed_obsidian',
            sortOrder: 0,
            pdfPassword: 'SUPER_SECRET_PASSWORD',
            billPayVpa: 'secret.vpa@axisbank',
            preferredUpiPackage: 'com.google.android.apps.nbu.paisa.user',
            createdAt: now,
          ),
        ],
        loans: [
          LoanEntry(
            id: 1,
            lenderName: 'Private Mortgage Lender',
            loanName: '123 Main Street Flat',
            loanType: 'Home',
            emiAmount: 42500,
            emiDay: 5,
            totalEmis: 240,
            paidEmis: 40,
            linkedBankAccountId: 1,
            isPaidThisMonth: false,
            skinId: 'midnight_cyber',
            createdAt: now,
          ),
        ],
        banks: [
          BankAccountEntry(
            id: 1,
            bankName: 'State Bank Secret',
            accountNickname: 'Rahul Salary Acct',
            accountType: 'Salary',
            last4: '9034',
            currentBalance: 140000,
            skinId: 'oceanic_slate',
            updatedAt: now,
          ),
        ],
        statements: [
          StatementEntry(
            id: 1,
            cardId: 1,
            billingMonth: '2026-12',
            statementDate: now,
            dueDate: now.add(const Duration(days: 15)),
            totalDue: 48250,
            minDue: 2410,
            totalSpend: 48250,
            totalCredits: 0,
            totalFees: 520,
            parsedAt: now,
          ),
        ],
        transactions: [
          StatementTransactionEntry(
            id: 1,
            statementId: 1,
            cardId: 1,
            txDate: now,
            merchant: 'SWIGGY 42 MG ROAD',
            amount: 850,
            isCredit: false,
            category: 'Food & Dining',
            isFlaggedFee: false,
            flagReason: '',
          ),
        ],
      );

      final encoded = jsonEncode(snapshot);
      expect(encoded.contains('4682'), isFalse);
      expect(encoded.contains('9034'), isFalse);
      expect(encoded.contains('SUPER_SECRET_PASSWORD'), isFalse);
      expect(encoded.contains('secret.vpa@axisbank'), isFalse);
      expect(encoded.contains('Rahul'), isFalse);
      expect(encoded.contains('123 Main Street'), isFalse);
      expect(encoded.contains('SWIGGY'), isFalse);
      expect(encoded.contains('Card A'), isTrue);
      expect(encoded.contains('Loan 1'), isTrue);
      expect(encoded.contains('Food & Dining'), isTrue);

      final scrubbed = FinancialAnonymizer.scrubText(
        'Check my VPA cc.919876543210@axisbank and card \u2022\u2022 4682 phone 9876543210',
      );
      expect(scrubbed.contains('@axisbank'), isFalse);
      expect(scrubbed.contains('4682'), isFalse);
      expect(scrubbed.contains('9876543210'), isFalse);
    });
  });

  group('BankSmsParser (Indian bank fixtures)', () {
    test('parses HDFC credit card bill due alert', () {
      final update = BankSmsParser.parse(
        id: 10,
        sender: 'VM-HDFCBK',
        body:
            'Your HDFC Bank Credit Card ending 4682 statement is generated. Total Amount Due: Rs. 48,250.00. Min Amt Due: Rs. 2,410.00. Due on 04/01/2027.',
        dateMs: 1700000000000,
      );
      expect(update, isNotNull);
      expect(update!.type, SmsUpdateType.cardBillDue);
      expect(update.bankName, 'HDFC');
      expect(update.last4, '4682');
      expect(update.amount, 48250.0);
      expect(update.minDue, 2410.0);
      expect(update.dueDay, 4);
    });

    test('parses Axis payment confirmation alert', () {
      final update = BankSmsParser.parse(
        id: 11,
        sender: 'AD-AXISBK',
        body:
            'Thank you! Payment of INR 26,800.00 received towards your Axis Bank Credit Card ending 7194.',
        dateMs: 1700000001000,
      );
      expect(update, isNotNull);
      expect(update!.type, SmsUpdateType.paymentConfirmation);
      expect(update.bankName, 'Axis');
      expect(update.last4, '7194');
      expect(update.amount, 26800.0);
    });

    test('parses SBI loan EMI alert and ICICI balance alert while skipping OTPs', () {
      final emi = BankSmsParser.parse(
        id: 12,
        sender: 'VK-SBILN',
        body:
            'Dear customer, EMI of Rs 18,900.00 will be debited via NACH on 10/01/2027.',
        dateMs: 1700000002000,
      );
      expect(emi, isNotNull);
      expect(emi!.type, SmsUpdateType.loanEmiDue);
      expect(emi.amount, 18900.0);

      final bal = BankSmsParser.parse(
        id: 13,
        sender: 'TM-ICICIB',
        body:
            'ICICI Bank Acct XX5510 debited Rs 500.00. Avl Bal: INR 84,250.50.',
        dateMs: 1700000003000,
      );
      expect(bal, isNotNull);
      expect(bal!.type, SmsUpdateType.bankBalance);
      expect(bal.availableBalance, 84250.50);
      expect(bal.last4, '5510');

      final otp = BankSmsParser.parse(
        id: 14,
        sender: 'VM-HDFCBK',
        body: 'Your OTP for HDFC card ending 4682 is 123456. Do not share.',
        dateMs: 1700000004000,
      );
      expect(otp, isNull);
    });
  });

  group('AppDatabase migration v2 -> v3', () {
    test('preserves v2 cards, statements & transactions while adding UPI/AI/SMS tables', () async {
      final rawDb = sql.sqlite3.openInMemory();
      rawDb.execute('''
        CREATE TABLE credit_cards (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          bank_name TEXT NOT NULL,
          card_name TEXT NOT NULL,
          network TEXT NOT NULL DEFAULT 'Visa',
          last4 TEXT NOT NULL,
          credit_limit REAL NOT NULL DEFAULT 0,
          statement_day INTEGER NOT NULL,
          due_day INTEGER NOT NULL,
          total_due REAL NOT NULL DEFAULT 0,
          min_due REAL NOT NULL DEFAULT 0,
          paid_amount REAL NOT NULL DEFAULT 0,
          is_paid_this_cycle INTEGER NOT NULL DEFAULT 0,
          skin_id TEXT NOT NULL DEFAULT 'midnight_cyber',
          sort_order INTEGER NOT NULL DEFAULT 0,
          pdf_password TEXT,
          created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER))
        );
      ''');
      rawDb.execute('''
        CREATE TABLE bank_accounts (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          bank_name TEXT NOT NULL,
          account_nickname TEXT NOT NULL,
          account_type TEXT NOT NULL DEFAULT 'Savings',
          last4 TEXT NOT NULL,
          current_balance REAL NOT NULL DEFAULT 0,
          skin_id TEXT NOT NULL DEFAULT 'oceanic_slate',
          updated_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER))
        );
      ''');
      rawDb.execute('''
        CREATE TABLE loans (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          lender_name TEXT NOT NULL,
          loan_name TEXT NOT NULL,
          loan_type TEXT NOT NULL DEFAULT 'Personal',
          emi_amount REAL NOT NULL DEFAULT 0,
          emi_day INTEGER NOT NULL,
          total_emis INTEGER NOT NULL,
          paid_emis INTEGER NOT NULL DEFAULT 0,
          linked_bank_account_id INTEGER REFERENCES bank_accounts (id) ON DELETE SET NULL,
          is_paid_this_month INTEGER NOT NULL DEFAULT 0,
          skin_id TEXT NOT NULL DEFAULT 'brushed_obsidian',
          created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER))
        );
      ''');
      rawDb.execute('''
        CREATE TABLE payment_history (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          entity_type TEXT NOT NULL,
          entity_id INTEGER NOT NULL,
          amount REAL NOT NULL,
          paid_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)),
          note TEXT NOT NULL DEFAULT ''
        );
      ''');
      rawDb.execute('''
        CREATE TABLE statements (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          card_id INTEGER NOT NULL REFERENCES credit_cards (id) ON DELETE CASCADE,
          billing_month TEXT NOT NULL,
          statement_date INTEGER NOT NULL,
          due_date INTEGER NOT NULL,
          total_due REAL NOT NULL DEFAULT 0,
          min_due REAL NOT NULL DEFAULT 0,
          total_spend REAL NOT NULL DEFAULT 0,
          total_credits REAL NOT NULL DEFAULT 0,
          total_fees REAL NOT NULL DEFAULT 0,
          parsed_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER))
        );
      ''');
      rawDb.execute('''
        CREATE TABLE statement_transactions (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          statement_id INTEGER NOT NULL REFERENCES statements (id) ON DELETE CASCADE,
          card_id INTEGER NOT NULL REFERENCES credit_cards (id) ON DELETE CASCADE,
          tx_date INTEGER NOT NULL,
          merchant TEXT NOT NULL,
          amount REAL NOT NULL,
          is_credit INTEGER NOT NULL DEFAULT 0,
          category TEXT NOT NULL DEFAULT 'Other',
          is_flagged_fee INTEGER NOT NULL DEFAULT 0,
          flag_reason TEXT NOT NULL DEFAULT ''
        );
      ''');
      rawDb.execute('''
        INSERT INTO credit_cards (bank_name, card_name, network, last4, statement_day, due_day, total_due, pdf_password)
        VALUES ('HDFC', 'Diners Black', 'Diners Club', '6420', 15, 5, 16400, 'AMIT1408');
      ''');
      rawDb.execute('''
        INSERT INTO statements (card_id, billing_month, statement_date, due_date, total_due, total_spend)
        VALUES (1, '2026-12', 1765756800, 1767571200, 16400, 16400);
      ''');
      rawDb.execute('PRAGMA user_version = 2;');

      final db = AppDatabase.forTesting(NativeDatabase.opened(rawDb));
      addTearDown(() async => db.close());

      final card = (await db.select(db.creditCards).get()).single;
      expect(card.network, 'Diners Club');
      expect(card.pdfPassword, 'AMIT1408');
      expect(card.billPayVpa, isNull);
      expect(card.preferredUpiPackage, isNull);
      expect((await db.select(db.statements).get()).length, 1);

      await db.into(db.aiMessages).insert(
            AiMessagesCompanion.insert(role: 'user', content: 'Hello'),
          );
      await db.into(db.smsSyncCheckpoints).insert(
            SmsSyncCheckpointsCompanion.insert(
              lastSmsDateMs: const Value(1700000000000),
              lastSmsId: const Value(42),
            ),
          );

      expect((await db.select(db.aiMessages).get()).length, 1);
      expect((await db.select(db.smsSyncCheckpoints).get()).single.lastSmsId, 42);
    });
  });
}

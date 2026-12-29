// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $BankAccountsTable extends BankAccounts
    with TableInfo<$BankAccountsTable, BankAccountEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BankAccountsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _balanceKnownMeta = const VerificationMeta(
    'balanceKnown',
  );
  @override
  late final GeneratedColumn<bool> balanceKnown = GeneratedColumn<bool>(
    'balance_known',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("balance_known" IN (0, 1))',
    ),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _bankNameMeta = const VerificationMeta(
    'bankName',
  );
  @override
  late final GeneratedColumn<String> bankName = GeneratedColumn<String>(
    'bank_name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 80,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountNicknameMeta = const VerificationMeta(
    'accountNickname',
  );
  @override
  late final GeneratedColumn<String> accountNickname = GeneratedColumn<String>(
    'account_nickname',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 80,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountTypeMeta = const VerificationMeta(
    'accountType',
  );
  @override
  late final GeneratedColumn<String> accountType = GeneratedColumn<String>(
    'account_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Savings'),
  );
  static const VerificationMeta _last4Meta = const VerificationMeta('last4');
  @override
  late final GeneratedColumn<String> last4 = GeneratedColumn<String>(
    'last4',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 4,
      maxTextLength: 4,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<double, int> currentBalance =
      GeneratedColumn<int>(
        'current_balance',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      ).withConverter<double>($BankAccountsTable.$convertercurrentBalance);
  static const VerificationMeta _balanceUpdatedAtMeta = const VerificationMeta(
    'balanceUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> balanceUpdatedAt =
      GeneratedColumn<DateTime>(
        'balance_updated_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
        defaultValue: currentDateAndTime,
      );
  static const VerificationMeta _lastBalanceSourceMeta = const VerificationMeta(
    'lastBalanceSource',
  );
  @override
  late final GeneratedColumn<String> lastBalanceSource =
      GeneratedColumn<String>(
        'last_balance_source',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('manual'),
      );
  static const VerificationMeta _skinIdMeta = const VerificationMeta('skinId');
  @override
  late final GeneratedColumn<String> skinId = GeneratedColumn<String>(
    'skin_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('oceanic_slate'),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    balanceKnown,
    id,
    bankName,
    accountNickname,
    accountType,
    last4,
    currentBalance,
    balanceUpdatedAt,
    lastBalanceSource,
    skinId,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bank_accounts';
  @override
  VerificationContext validateIntegrity(
    Insertable<BankAccountEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('balance_known')) {
      context.handle(
        _balanceKnownMeta,
        balanceKnown.isAcceptableOrUnknown(
          data['balance_known']!,
          _balanceKnownMeta,
        ),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('bank_name')) {
      context.handle(
        _bankNameMeta,
        bankName.isAcceptableOrUnknown(data['bank_name']!, _bankNameMeta),
      );
    } else if (isInserting) {
      context.missing(_bankNameMeta);
    }
    if (data.containsKey('account_nickname')) {
      context.handle(
        _accountNicknameMeta,
        accountNickname.isAcceptableOrUnknown(
          data['account_nickname']!,
          _accountNicknameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_accountNicknameMeta);
    }
    if (data.containsKey('account_type')) {
      context.handle(
        _accountTypeMeta,
        accountType.isAcceptableOrUnknown(
          data['account_type']!,
          _accountTypeMeta,
        ),
      );
    }
    if (data.containsKey('last4')) {
      context.handle(
        _last4Meta,
        last4.isAcceptableOrUnknown(data['last4']!, _last4Meta),
      );
    } else if (isInserting) {
      context.missing(_last4Meta);
    }
    if (data.containsKey('balance_updated_at')) {
      context.handle(
        _balanceUpdatedAtMeta,
        balanceUpdatedAt.isAcceptableOrUnknown(
          data['balance_updated_at']!,
          _balanceUpdatedAtMeta,
        ),
      );
    }
    if (data.containsKey('last_balance_source')) {
      context.handle(
        _lastBalanceSourceMeta,
        lastBalanceSource.isAcceptableOrUnknown(
          data['last_balance_source']!,
          _lastBalanceSourceMeta,
        ),
      );
    }
    if (data.containsKey('skin_id')) {
      context.handle(
        _skinIdMeta,
        skinId.isAcceptableOrUnknown(data['skin_id']!, _skinIdMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BankAccountEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BankAccountEntry(
      balanceKnown: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}balance_known'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      bankName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bank_name'],
      )!,
      accountNickname: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_nickname'],
      )!,
      accountType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_type'],
      )!,
      last4: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last4'],
      )!,
      currentBalance: $BankAccountsTable.$convertercurrentBalance.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}current_balance'],
        )!,
      ),
      balanceUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}balance_updated_at'],
      )!,
      lastBalanceSource: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_balance_source'],
      )!,
      skinId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}skin_id'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $BankAccountsTable createAlias(String alias) {
    return $BankAccountsTable(attachedDatabase, alias);
  }

  static TypeConverter<double, int> $convertercurrentBalance =
      const PaiseConverter();
}

class BankAccountEntry extends DataClass
    implements Insertable<BankAccountEntry> {
  final bool? balanceKnown;
  final int id;
  final String bankName;
  final String accountNickname;
  final String accountType;
  final String last4;
  final double currentBalance;
  final DateTime balanceUpdatedAt;
  final String lastBalanceSource;
  final String skinId;
  final DateTime updatedAt;
  const BankAccountEntry({
    this.balanceKnown,
    required this.id,
    required this.bankName,
    required this.accountNickname,
    required this.accountType,
    required this.last4,
    required this.currentBalance,
    required this.balanceUpdatedAt,
    required this.lastBalanceSource,
    required this.skinId,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || balanceKnown != null) {
      map['balance_known'] = Variable<bool>(balanceKnown);
    }
    map['id'] = Variable<int>(id);
    map['bank_name'] = Variable<String>(bankName);
    map['account_nickname'] = Variable<String>(accountNickname);
    map['account_type'] = Variable<String>(accountType);
    map['last4'] = Variable<String>(last4);
    {
      map['current_balance'] = Variable<int>(
        $BankAccountsTable.$convertercurrentBalance.toSql(currentBalance),
      );
    }
    map['balance_updated_at'] = Variable<DateTime>(balanceUpdatedAt);
    map['last_balance_source'] = Variable<String>(lastBalanceSource);
    map['skin_id'] = Variable<String>(skinId);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  BankAccountsCompanion toCompanion(bool nullToAbsent) {
    return BankAccountsCompanion(
      balanceKnown: balanceKnown == null && nullToAbsent
          ? const Value.absent()
          : Value(balanceKnown),
      id: Value(id),
      bankName: Value(bankName),
      accountNickname: Value(accountNickname),
      accountType: Value(accountType),
      last4: Value(last4),
      currentBalance: Value(currentBalance),
      balanceUpdatedAt: Value(balanceUpdatedAt),
      lastBalanceSource: Value(lastBalanceSource),
      skinId: Value(skinId),
      updatedAt: Value(updatedAt),
    );
  }

  factory BankAccountEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BankAccountEntry(
      balanceKnown: serializer.fromJson<bool?>(json['balanceKnown']),
      id: serializer.fromJson<int>(json['id']),
      bankName: serializer.fromJson<String>(json['bankName']),
      accountNickname: serializer.fromJson<String>(json['accountNickname']),
      accountType: serializer.fromJson<String>(json['accountType']),
      last4: serializer.fromJson<String>(json['last4']),
      currentBalance: serializer.fromJson<double>(json['currentBalance']),
      balanceUpdatedAt: serializer.fromJson<DateTime>(json['balanceUpdatedAt']),
      lastBalanceSource: serializer.fromJson<String>(json['lastBalanceSource']),
      skinId: serializer.fromJson<String>(json['skinId']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'balanceKnown': serializer.toJson<bool?>(balanceKnown),
      'id': serializer.toJson<int>(id),
      'bankName': serializer.toJson<String>(bankName),
      'accountNickname': serializer.toJson<String>(accountNickname),
      'accountType': serializer.toJson<String>(accountType),
      'last4': serializer.toJson<String>(last4),
      'currentBalance': serializer.toJson<double>(currentBalance),
      'balanceUpdatedAt': serializer.toJson<DateTime>(balanceUpdatedAt),
      'lastBalanceSource': serializer.toJson<String>(lastBalanceSource),
      'skinId': serializer.toJson<String>(skinId),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  BankAccountEntry copyWith({
    Value<bool?> balanceKnown = const Value.absent(),
    int? id,
    String? bankName,
    String? accountNickname,
    String? accountType,
    String? last4,
    double? currentBalance,
    DateTime? balanceUpdatedAt,
    String? lastBalanceSource,
    String? skinId,
    DateTime? updatedAt,
  }) => BankAccountEntry(
    balanceKnown: balanceKnown.present ? balanceKnown.value : this.balanceKnown,
    id: id ?? this.id,
    bankName: bankName ?? this.bankName,
    accountNickname: accountNickname ?? this.accountNickname,
    accountType: accountType ?? this.accountType,
    last4: last4 ?? this.last4,
    currentBalance: currentBalance ?? this.currentBalance,
    balanceUpdatedAt: balanceUpdatedAt ?? this.balanceUpdatedAt,
    lastBalanceSource: lastBalanceSource ?? this.lastBalanceSource,
    skinId: skinId ?? this.skinId,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  BankAccountEntry copyWithCompanion(BankAccountsCompanion data) {
    return BankAccountEntry(
      balanceKnown: data.balanceKnown.present
          ? data.balanceKnown.value
          : this.balanceKnown,
      id: data.id.present ? data.id.value : this.id,
      bankName: data.bankName.present ? data.bankName.value : this.bankName,
      accountNickname: data.accountNickname.present
          ? data.accountNickname.value
          : this.accountNickname,
      accountType: data.accountType.present
          ? data.accountType.value
          : this.accountType,
      last4: data.last4.present ? data.last4.value : this.last4,
      currentBalance: data.currentBalance.present
          ? data.currentBalance.value
          : this.currentBalance,
      balanceUpdatedAt: data.balanceUpdatedAt.present
          ? data.balanceUpdatedAt.value
          : this.balanceUpdatedAt,
      lastBalanceSource: data.lastBalanceSource.present
          ? data.lastBalanceSource.value
          : this.lastBalanceSource,
      skinId: data.skinId.present ? data.skinId.value : this.skinId,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BankAccountEntry(')
          ..write('balanceKnown: $balanceKnown, ')
          ..write('id: $id, ')
          ..write('bankName: $bankName, ')
          ..write('accountNickname: $accountNickname, ')
          ..write('accountType: $accountType, ')
          ..write('last4: $last4, ')
          ..write('currentBalance: $currentBalance, ')
          ..write('balanceUpdatedAt: $balanceUpdatedAt, ')
          ..write('lastBalanceSource: $lastBalanceSource, ')
          ..write('skinId: $skinId, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    balanceKnown,
    id,
    bankName,
    accountNickname,
    accountType,
    last4,
    currentBalance,
    balanceUpdatedAt,
    lastBalanceSource,
    skinId,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BankAccountEntry &&
          other.balanceKnown == this.balanceKnown &&
          other.id == this.id &&
          other.bankName == this.bankName &&
          other.accountNickname == this.accountNickname &&
          other.accountType == this.accountType &&
          other.last4 == this.last4 &&
          other.currentBalance == this.currentBalance &&
          other.balanceUpdatedAt == this.balanceUpdatedAt &&
          other.lastBalanceSource == this.lastBalanceSource &&
          other.skinId == this.skinId &&
          other.updatedAt == this.updatedAt);
}

class BankAccountsCompanion extends UpdateCompanion<BankAccountEntry> {
  final Value<bool?> balanceKnown;
  final Value<int> id;
  final Value<String> bankName;
  final Value<String> accountNickname;
  final Value<String> accountType;
  final Value<String> last4;
  final Value<double> currentBalance;
  final Value<DateTime> balanceUpdatedAt;
  final Value<String> lastBalanceSource;
  final Value<String> skinId;
  final Value<DateTime> updatedAt;
  const BankAccountsCompanion({
    this.balanceKnown = const Value.absent(),
    this.id = const Value.absent(),
    this.bankName = const Value.absent(),
    this.accountNickname = const Value.absent(),
    this.accountType = const Value.absent(),
    this.last4 = const Value.absent(),
    this.currentBalance = const Value.absent(),
    this.balanceUpdatedAt = const Value.absent(),
    this.lastBalanceSource = const Value.absent(),
    this.skinId = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  BankAccountsCompanion.insert({
    this.balanceKnown = const Value.absent(),
    this.id = const Value.absent(),
    required String bankName,
    required String accountNickname,
    this.accountType = const Value.absent(),
    required String last4,
    this.currentBalance = const Value.absent(),
    this.balanceUpdatedAt = const Value.absent(),
    this.lastBalanceSource = const Value.absent(),
    this.skinId = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : bankName = Value(bankName),
       accountNickname = Value(accountNickname),
       last4 = Value(last4);
  static Insertable<BankAccountEntry> custom({
    Expression<bool>? balanceKnown,
    Expression<int>? id,
    Expression<String>? bankName,
    Expression<String>? accountNickname,
    Expression<String>? accountType,
    Expression<String>? last4,
    Expression<int>? currentBalance,
    Expression<DateTime>? balanceUpdatedAt,
    Expression<String>? lastBalanceSource,
    Expression<String>? skinId,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (balanceKnown != null) 'balance_known': balanceKnown,
      if (id != null) 'id': id,
      if (bankName != null) 'bank_name': bankName,
      if (accountNickname != null) 'account_nickname': accountNickname,
      if (accountType != null) 'account_type': accountType,
      if (last4 != null) 'last4': last4,
      if (currentBalance != null) 'current_balance': currentBalance,
      if (balanceUpdatedAt != null) 'balance_updated_at': balanceUpdatedAt,
      if (lastBalanceSource != null) 'last_balance_source': lastBalanceSource,
      if (skinId != null) 'skin_id': skinId,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  BankAccountsCompanion copyWith({
    Value<bool?>? balanceKnown,
    Value<int>? id,
    Value<String>? bankName,
    Value<String>? accountNickname,
    Value<String>? accountType,
    Value<String>? last4,
    Value<double>? currentBalance,
    Value<DateTime>? balanceUpdatedAt,
    Value<String>? lastBalanceSource,
    Value<String>? skinId,
    Value<DateTime>? updatedAt,
  }) {
    return BankAccountsCompanion(
      balanceKnown: balanceKnown ?? this.balanceKnown,
      id: id ?? this.id,
      bankName: bankName ?? this.bankName,
      accountNickname: accountNickname ?? this.accountNickname,
      accountType: accountType ?? this.accountType,
      last4: last4 ?? this.last4,
      currentBalance: currentBalance ?? this.currentBalance,
      balanceUpdatedAt: balanceUpdatedAt ?? this.balanceUpdatedAt,
      lastBalanceSource: lastBalanceSource ?? this.lastBalanceSource,
      skinId: skinId ?? this.skinId,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (balanceKnown.present) {
      map['balance_known'] = Variable<bool>(balanceKnown.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (bankName.present) {
      map['bank_name'] = Variable<String>(bankName.value);
    }
    if (accountNickname.present) {
      map['account_nickname'] = Variable<String>(accountNickname.value);
    }
    if (accountType.present) {
      map['account_type'] = Variable<String>(accountType.value);
    }
    if (last4.present) {
      map['last4'] = Variable<String>(last4.value);
    }
    if (currentBalance.present) {
      map['current_balance'] = Variable<int>(
        $BankAccountsTable.$convertercurrentBalance.toSql(currentBalance.value),
      );
    }
    if (balanceUpdatedAt.present) {
      map['balance_updated_at'] = Variable<DateTime>(balanceUpdatedAt.value);
    }
    if (lastBalanceSource.present) {
      map['last_balance_source'] = Variable<String>(lastBalanceSource.value);
    }
    if (skinId.present) {
      map['skin_id'] = Variable<String>(skinId.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BankAccountsCompanion(')
          ..write('balanceKnown: $balanceKnown, ')
          ..write('id: $id, ')
          ..write('bankName: $bankName, ')
          ..write('accountNickname: $accountNickname, ')
          ..write('accountType: $accountType, ')
          ..write('last4: $last4, ')
          ..write('currentBalance: $currentBalance, ')
          ..write('balanceUpdatedAt: $balanceUpdatedAt, ')
          ..write('lastBalanceSource: $lastBalanceSource, ')
          ..write('skinId: $skinId, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $CreditCardsTable extends CreditCards
    with TableInfo<$CreditCardsTable, CreditCardEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CreditCardsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _fundingBankIdMeta = const VerificationMeta(
    'fundingBankId',
  );
  @override
  late final GeneratedColumn<int> fundingBankId = GeneratedColumn<int>(
    'funding_bank_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES bank_accounts (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _bankNameMeta = const VerificationMeta(
    'bankName',
  );
  @override
  late final GeneratedColumn<String> bankName = GeneratedColumn<String>(
    'bank_name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 80,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cardNameMeta = const VerificationMeta(
    'cardName',
  );
  @override
  late final GeneratedColumn<String> cardName = GeneratedColumn<String>(
    'card_name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 80,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _networkMeta = const VerificationMeta(
    'network',
  );
  @override
  late final GeneratedColumn<String> network = GeneratedColumn<String>(
    'network',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Visa'),
  );
  static const VerificationMeta _last4Meta = const VerificationMeta('last4');
  @override
  late final GeneratedColumn<String> last4 = GeneratedColumn<String>(
    'last4',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 4,
      maxTextLength: 4,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<double, int> creditLimit =
      GeneratedColumn<int>(
        'credit_limit',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      ).withConverter<double>($CreditCardsTable.$convertercreditLimit);
  @override
  late final GeneratedColumnWithTypeConverter<double?, int> availableLimit =
      GeneratedColumn<int>(
        'available_limit',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<double?>($CreditCardsTable.$converteravailableLimitn);
  @override
  late final GeneratedColumnWithTypeConverter<double?, int> cashLimit =
      GeneratedColumn<int>(
        'cash_limit',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<double?>($CreditCardsTable.$convertercashLimitn);
  static const VerificationMeta _limitUpdatedAtMeta = const VerificationMeta(
    'limitUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> limitUpdatedAt =
      GeneratedColumn<DateTime>(
        'limit_updated_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _statementDayMeta = const VerificationMeta(
    'statementDay',
  );
  @override
  late final GeneratedColumn<int> statementDay = GeneratedColumn<int>(
    'statement_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dueDayMeta = const VerificationMeta('dueDay');
  @override
  late final GeneratedColumn<int> dueDay = GeneratedColumn<int>(
    'due_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<double, int> totalDue =
      GeneratedColumn<int>(
        'total_due',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      ).withConverter<double>($CreditCardsTable.$convertertotalDue);
  @override
  late final GeneratedColumnWithTypeConverter<double, int> minDue =
      GeneratedColumn<int>(
        'min_due',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      ).withConverter<double>($CreditCardsTable.$converterminDue);
  @override
  late final GeneratedColumnWithTypeConverter<double, int> paidAmount =
      GeneratedColumn<int>(
        'paid_amount',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      ).withConverter<double>($CreditCardsTable.$converterpaidAmount);
  static const VerificationMeta _isPaidThisCycleMeta = const VerificationMeta(
    'isPaidThisCycle',
  );
  @override
  late final GeneratedColumn<bool> isPaidThisCycle = GeneratedColumn<bool>(
    'is_paid_this_cycle',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_paid_this_cycle" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _skinIdMeta = const VerificationMeta('skinId');
  @override
  late final GeneratedColumn<String> skinId = GeneratedColumn<String>(
    'skin_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('midnight_cyber'),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _pdfPasswordMeta = const VerificationMeta(
    'pdfPassword',
  );
  @override
  late final GeneratedColumn<String> pdfPassword = GeneratedColumn<String>(
    'pdf_password',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _billPayVpaMeta = const VerificationMeta(
    'billPayVpa',
  );
  @override
  late final GeneratedColumn<String> billPayVpa = GeneratedColumn<String>(
    'bill_pay_vpa',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _preferredUpiPackageMeta =
      const VerificationMeta('preferredUpiPackage');
  @override
  late final GeneratedColumn<String> preferredUpiPackage =
      GeneratedColumn<String>(
        'preferred_upi_package',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _activeStatementDateMeta =
      const VerificationMeta('activeStatementDate');
  @override
  late final GeneratedColumn<DateTime> activeStatementDate =
      GeneratedColumn<DateTime>(
        'active_statement_date',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _activeDueDateMeta = const VerificationMeta(
    'activeDueDate',
  );
  @override
  late final GeneratedColumn<DateTime> activeDueDate =
      GeneratedColumn<DateTime>(
        'active_due_date',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _billSourceMeta = const VerificationMeta(
    'billSource',
  );
  @override
  late final GeneratedColumn<String> billSource = GeneratedColumn<String>(
    'bill_source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('none'),
  );
  static const VerificationMeta _lastPaidCycleDateMeta = const VerificationMeta(
    'lastPaidCycleDate',
  );
  @override
  late final GeneratedColumn<DateTime> lastPaidCycleDate =
      GeneratedColumn<DateTime>(
        'last_paid_cycle_date',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _manualBillAnchorAtMeta =
      const VerificationMeta('manualBillAnchorAt');
  @override
  late final GeneratedColumn<DateTime> manualBillAnchorAt =
      GeneratedColumn<DateTime>(
        'manual_bill_anchor_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    fundingBankId,
    id,
    bankName,
    cardName,
    network,
    last4,
    creditLimit,
    availableLimit,
    cashLimit,
    limitUpdatedAt,
    statementDay,
    dueDay,
    totalDue,
    minDue,
    paidAmount,
    isPaidThisCycle,
    skinId,
    sortOrder,
    pdfPassword,
    billPayVpa,
    preferredUpiPackage,
    activeStatementDate,
    activeDueDate,
    billSource,
    lastPaidCycleDate,
    manualBillAnchorAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'credit_cards';
  @override
  VerificationContext validateIntegrity(
    Insertable<CreditCardEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('funding_bank_id')) {
      context.handle(
        _fundingBankIdMeta,
        fundingBankId.isAcceptableOrUnknown(
          data['funding_bank_id']!,
          _fundingBankIdMeta,
        ),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('bank_name')) {
      context.handle(
        _bankNameMeta,
        bankName.isAcceptableOrUnknown(data['bank_name']!, _bankNameMeta),
      );
    } else if (isInserting) {
      context.missing(_bankNameMeta);
    }
    if (data.containsKey('card_name')) {
      context.handle(
        _cardNameMeta,
        cardName.isAcceptableOrUnknown(data['card_name']!, _cardNameMeta),
      );
    } else if (isInserting) {
      context.missing(_cardNameMeta);
    }
    if (data.containsKey('network')) {
      context.handle(
        _networkMeta,
        network.isAcceptableOrUnknown(data['network']!, _networkMeta),
      );
    }
    if (data.containsKey('last4')) {
      context.handle(
        _last4Meta,
        last4.isAcceptableOrUnknown(data['last4']!, _last4Meta),
      );
    } else if (isInserting) {
      context.missing(_last4Meta);
    }
    if (data.containsKey('limit_updated_at')) {
      context.handle(
        _limitUpdatedAtMeta,
        limitUpdatedAt.isAcceptableOrUnknown(
          data['limit_updated_at']!,
          _limitUpdatedAtMeta,
        ),
      );
    }
    if (data.containsKey('statement_day')) {
      context.handle(
        _statementDayMeta,
        statementDay.isAcceptableOrUnknown(
          data['statement_day']!,
          _statementDayMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_statementDayMeta);
    }
    if (data.containsKey('due_day')) {
      context.handle(
        _dueDayMeta,
        dueDay.isAcceptableOrUnknown(data['due_day']!, _dueDayMeta),
      );
    } else if (isInserting) {
      context.missing(_dueDayMeta);
    }
    if (data.containsKey('is_paid_this_cycle')) {
      context.handle(
        _isPaidThisCycleMeta,
        isPaidThisCycle.isAcceptableOrUnknown(
          data['is_paid_this_cycle']!,
          _isPaidThisCycleMeta,
        ),
      );
    }
    if (data.containsKey('skin_id')) {
      context.handle(
        _skinIdMeta,
        skinId.isAcceptableOrUnknown(data['skin_id']!, _skinIdMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('pdf_password')) {
      context.handle(
        _pdfPasswordMeta,
        pdfPassword.isAcceptableOrUnknown(
          data['pdf_password']!,
          _pdfPasswordMeta,
        ),
      );
    }
    if (data.containsKey('bill_pay_vpa')) {
      context.handle(
        _billPayVpaMeta,
        billPayVpa.isAcceptableOrUnknown(
          data['bill_pay_vpa']!,
          _billPayVpaMeta,
        ),
      );
    }
    if (data.containsKey('preferred_upi_package')) {
      context.handle(
        _preferredUpiPackageMeta,
        preferredUpiPackage.isAcceptableOrUnknown(
          data['preferred_upi_package']!,
          _preferredUpiPackageMeta,
        ),
      );
    }
    if (data.containsKey('active_statement_date')) {
      context.handle(
        _activeStatementDateMeta,
        activeStatementDate.isAcceptableOrUnknown(
          data['active_statement_date']!,
          _activeStatementDateMeta,
        ),
      );
    }
    if (data.containsKey('active_due_date')) {
      context.handle(
        _activeDueDateMeta,
        activeDueDate.isAcceptableOrUnknown(
          data['active_due_date']!,
          _activeDueDateMeta,
        ),
      );
    }
    if (data.containsKey('bill_source')) {
      context.handle(
        _billSourceMeta,
        billSource.isAcceptableOrUnknown(data['bill_source']!, _billSourceMeta),
      );
    }
    if (data.containsKey('last_paid_cycle_date')) {
      context.handle(
        _lastPaidCycleDateMeta,
        lastPaidCycleDate.isAcceptableOrUnknown(
          data['last_paid_cycle_date']!,
          _lastPaidCycleDateMeta,
        ),
      );
    }
    if (data.containsKey('manual_bill_anchor_at')) {
      context.handle(
        _manualBillAnchorAtMeta,
        manualBillAnchorAt.isAcceptableOrUnknown(
          data['manual_bill_anchor_at']!,
          _manualBillAnchorAtMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CreditCardEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CreditCardEntry(
      fundingBankId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}funding_bank_id'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      bankName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bank_name'],
      )!,
      cardName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}card_name'],
      )!,
      network: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}network'],
      )!,
      last4: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last4'],
      )!,
      creditLimit: $CreditCardsTable.$convertercreditLimit.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}credit_limit'],
        )!,
      ),
      availableLimit: $CreditCardsTable.$converteravailableLimitn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}available_limit'],
        ),
      ),
      cashLimit: $CreditCardsTable.$convertercashLimitn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}cash_limit'],
        ),
      ),
      limitUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}limit_updated_at'],
      ),
      statementDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}statement_day'],
      )!,
      dueDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}due_day'],
      )!,
      totalDue: $CreditCardsTable.$convertertotalDue.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}total_due'],
        )!,
      ),
      minDue: $CreditCardsTable.$converterminDue.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}min_due'],
        )!,
      ),
      paidAmount: $CreditCardsTable.$converterpaidAmount.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}paid_amount'],
        )!,
      ),
      isPaidThisCycle: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_paid_this_cycle'],
      )!,
      skinId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}skin_id'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      pdfPassword: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pdf_password'],
      ),
      billPayVpa: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bill_pay_vpa'],
      ),
      preferredUpiPackage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preferred_upi_package'],
      ),
      activeStatementDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}active_statement_date'],
      ),
      activeDueDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}active_due_date'],
      ),
      billSource: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bill_source'],
      )!,
      lastPaidCycleDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_paid_cycle_date'],
      ),
      manualBillAnchorAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}manual_bill_anchor_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CreditCardsTable createAlias(String alias) {
    return $CreditCardsTable(attachedDatabase, alias);
  }

  static TypeConverter<double, int> $convertercreditLimit =
      const PaiseConverter();
  static TypeConverter<double, int> $converteravailableLimit =
      const PaiseConverter();
  static TypeConverter<double?, int?> $converteravailableLimitn =
      NullAwareTypeConverter.wrap($converteravailableLimit);
  static TypeConverter<double, int> $convertercashLimit =
      const PaiseConverter();
  static TypeConverter<double?, int?> $convertercashLimitn =
      NullAwareTypeConverter.wrap($convertercashLimit);
  static TypeConverter<double, int> $convertertotalDue = const PaiseConverter();
  static TypeConverter<double, int> $converterminDue = const PaiseConverter();
  static TypeConverter<double, int> $converterpaidAmount =
      const PaiseConverter();
}

class CreditCardEntry extends DataClass implements Insertable<CreditCardEntry> {
  final int? fundingBankId;
  final int id;
  final String bankName;
  final String cardName;
  final String network;
  final String last4;
  final double creditLimit;
  final double? availableLimit;
  final double? cashLimit;
  final DateTime? limitUpdatedAt;
  final int statementDay;
  final int dueDay;
  final double totalDue;
  final double minDue;
  final double paidAmount;
  final bool isPaidThisCycle;
  final String skinId;
  final int sortOrder;
  final String? pdfPassword;
  final String? billPayVpa;
  final String? preferredUpiPackage;
  final DateTime? activeStatementDate;
  final DateTime? activeDueDate;
  final String billSource;
  final DateTime? lastPaidCycleDate;
  final DateTime? manualBillAnchorAt;
  final DateTime createdAt;
  const CreditCardEntry({
    this.fundingBankId,
    required this.id,
    required this.bankName,
    required this.cardName,
    required this.network,
    required this.last4,
    required this.creditLimit,
    this.availableLimit,
    this.cashLimit,
    this.limitUpdatedAt,
    required this.statementDay,
    required this.dueDay,
    required this.totalDue,
    required this.minDue,
    required this.paidAmount,
    required this.isPaidThisCycle,
    required this.skinId,
    required this.sortOrder,
    this.pdfPassword,
    this.billPayVpa,
    this.preferredUpiPackage,
    this.activeStatementDate,
    this.activeDueDate,
    required this.billSource,
    this.lastPaidCycleDate,
    this.manualBillAnchorAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || fundingBankId != null) {
      map['funding_bank_id'] = Variable<int>(fundingBankId);
    }
    map['id'] = Variable<int>(id);
    map['bank_name'] = Variable<String>(bankName);
    map['card_name'] = Variable<String>(cardName);
    map['network'] = Variable<String>(network);
    map['last4'] = Variable<String>(last4);
    {
      map['credit_limit'] = Variable<int>(
        $CreditCardsTable.$convertercreditLimit.toSql(creditLimit),
      );
    }
    if (!nullToAbsent || availableLimit != null) {
      map['available_limit'] = Variable<int>(
        $CreditCardsTable.$converteravailableLimitn.toSql(availableLimit),
      );
    }
    if (!nullToAbsent || cashLimit != null) {
      map['cash_limit'] = Variable<int>(
        $CreditCardsTable.$convertercashLimitn.toSql(cashLimit),
      );
    }
    if (!nullToAbsent || limitUpdatedAt != null) {
      map['limit_updated_at'] = Variable<DateTime>(limitUpdatedAt);
    }
    map['statement_day'] = Variable<int>(statementDay);
    map['due_day'] = Variable<int>(dueDay);
    {
      map['total_due'] = Variable<int>(
        $CreditCardsTable.$convertertotalDue.toSql(totalDue),
      );
    }
    {
      map['min_due'] = Variable<int>(
        $CreditCardsTable.$converterminDue.toSql(minDue),
      );
    }
    {
      map['paid_amount'] = Variable<int>(
        $CreditCardsTable.$converterpaidAmount.toSql(paidAmount),
      );
    }
    map['is_paid_this_cycle'] = Variable<bool>(isPaidThisCycle);
    map['skin_id'] = Variable<String>(skinId);
    map['sort_order'] = Variable<int>(sortOrder);
    if (!nullToAbsent || pdfPassword != null) {
      map['pdf_password'] = Variable<String>(pdfPassword);
    }
    if (!nullToAbsent || billPayVpa != null) {
      map['bill_pay_vpa'] = Variable<String>(billPayVpa);
    }
    if (!nullToAbsent || preferredUpiPackage != null) {
      map['preferred_upi_package'] = Variable<String>(preferredUpiPackage);
    }
    if (!nullToAbsent || activeStatementDate != null) {
      map['active_statement_date'] = Variable<DateTime>(activeStatementDate);
    }
    if (!nullToAbsent || activeDueDate != null) {
      map['active_due_date'] = Variable<DateTime>(activeDueDate);
    }
    map['bill_source'] = Variable<String>(billSource);
    if (!nullToAbsent || lastPaidCycleDate != null) {
      map['last_paid_cycle_date'] = Variable<DateTime>(lastPaidCycleDate);
    }
    if (!nullToAbsent || manualBillAnchorAt != null) {
      map['manual_bill_anchor_at'] = Variable<DateTime>(manualBillAnchorAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  CreditCardsCompanion toCompanion(bool nullToAbsent) {
    return CreditCardsCompanion(
      fundingBankId: fundingBankId == null && nullToAbsent
          ? const Value.absent()
          : Value(fundingBankId),
      id: Value(id),
      bankName: Value(bankName),
      cardName: Value(cardName),
      network: Value(network),
      last4: Value(last4),
      creditLimit: Value(creditLimit),
      availableLimit: availableLimit == null && nullToAbsent
          ? const Value.absent()
          : Value(availableLimit),
      cashLimit: cashLimit == null && nullToAbsent
          ? const Value.absent()
          : Value(cashLimit),
      limitUpdatedAt: limitUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(limitUpdatedAt),
      statementDay: Value(statementDay),
      dueDay: Value(dueDay),
      totalDue: Value(totalDue),
      minDue: Value(minDue),
      paidAmount: Value(paidAmount),
      isPaidThisCycle: Value(isPaidThisCycle),
      skinId: Value(skinId),
      sortOrder: Value(sortOrder),
      pdfPassword: pdfPassword == null && nullToAbsent
          ? const Value.absent()
          : Value(pdfPassword),
      billPayVpa: billPayVpa == null && nullToAbsent
          ? const Value.absent()
          : Value(billPayVpa),
      preferredUpiPackage: preferredUpiPackage == null && nullToAbsent
          ? const Value.absent()
          : Value(preferredUpiPackage),
      activeStatementDate: activeStatementDate == null && nullToAbsent
          ? const Value.absent()
          : Value(activeStatementDate),
      activeDueDate: activeDueDate == null && nullToAbsent
          ? const Value.absent()
          : Value(activeDueDate),
      billSource: Value(billSource),
      lastPaidCycleDate: lastPaidCycleDate == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPaidCycleDate),
      manualBillAnchorAt: manualBillAnchorAt == null && nullToAbsent
          ? const Value.absent()
          : Value(manualBillAnchorAt),
      createdAt: Value(createdAt),
    );
  }

  factory CreditCardEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CreditCardEntry(
      fundingBankId: serializer.fromJson<int?>(json['fundingBankId']),
      id: serializer.fromJson<int>(json['id']),
      bankName: serializer.fromJson<String>(json['bankName']),
      cardName: serializer.fromJson<String>(json['cardName']),
      network: serializer.fromJson<String>(json['network']),
      last4: serializer.fromJson<String>(json['last4']),
      creditLimit: serializer.fromJson<double>(json['creditLimit']),
      availableLimit: serializer.fromJson<double?>(json['availableLimit']),
      cashLimit: serializer.fromJson<double?>(json['cashLimit']),
      limitUpdatedAt: serializer.fromJson<DateTime?>(json['limitUpdatedAt']),
      statementDay: serializer.fromJson<int>(json['statementDay']),
      dueDay: serializer.fromJson<int>(json['dueDay']),
      totalDue: serializer.fromJson<double>(json['totalDue']),
      minDue: serializer.fromJson<double>(json['minDue']),
      paidAmount: serializer.fromJson<double>(json['paidAmount']),
      isPaidThisCycle: serializer.fromJson<bool>(json['isPaidThisCycle']),
      skinId: serializer.fromJson<String>(json['skinId']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      pdfPassword: serializer.fromJson<String?>(json['pdfPassword']),
      billPayVpa: serializer.fromJson<String?>(json['billPayVpa']),
      preferredUpiPackage: serializer.fromJson<String?>(
        json['preferredUpiPackage'],
      ),
      activeStatementDate: serializer.fromJson<DateTime?>(
        json['activeStatementDate'],
      ),
      activeDueDate: serializer.fromJson<DateTime?>(json['activeDueDate']),
      billSource: serializer.fromJson<String>(json['billSource']),
      lastPaidCycleDate: serializer.fromJson<DateTime?>(
        json['lastPaidCycleDate'],
      ),
      manualBillAnchorAt: serializer.fromJson<DateTime?>(
        json['manualBillAnchorAt'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'fundingBankId': serializer.toJson<int?>(fundingBankId),
      'id': serializer.toJson<int>(id),
      'bankName': serializer.toJson<String>(bankName),
      'cardName': serializer.toJson<String>(cardName),
      'network': serializer.toJson<String>(network),
      'last4': serializer.toJson<String>(last4),
      'creditLimit': serializer.toJson<double>(creditLimit),
      'availableLimit': serializer.toJson<double?>(availableLimit),
      'cashLimit': serializer.toJson<double?>(cashLimit),
      'limitUpdatedAt': serializer.toJson<DateTime?>(limitUpdatedAt),
      'statementDay': serializer.toJson<int>(statementDay),
      'dueDay': serializer.toJson<int>(dueDay),
      'totalDue': serializer.toJson<double>(totalDue),
      'minDue': serializer.toJson<double>(minDue),
      'paidAmount': serializer.toJson<double>(paidAmount),
      'isPaidThisCycle': serializer.toJson<bool>(isPaidThisCycle),
      'skinId': serializer.toJson<String>(skinId),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'pdfPassword': serializer.toJson<String?>(pdfPassword),
      'billPayVpa': serializer.toJson<String?>(billPayVpa),
      'preferredUpiPackage': serializer.toJson<String?>(preferredUpiPackage),
      'activeStatementDate': serializer.toJson<DateTime?>(activeStatementDate),
      'activeDueDate': serializer.toJson<DateTime?>(activeDueDate),
      'billSource': serializer.toJson<String>(billSource),
      'lastPaidCycleDate': serializer.toJson<DateTime?>(lastPaidCycleDate),
      'manualBillAnchorAt': serializer.toJson<DateTime?>(manualBillAnchorAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  CreditCardEntry copyWith({
    Value<int?> fundingBankId = const Value.absent(),
    int? id,
    String? bankName,
    String? cardName,
    String? network,
    String? last4,
    double? creditLimit,
    Value<double?> availableLimit = const Value.absent(),
    Value<double?> cashLimit = const Value.absent(),
    Value<DateTime?> limitUpdatedAt = const Value.absent(),
    int? statementDay,
    int? dueDay,
    double? totalDue,
    double? minDue,
    double? paidAmount,
    bool? isPaidThisCycle,
    String? skinId,
    int? sortOrder,
    Value<String?> pdfPassword = const Value.absent(),
    Value<String?> billPayVpa = const Value.absent(),
    Value<String?> preferredUpiPackage = const Value.absent(),
    Value<DateTime?> activeStatementDate = const Value.absent(),
    Value<DateTime?> activeDueDate = const Value.absent(),
    String? billSource,
    Value<DateTime?> lastPaidCycleDate = const Value.absent(),
    Value<DateTime?> manualBillAnchorAt = const Value.absent(),
    DateTime? createdAt,
  }) => CreditCardEntry(
    fundingBankId: fundingBankId.present
        ? fundingBankId.value
        : this.fundingBankId,
    id: id ?? this.id,
    bankName: bankName ?? this.bankName,
    cardName: cardName ?? this.cardName,
    network: network ?? this.network,
    last4: last4 ?? this.last4,
    creditLimit: creditLimit ?? this.creditLimit,
    availableLimit: availableLimit.present
        ? availableLimit.value
        : this.availableLimit,
    cashLimit: cashLimit.present ? cashLimit.value : this.cashLimit,
    limitUpdatedAt: limitUpdatedAt.present
        ? limitUpdatedAt.value
        : this.limitUpdatedAt,
    statementDay: statementDay ?? this.statementDay,
    dueDay: dueDay ?? this.dueDay,
    totalDue: totalDue ?? this.totalDue,
    minDue: minDue ?? this.minDue,
    paidAmount: paidAmount ?? this.paidAmount,
    isPaidThisCycle: isPaidThisCycle ?? this.isPaidThisCycle,
    skinId: skinId ?? this.skinId,
    sortOrder: sortOrder ?? this.sortOrder,
    pdfPassword: pdfPassword.present ? pdfPassword.value : this.pdfPassword,
    billPayVpa: billPayVpa.present ? billPayVpa.value : this.billPayVpa,
    preferredUpiPackage: preferredUpiPackage.present
        ? preferredUpiPackage.value
        : this.preferredUpiPackage,
    activeStatementDate: activeStatementDate.present
        ? activeStatementDate.value
        : this.activeStatementDate,
    activeDueDate: activeDueDate.present
        ? activeDueDate.value
        : this.activeDueDate,
    billSource: billSource ?? this.billSource,
    lastPaidCycleDate: lastPaidCycleDate.present
        ? lastPaidCycleDate.value
        : this.lastPaidCycleDate,
    manualBillAnchorAt: manualBillAnchorAt.present
        ? manualBillAnchorAt.value
        : this.manualBillAnchorAt,
    createdAt: createdAt ?? this.createdAt,
  );
  CreditCardEntry copyWithCompanion(CreditCardsCompanion data) {
    return CreditCardEntry(
      fundingBankId: data.fundingBankId.present
          ? data.fundingBankId.value
          : this.fundingBankId,
      id: data.id.present ? data.id.value : this.id,
      bankName: data.bankName.present ? data.bankName.value : this.bankName,
      cardName: data.cardName.present ? data.cardName.value : this.cardName,
      network: data.network.present ? data.network.value : this.network,
      last4: data.last4.present ? data.last4.value : this.last4,
      creditLimit: data.creditLimit.present
          ? data.creditLimit.value
          : this.creditLimit,
      availableLimit: data.availableLimit.present
          ? data.availableLimit.value
          : this.availableLimit,
      cashLimit: data.cashLimit.present ? data.cashLimit.value : this.cashLimit,
      limitUpdatedAt: data.limitUpdatedAt.present
          ? data.limitUpdatedAt.value
          : this.limitUpdatedAt,
      statementDay: data.statementDay.present
          ? data.statementDay.value
          : this.statementDay,
      dueDay: data.dueDay.present ? data.dueDay.value : this.dueDay,
      totalDue: data.totalDue.present ? data.totalDue.value : this.totalDue,
      minDue: data.minDue.present ? data.minDue.value : this.minDue,
      paidAmount: data.paidAmount.present
          ? data.paidAmount.value
          : this.paidAmount,
      isPaidThisCycle: data.isPaidThisCycle.present
          ? data.isPaidThisCycle.value
          : this.isPaidThisCycle,
      skinId: data.skinId.present ? data.skinId.value : this.skinId,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      pdfPassword: data.pdfPassword.present
          ? data.pdfPassword.value
          : this.pdfPassword,
      billPayVpa: data.billPayVpa.present
          ? data.billPayVpa.value
          : this.billPayVpa,
      preferredUpiPackage: data.preferredUpiPackage.present
          ? data.preferredUpiPackage.value
          : this.preferredUpiPackage,
      activeStatementDate: data.activeStatementDate.present
          ? data.activeStatementDate.value
          : this.activeStatementDate,
      activeDueDate: data.activeDueDate.present
          ? data.activeDueDate.value
          : this.activeDueDate,
      billSource: data.billSource.present
          ? data.billSource.value
          : this.billSource,
      lastPaidCycleDate: data.lastPaidCycleDate.present
          ? data.lastPaidCycleDate.value
          : this.lastPaidCycleDate,
      manualBillAnchorAt: data.manualBillAnchorAt.present
          ? data.manualBillAnchorAt.value
          : this.manualBillAnchorAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CreditCardEntry(')
          ..write('fundingBankId: $fundingBankId, ')
          ..write('id: $id, ')
          ..write('bankName: $bankName, ')
          ..write('cardName: $cardName, ')
          ..write('network: $network, ')
          ..write('last4: $last4, ')
          ..write('creditLimit: $creditLimit, ')
          ..write('availableLimit: $availableLimit, ')
          ..write('cashLimit: $cashLimit, ')
          ..write('limitUpdatedAt: $limitUpdatedAt, ')
          ..write('statementDay: $statementDay, ')
          ..write('dueDay: $dueDay, ')
          ..write('totalDue: $totalDue, ')
          ..write('minDue: $minDue, ')
          ..write('paidAmount: $paidAmount, ')
          ..write('isPaidThisCycle: $isPaidThisCycle, ')
          ..write('skinId: $skinId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('pdfPassword: $pdfPassword, ')
          ..write('billPayVpa: $billPayVpa, ')
          ..write('preferredUpiPackage: $preferredUpiPackage, ')
          ..write('activeStatementDate: $activeStatementDate, ')
          ..write('activeDueDate: $activeDueDate, ')
          ..write('billSource: $billSource, ')
          ..write('lastPaidCycleDate: $lastPaidCycleDate, ')
          ..write('manualBillAnchorAt: $manualBillAnchorAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    fundingBankId,
    id,
    bankName,
    cardName,
    network,
    last4,
    creditLimit,
    availableLimit,
    cashLimit,
    limitUpdatedAt,
    statementDay,
    dueDay,
    totalDue,
    minDue,
    paidAmount,
    isPaidThisCycle,
    skinId,
    sortOrder,
    pdfPassword,
    billPayVpa,
    preferredUpiPackage,
    activeStatementDate,
    activeDueDate,
    billSource,
    lastPaidCycleDate,
    manualBillAnchorAt,
    createdAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CreditCardEntry &&
          other.fundingBankId == this.fundingBankId &&
          other.id == this.id &&
          other.bankName == this.bankName &&
          other.cardName == this.cardName &&
          other.network == this.network &&
          other.last4 == this.last4 &&
          other.creditLimit == this.creditLimit &&
          other.availableLimit == this.availableLimit &&
          other.cashLimit == this.cashLimit &&
          other.limitUpdatedAt == this.limitUpdatedAt &&
          other.statementDay == this.statementDay &&
          other.dueDay == this.dueDay &&
          other.totalDue == this.totalDue &&
          other.minDue == this.minDue &&
          other.paidAmount == this.paidAmount &&
          other.isPaidThisCycle == this.isPaidThisCycle &&
          other.skinId == this.skinId &&
          other.sortOrder == this.sortOrder &&
          other.pdfPassword == this.pdfPassword &&
          other.billPayVpa == this.billPayVpa &&
          other.preferredUpiPackage == this.preferredUpiPackage &&
          other.activeStatementDate == this.activeStatementDate &&
          other.activeDueDate == this.activeDueDate &&
          other.billSource == this.billSource &&
          other.lastPaidCycleDate == this.lastPaidCycleDate &&
          other.manualBillAnchorAt == this.manualBillAnchorAt &&
          other.createdAt == this.createdAt);
}

class CreditCardsCompanion extends UpdateCompanion<CreditCardEntry> {
  final Value<int?> fundingBankId;
  final Value<int> id;
  final Value<String> bankName;
  final Value<String> cardName;
  final Value<String> network;
  final Value<String> last4;
  final Value<double> creditLimit;
  final Value<double?> availableLimit;
  final Value<double?> cashLimit;
  final Value<DateTime?> limitUpdatedAt;
  final Value<int> statementDay;
  final Value<int> dueDay;
  final Value<double> totalDue;
  final Value<double> minDue;
  final Value<double> paidAmount;
  final Value<bool> isPaidThisCycle;
  final Value<String> skinId;
  final Value<int> sortOrder;
  final Value<String?> pdfPassword;
  final Value<String?> billPayVpa;
  final Value<String?> preferredUpiPackage;
  final Value<DateTime?> activeStatementDate;
  final Value<DateTime?> activeDueDate;
  final Value<String> billSource;
  final Value<DateTime?> lastPaidCycleDate;
  final Value<DateTime?> manualBillAnchorAt;
  final Value<DateTime> createdAt;
  const CreditCardsCompanion({
    this.fundingBankId = const Value.absent(),
    this.id = const Value.absent(),
    this.bankName = const Value.absent(),
    this.cardName = const Value.absent(),
    this.network = const Value.absent(),
    this.last4 = const Value.absent(),
    this.creditLimit = const Value.absent(),
    this.availableLimit = const Value.absent(),
    this.cashLimit = const Value.absent(),
    this.limitUpdatedAt = const Value.absent(),
    this.statementDay = const Value.absent(),
    this.dueDay = const Value.absent(),
    this.totalDue = const Value.absent(),
    this.minDue = const Value.absent(),
    this.paidAmount = const Value.absent(),
    this.isPaidThisCycle = const Value.absent(),
    this.skinId = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.pdfPassword = const Value.absent(),
    this.billPayVpa = const Value.absent(),
    this.preferredUpiPackage = const Value.absent(),
    this.activeStatementDate = const Value.absent(),
    this.activeDueDate = const Value.absent(),
    this.billSource = const Value.absent(),
    this.lastPaidCycleDate = const Value.absent(),
    this.manualBillAnchorAt = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  CreditCardsCompanion.insert({
    this.fundingBankId = const Value.absent(),
    this.id = const Value.absent(),
    required String bankName,
    required String cardName,
    this.network = const Value.absent(),
    required String last4,
    this.creditLimit = const Value.absent(),
    this.availableLimit = const Value.absent(),
    this.cashLimit = const Value.absent(),
    this.limitUpdatedAt = const Value.absent(),
    required int statementDay,
    required int dueDay,
    this.totalDue = const Value.absent(),
    this.minDue = const Value.absent(),
    this.paidAmount = const Value.absent(),
    this.isPaidThisCycle = const Value.absent(),
    this.skinId = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.pdfPassword = const Value.absent(),
    this.billPayVpa = const Value.absent(),
    this.preferredUpiPackage = const Value.absent(),
    this.activeStatementDate = const Value.absent(),
    this.activeDueDate = const Value.absent(),
    this.billSource = const Value.absent(),
    this.lastPaidCycleDate = const Value.absent(),
    this.manualBillAnchorAt = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : bankName = Value(bankName),
       cardName = Value(cardName),
       last4 = Value(last4),
       statementDay = Value(statementDay),
       dueDay = Value(dueDay);
  static Insertable<CreditCardEntry> custom({
    Expression<int>? fundingBankId,
    Expression<int>? id,
    Expression<String>? bankName,
    Expression<String>? cardName,
    Expression<String>? network,
    Expression<String>? last4,
    Expression<int>? creditLimit,
    Expression<int>? availableLimit,
    Expression<int>? cashLimit,
    Expression<DateTime>? limitUpdatedAt,
    Expression<int>? statementDay,
    Expression<int>? dueDay,
    Expression<int>? totalDue,
    Expression<int>? minDue,
    Expression<int>? paidAmount,
    Expression<bool>? isPaidThisCycle,
    Expression<String>? skinId,
    Expression<int>? sortOrder,
    Expression<String>? pdfPassword,
    Expression<String>? billPayVpa,
    Expression<String>? preferredUpiPackage,
    Expression<DateTime>? activeStatementDate,
    Expression<DateTime>? activeDueDate,
    Expression<String>? billSource,
    Expression<DateTime>? lastPaidCycleDate,
    Expression<DateTime>? manualBillAnchorAt,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (fundingBankId != null) 'funding_bank_id': fundingBankId,
      if (id != null) 'id': id,
      if (bankName != null) 'bank_name': bankName,
      if (cardName != null) 'card_name': cardName,
      if (network != null) 'network': network,
      if (last4 != null) 'last4': last4,
      if (creditLimit != null) 'credit_limit': creditLimit,
      if (availableLimit != null) 'available_limit': availableLimit,
      if (cashLimit != null) 'cash_limit': cashLimit,
      if (limitUpdatedAt != null) 'limit_updated_at': limitUpdatedAt,
      if (statementDay != null) 'statement_day': statementDay,
      if (dueDay != null) 'due_day': dueDay,
      if (totalDue != null) 'total_due': totalDue,
      if (minDue != null) 'min_due': minDue,
      if (paidAmount != null) 'paid_amount': paidAmount,
      if (isPaidThisCycle != null) 'is_paid_this_cycle': isPaidThisCycle,
      if (skinId != null) 'skin_id': skinId,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (pdfPassword != null) 'pdf_password': pdfPassword,
      if (billPayVpa != null) 'bill_pay_vpa': billPayVpa,
      if (preferredUpiPackage != null)
        'preferred_upi_package': preferredUpiPackage,
      if (activeStatementDate != null)
        'active_statement_date': activeStatementDate,
      if (activeDueDate != null) 'active_due_date': activeDueDate,
      if (billSource != null) 'bill_source': billSource,
      if (lastPaidCycleDate != null) 'last_paid_cycle_date': lastPaidCycleDate,
      if (manualBillAnchorAt != null)
        'manual_bill_anchor_at': manualBillAnchorAt,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  CreditCardsCompanion copyWith({
    Value<int?>? fundingBankId,
    Value<int>? id,
    Value<String>? bankName,
    Value<String>? cardName,
    Value<String>? network,
    Value<String>? last4,
    Value<double>? creditLimit,
    Value<double?>? availableLimit,
    Value<double?>? cashLimit,
    Value<DateTime?>? limitUpdatedAt,
    Value<int>? statementDay,
    Value<int>? dueDay,
    Value<double>? totalDue,
    Value<double>? minDue,
    Value<double>? paidAmount,
    Value<bool>? isPaidThisCycle,
    Value<String>? skinId,
    Value<int>? sortOrder,
    Value<String?>? pdfPassword,
    Value<String?>? billPayVpa,
    Value<String?>? preferredUpiPackage,
    Value<DateTime?>? activeStatementDate,
    Value<DateTime?>? activeDueDate,
    Value<String>? billSource,
    Value<DateTime?>? lastPaidCycleDate,
    Value<DateTime?>? manualBillAnchorAt,
    Value<DateTime>? createdAt,
  }) {
    return CreditCardsCompanion(
      fundingBankId: fundingBankId ?? this.fundingBankId,
      id: id ?? this.id,
      bankName: bankName ?? this.bankName,
      cardName: cardName ?? this.cardName,
      network: network ?? this.network,
      last4: last4 ?? this.last4,
      creditLimit: creditLimit ?? this.creditLimit,
      availableLimit: availableLimit ?? this.availableLimit,
      cashLimit: cashLimit ?? this.cashLimit,
      limitUpdatedAt: limitUpdatedAt ?? this.limitUpdatedAt,
      statementDay: statementDay ?? this.statementDay,
      dueDay: dueDay ?? this.dueDay,
      totalDue: totalDue ?? this.totalDue,
      minDue: minDue ?? this.minDue,
      paidAmount: paidAmount ?? this.paidAmount,
      isPaidThisCycle: isPaidThisCycle ?? this.isPaidThisCycle,
      skinId: skinId ?? this.skinId,
      sortOrder: sortOrder ?? this.sortOrder,
      pdfPassword: pdfPassword ?? this.pdfPassword,
      billPayVpa: billPayVpa ?? this.billPayVpa,
      preferredUpiPackage: preferredUpiPackage ?? this.preferredUpiPackage,
      activeStatementDate: activeStatementDate ?? this.activeStatementDate,
      activeDueDate: activeDueDate ?? this.activeDueDate,
      billSource: billSource ?? this.billSource,
      lastPaidCycleDate: lastPaidCycleDate ?? this.lastPaidCycleDate,
      manualBillAnchorAt: manualBillAnchorAt ?? this.manualBillAnchorAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (fundingBankId.present) {
      map['funding_bank_id'] = Variable<int>(fundingBankId.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (bankName.present) {
      map['bank_name'] = Variable<String>(bankName.value);
    }
    if (cardName.present) {
      map['card_name'] = Variable<String>(cardName.value);
    }
    if (network.present) {
      map['network'] = Variable<String>(network.value);
    }
    if (last4.present) {
      map['last4'] = Variable<String>(last4.value);
    }
    if (creditLimit.present) {
      map['credit_limit'] = Variable<int>(
        $CreditCardsTable.$convertercreditLimit.toSql(creditLimit.value),
      );
    }
    if (availableLimit.present) {
      map['available_limit'] = Variable<int>(
        $CreditCardsTable.$converteravailableLimitn.toSql(availableLimit.value),
      );
    }
    if (cashLimit.present) {
      map['cash_limit'] = Variable<int>(
        $CreditCardsTable.$convertercashLimitn.toSql(cashLimit.value),
      );
    }
    if (limitUpdatedAt.present) {
      map['limit_updated_at'] = Variable<DateTime>(limitUpdatedAt.value);
    }
    if (statementDay.present) {
      map['statement_day'] = Variable<int>(statementDay.value);
    }
    if (dueDay.present) {
      map['due_day'] = Variable<int>(dueDay.value);
    }
    if (totalDue.present) {
      map['total_due'] = Variable<int>(
        $CreditCardsTable.$convertertotalDue.toSql(totalDue.value),
      );
    }
    if (minDue.present) {
      map['min_due'] = Variable<int>(
        $CreditCardsTable.$converterminDue.toSql(minDue.value),
      );
    }
    if (paidAmount.present) {
      map['paid_amount'] = Variable<int>(
        $CreditCardsTable.$converterpaidAmount.toSql(paidAmount.value),
      );
    }
    if (isPaidThisCycle.present) {
      map['is_paid_this_cycle'] = Variable<bool>(isPaidThisCycle.value);
    }
    if (skinId.present) {
      map['skin_id'] = Variable<String>(skinId.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (pdfPassword.present) {
      map['pdf_password'] = Variable<String>(pdfPassword.value);
    }
    if (billPayVpa.present) {
      map['bill_pay_vpa'] = Variable<String>(billPayVpa.value);
    }
    if (preferredUpiPackage.present) {
      map['preferred_upi_package'] = Variable<String>(
        preferredUpiPackage.value,
      );
    }
    if (activeStatementDate.present) {
      map['active_statement_date'] = Variable<DateTime>(
        activeStatementDate.value,
      );
    }
    if (activeDueDate.present) {
      map['active_due_date'] = Variable<DateTime>(activeDueDate.value);
    }
    if (billSource.present) {
      map['bill_source'] = Variable<String>(billSource.value);
    }
    if (lastPaidCycleDate.present) {
      map['last_paid_cycle_date'] = Variable<DateTime>(lastPaidCycleDate.value);
    }
    if (manualBillAnchorAt.present) {
      map['manual_bill_anchor_at'] = Variable<DateTime>(
        manualBillAnchorAt.value,
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CreditCardsCompanion(')
          ..write('fundingBankId: $fundingBankId, ')
          ..write('id: $id, ')
          ..write('bankName: $bankName, ')
          ..write('cardName: $cardName, ')
          ..write('network: $network, ')
          ..write('last4: $last4, ')
          ..write('creditLimit: $creditLimit, ')
          ..write('availableLimit: $availableLimit, ')
          ..write('cashLimit: $cashLimit, ')
          ..write('limitUpdatedAt: $limitUpdatedAt, ')
          ..write('statementDay: $statementDay, ')
          ..write('dueDay: $dueDay, ')
          ..write('totalDue: $totalDue, ')
          ..write('minDue: $minDue, ')
          ..write('paidAmount: $paidAmount, ')
          ..write('isPaidThisCycle: $isPaidThisCycle, ')
          ..write('skinId: $skinId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('pdfPassword: $pdfPassword, ')
          ..write('billPayVpa: $billPayVpa, ')
          ..write('preferredUpiPackage: $preferredUpiPackage, ')
          ..write('activeStatementDate: $activeStatementDate, ')
          ..write('activeDueDate: $activeDueDate, ')
          ..write('billSource: $billSource, ')
          ..write('lastPaidCycleDate: $lastPaidCycleDate, ')
          ..write('manualBillAnchorAt: $manualBillAnchorAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $BankTransactionsTable extends BankTransactions
    with TableInfo<$BankTransactionsTable, BankTransactionEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BankTransactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<int> accountId = GeneratedColumn<int>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES bank_accounts (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _txDateMeta = const VerificationMeta('txDate');
  @override
  late final GeneratedColumn<DateTime> txDate = GeneratedColumn<DateTime>(
    'tx_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<double, int> amount =
      GeneratedColumn<int>(
        'amount',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<double>($BankTransactionsTable.$converteramount);
  static const VerificationMeta _directionMeta = const VerificationMeta(
    'direction',
  );
  @override
  late final GeneratedColumn<String> direction = GeneratedColumn<String>(
    'direction',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _counterpartyMeta = const VerificationMeta(
    'counterparty',
  );
  @override
  late final GeneratedColumn<String> counterparty = GeneratedColumn<String>(
    'counterparty',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _paymentModeMeta = const VerificationMeta(
    'paymentMode',
  );
  @override
  late final GeneratedColumn<String> paymentMode = GeneratedColumn<String>(
    'payment_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('OTHER'),
  );
  static const VerificationMeta _referenceIdMeta = const VerificationMeta(
    'referenceId',
  );
  @override
  late final GeneratedColumn<String> referenceId = GeneratedColumn<String>(
    'reference_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<double?, int> balanceAfter =
      GeneratedColumn<int>(
        'balance_after',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<double?>($BankTransactionsTable.$converterbalanceAftern);
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('sms'),
  );
  static const VerificationMeta _transferTagMeta = const VerificationMeta(
    'transferTag',
  );
  @override
  late final GeneratedColumn<String> transferTag = GeneratedColumn<String>(
    'transfer_tag',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dedupeKeyMeta = const VerificationMeta(
    'dedupeKey',
  );
  @override
  late final GeneratedColumn<String> dedupeKey = GeneratedColumn<String>(
    'dedupe_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    accountId,
    txDate,
    amount,
    direction,
    counterparty,
    paymentMode,
    referenceId,
    balanceAfter,
    source,
    transferTag,
    dedupeKey,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bank_transactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<BankTransactionEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('tx_date')) {
      context.handle(
        _txDateMeta,
        txDate.isAcceptableOrUnknown(data['tx_date']!, _txDateMeta),
      );
    } else if (isInserting) {
      context.missing(_txDateMeta);
    }
    if (data.containsKey('direction')) {
      context.handle(
        _directionMeta,
        direction.isAcceptableOrUnknown(data['direction']!, _directionMeta),
      );
    } else if (isInserting) {
      context.missing(_directionMeta);
    }
    if (data.containsKey('counterparty')) {
      context.handle(
        _counterpartyMeta,
        counterparty.isAcceptableOrUnknown(
          data['counterparty']!,
          _counterpartyMeta,
        ),
      );
    }
    if (data.containsKey('payment_mode')) {
      context.handle(
        _paymentModeMeta,
        paymentMode.isAcceptableOrUnknown(
          data['payment_mode']!,
          _paymentModeMeta,
        ),
      );
    }
    if (data.containsKey('reference_id')) {
      context.handle(
        _referenceIdMeta,
        referenceId.isAcceptableOrUnknown(
          data['reference_id']!,
          _referenceIdMeta,
        ),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('transfer_tag')) {
      context.handle(
        _transferTagMeta,
        transferTag.isAcceptableOrUnknown(
          data['transfer_tag']!,
          _transferTagMeta,
        ),
      );
    }
    if (data.containsKey('dedupe_key')) {
      context.handle(
        _dedupeKeyMeta,
        dedupeKey.isAcceptableOrUnknown(data['dedupe_key']!, _dedupeKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dedupeKeyMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BankTransactionEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BankTransactionEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}account_id'],
      )!,
      txDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}tx_date'],
      )!,
      amount: $BankTransactionsTable.$converteramount.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}amount'],
        )!,
      ),
      direction: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}direction'],
      )!,
      counterparty: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}counterparty'],
      )!,
      paymentMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payment_mode'],
      )!,
      referenceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference_id'],
      ),
      balanceAfter: $BankTransactionsTable.$converterbalanceAftern.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}balance_after'],
        ),
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      transferTag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transfer_tag'],
      ),
      dedupeKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dedupe_key'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $BankTransactionsTable createAlias(String alias) {
    return $BankTransactionsTable(attachedDatabase, alias);
  }

  static TypeConverter<double, int> $converteramount = const PaiseConverter();
  static TypeConverter<double, int> $converterbalanceAfter =
      const PaiseConverter();
  static TypeConverter<double?, int?> $converterbalanceAftern =
      NullAwareTypeConverter.wrap($converterbalanceAfter);
}

class BankTransactionEntry extends DataClass
    implements Insertable<BankTransactionEntry> {
  final int id;
  final int accountId;
  final DateTime txDate;
  final double amount;
  final String direction;
  final String counterparty;
  final String paymentMode;
  final String? referenceId;
  final double? balanceAfter;
  final String source;
  final String? transferTag;
  final String dedupeKey;
  final DateTime createdAt;
  const BankTransactionEntry({
    required this.id,
    required this.accountId,
    required this.txDate,
    required this.amount,
    required this.direction,
    required this.counterparty,
    required this.paymentMode,
    this.referenceId,
    this.balanceAfter,
    required this.source,
    this.transferTag,
    required this.dedupeKey,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['account_id'] = Variable<int>(accountId);
    map['tx_date'] = Variable<DateTime>(txDate);
    {
      map['amount'] = Variable<int>(
        $BankTransactionsTable.$converteramount.toSql(amount),
      );
    }
    map['direction'] = Variable<String>(direction);
    map['counterparty'] = Variable<String>(counterparty);
    map['payment_mode'] = Variable<String>(paymentMode);
    if (!nullToAbsent || referenceId != null) {
      map['reference_id'] = Variable<String>(referenceId);
    }
    if (!nullToAbsent || balanceAfter != null) {
      map['balance_after'] = Variable<int>(
        $BankTransactionsTable.$converterbalanceAftern.toSql(balanceAfter),
      );
    }
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || transferTag != null) {
      map['transfer_tag'] = Variable<String>(transferTag);
    }
    map['dedupe_key'] = Variable<String>(dedupeKey);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  BankTransactionsCompanion toCompanion(bool nullToAbsent) {
    return BankTransactionsCompanion(
      id: Value(id),
      accountId: Value(accountId),
      txDate: Value(txDate),
      amount: Value(amount),
      direction: Value(direction),
      counterparty: Value(counterparty),
      paymentMode: Value(paymentMode),
      referenceId: referenceId == null && nullToAbsent
          ? const Value.absent()
          : Value(referenceId),
      balanceAfter: balanceAfter == null && nullToAbsent
          ? const Value.absent()
          : Value(balanceAfter),
      source: Value(source),
      transferTag: transferTag == null && nullToAbsent
          ? const Value.absent()
          : Value(transferTag),
      dedupeKey: Value(dedupeKey),
      createdAt: Value(createdAt),
    );
  }

  factory BankTransactionEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BankTransactionEntry(
      id: serializer.fromJson<int>(json['id']),
      accountId: serializer.fromJson<int>(json['accountId']),
      txDate: serializer.fromJson<DateTime>(json['txDate']),
      amount: serializer.fromJson<double>(json['amount']),
      direction: serializer.fromJson<String>(json['direction']),
      counterparty: serializer.fromJson<String>(json['counterparty']),
      paymentMode: serializer.fromJson<String>(json['paymentMode']),
      referenceId: serializer.fromJson<String?>(json['referenceId']),
      balanceAfter: serializer.fromJson<double?>(json['balanceAfter']),
      source: serializer.fromJson<String>(json['source']),
      transferTag: serializer.fromJson<String?>(json['transferTag']),
      dedupeKey: serializer.fromJson<String>(json['dedupeKey']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'accountId': serializer.toJson<int>(accountId),
      'txDate': serializer.toJson<DateTime>(txDate),
      'amount': serializer.toJson<double>(amount),
      'direction': serializer.toJson<String>(direction),
      'counterparty': serializer.toJson<String>(counterparty),
      'paymentMode': serializer.toJson<String>(paymentMode),
      'referenceId': serializer.toJson<String?>(referenceId),
      'balanceAfter': serializer.toJson<double?>(balanceAfter),
      'source': serializer.toJson<String>(source),
      'transferTag': serializer.toJson<String?>(transferTag),
      'dedupeKey': serializer.toJson<String>(dedupeKey),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  BankTransactionEntry copyWith({
    int? id,
    int? accountId,
    DateTime? txDate,
    double? amount,
    String? direction,
    String? counterparty,
    String? paymentMode,
    Value<String?> referenceId = const Value.absent(),
    Value<double?> balanceAfter = const Value.absent(),
    String? source,
    Value<String?> transferTag = const Value.absent(),
    String? dedupeKey,
    DateTime? createdAt,
  }) => BankTransactionEntry(
    id: id ?? this.id,
    accountId: accountId ?? this.accountId,
    txDate: txDate ?? this.txDate,
    amount: amount ?? this.amount,
    direction: direction ?? this.direction,
    counterparty: counterparty ?? this.counterparty,
    paymentMode: paymentMode ?? this.paymentMode,
    referenceId: referenceId.present ? referenceId.value : this.referenceId,
    balanceAfter: balanceAfter.present ? balanceAfter.value : this.balanceAfter,
    source: source ?? this.source,
    transferTag: transferTag.present ? transferTag.value : this.transferTag,
    dedupeKey: dedupeKey ?? this.dedupeKey,
    createdAt: createdAt ?? this.createdAt,
  );
  BankTransactionEntry copyWithCompanion(BankTransactionsCompanion data) {
    return BankTransactionEntry(
      id: data.id.present ? data.id.value : this.id,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      txDate: data.txDate.present ? data.txDate.value : this.txDate,
      amount: data.amount.present ? data.amount.value : this.amount,
      direction: data.direction.present ? data.direction.value : this.direction,
      counterparty: data.counterparty.present
          ? data.counterparty.value
          : this.counterparty,
      paymentMode: data.paymentMode.present
          ? data.paymentMode.value
          : this.paymentMode,
      referenceId: data.referenceId.present
          ? data.referenceId.value
          : this.referenceId,
      balanceAfter: data.balanceAfter.present
          ? data.balanceAfter.value
          : this.balanceAfter,
      source: data.source.present ? data.source.value : this.source,
      transferTag: data.transferTag.present
          ? data.transferTag.value
          : this.transferTag,
      dedupeKey: data.dedupeKey.present ? data.dedupeKey.value : this.dedupeKey,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BankTransactionEntry(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('txDate: $txDate, ')
          ..write('amount: $amount, ')
          ..write('direction: $direction, ')
          ..write('counterparty: $counterparty, ')
          ..write('paymentMode: $paymentMode, ')
          ..write('referenceId: $referenceId, ')
          ..write('balanceAfter: $balanceAfter, ')
          ..write('source: $source, ')
          ..write('transferTag: $transferTag, ')
          ..write('dedupeKey: $dedupeKey, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    accountId,
    txDate,
    amount,
    direction,
    counterparty,
    paymentMode,
    referenceId,
    balanceAfter,
    source,
    transferTag,
    dedupeKey,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BankTransactionEntry &&
          other.id == this.id &&
          other.accountId == this.accountId &&
          other.txDate == this.txDate &&
          other.amount == this.amount &&
          other.direction == this.direction &&
          other.counterparty == this.counterparty &&
          other.paymentMode == this.paymentMode &&
          other.referenceId == this.referenceId &&
          other.balanceAfter == this.balanceAfter &&
          other.source == this.source &&
          other.transferTag == this.transferTag &&
          other.dedupeKey == this.dedupeKey &&
          other.createdAt == this.createdAt);
}

class BankTransactionsCompanion extends UpdateCompanion<BankTransactionEntry> {
  final Value<int> id;
  final Value<int> accountId;
  final Value<DateTime> txDate;
  final Value<double> amount;
  final Value<String> direction;
  final Value<String> counterparty;
  final Value<String> paymentMode;
  final Value<String?> referenceId;
  final Value<double?> balanceAfter;
  final Value<String> source;
  final Value<String?> transferTag;
  final Value<String> dedupeKey;
  final Value<DateTime> createdAt;
  const BankTransactionsCompanion({
    this.id = const Value.absent(),
    this.accountId = const Value.absent(),
    this.txDate = const Value.absent(),
    this.amount = const Value.absent(),
    this.direction = const Value.absent(),
    this.counterparty = const Value.absent(),
    this.paymentMode = const Value.absent(),
    this.referenceId = const Value.absent(),
    this.balanceAfter = const Value.absent(),
    this.source = const Value.absent(),
    this.transferTag = const Value.absent(),
    this.dedupeKey = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  BankTransactionsCompanion.insert({
    this.id = const Value.absent(),
    required int accountId,
    required DateTime txDate,
    required double amount,
    required String direction,
    this.counterparty = const Value.absent(),
    this.paymentMode = const Value.absent(),
    this.referenceId = const Value.absent(),
    this.balanceAfter = const Value.absent(),
    this.source = const Value.absent(),
    this.transferTag = const Value.absent(),
    required String dedupeKey,
    this.createdAt = const Value.absent(),
  }) : accountId = Value(accountId),
       txDate = Value(txDate),
       amount = Value(amount),
       direction = Value(direction),
       dedupeKey = Value(dedupeKey);
  static Insertable<BankTransactionEntry> custom({
    Expression<int>? id,
    Expression<int>? accountId,
    Expression<DateTime>? txDate,
    Expression<int>? amount,
    Expression<String>? direction,
    Expression<String>? counterparty,
    Expression<String>? paymentMode,
    Expression<String>? referenceId,
    Expression<int>? balanceAfter,
    Expression<String>? source,
    Expression<String>? transferTag,
    Expression<String>? dedupeKey,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (accountId != null) 'account_id': accountId,
      if (txDate != null) 'tx_date': txDate,
      if (amount != null) 'amount': amount,
      if (direction != null) 'direction': direction,
      if (counterparty != null) 'counterparty': counterparty,
      if (paymentMode != null) 'payment_mode': paymentMode,
      if (referenceId != null) 'reference_id': referenceId,
      if (balanceAfter != null) 'balance_after': balanceAfter,
      if (source != null) 'source': source,
      if (transferTag != null) 'transfer_tag': transferTag,
      if (dedupeKey != null) 'dedupe_key': dedupeKey,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  BankTransactionsCompanion copyWith({
    Value<int>? id,
    Value<int>? accountId,
    Value<DateTime>? txDate,
    Value<double>? amount,
    Value<String>? direction,
    Value<String>? counterparty,
    Value<String>? paymentMode,
    Value<String?>? referenceId,
    Value<double?>? balanceAfter,
    Value<String>? source,
    Value<String?>? transferTag,
    Value<String>? dedupeKey,
    Value<DateTime>? createdAt,
  }) {
    return BankTransactionsCompanion(
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      txDate: txDate ?? this.txDate,
      amount: amount ?? this.amount,
      direction: direction ?? this.direction,
      counterparty: counterparty ?? this.counterparty,
      paymentMode: paymentMode ?? this.paymentMode,
      referenceId: referenceId ?? this.referenceId,
      balanceAfter: balanceAfter ?? this.balanceAfter,
      source: source ?? this.source,
      transferTag: transferTag ?? this.transferTag,
      dedupeKey: dedupeKey ?? this.dedupeKey,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<int>(accountId.value);
    }
    if (txDate.present) {
      map['tx_date'] = Variable<DateTime>(txDate.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(
        $BankTransactionsTable.$converteramount.toSql(amount.value),
      );
    }
    if (direction.present) {
      map['direction'] = Variable<String>(direction.value);
    }
    if (counterparty.present) {
      map['counterparty'] = Variable<String>(counterparty.value);
    }
    if (paymentMode.present) {
      map['payment_mode'] = Variable<String>(paymentMode.value);
    }
    if (referenceId.present) {
      map['reference_id'] = Variable<String>(referenceId.value);
    }
    if (balanceAfter.present) {
      map['balance_after'] = Variable<int>(
        $BankTransactionsTable.$converterbalanceAftern.toSql(
          balanceAfter.value,
        ),
      );
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (transferTag.present) {
      map['transfer_tag'] = Variable<String>(transferTag.value);
    }
    if (dedupeKey.present) {
      map['dedupe_key'] = Variable<String>(dedupeKey.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BankTransactionsCompanion(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('txDate: $txDate, ')
          ..write('amount: $amount, ')
          ..write('direction: $direction, ')
          ..write('counterparty: $counterparty, ')
          ..write('paymentMode: $paymentMode, ')
          ..write('referenceId: $referenceId, ')
          ..write('balanceAfter: $balanceAfter, ')
          ..write('source: $source, ')
          ..write('transferTag: $transferTag, ')
          ..write('dedupeKey: $dedupeKey, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $LoansTable extends Loans with TableInfo<$LoansTable, LoanEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LoansTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _firstTrackedMonthMeta = const VerificationMeta(
    'firstTrackedMonth',
  );
  @override
  late final GeneratedColumn<DateTime> firstTrackedMonth =
      GeneratedColumn<DateTime>(
        'first_tracked_month',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _lenderNameMeta = const VerificationMeta(
    'lenderName',
  );
  @override
  late final GeneratedColumn<String> lenderName = GeneratedColumn<String>(
    'lender_name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 80,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _loanNameMeta = const VerificationMeta(
    'loanName',
  );
  @override
  late final GeneratedColumn<String> loanName = GeneratedColumn<String>(
    'loan_name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 80,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _loanTypeMeta = const VerificationMeta(
    'loanType',
  );
  @override
  late final GeneratedColumn<String> loanType = GeneratedColumn<String>(
    'loan_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Personal'),
  );
  @override
  late final GeneratedColumnWithTypeConverter<double, int> emiAmount =
      GeneratedColumn<int>(
        'emi_amount',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      ).withConverter<double>($LoansTable.$converteremiAmount);
  static const VerificationMeta _emiDayMeta = const VerificationMeta('emiDay');
  @override
  late final GeneratedColumn<int> emiDay = GeneratedColumn<int>(
    'emi_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalEmisMeta = const VerificationMeta(
    'totalEmis',
  );
  @override
  late final GeneratedColumn<int> totalEmis = GeneratedColumn<int>(
    'total_emis',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _paidEmisMeta = const VerificationMeta(
    'paidEmis',
  );
  @override
  late final GeneratedColumn<int> paidEmis = GeneratedColumn<int>(
    'paid_emis',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _linkedBankAccountIdMeta =
      const VerificationMeta('linkedBankAccountId');
  @override
  late final GeneratedColumn<int> linkedBankAccountId = GeneratedColumn<int>(
    'linked_bank_account_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES bank_accounts (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _paidMonthMeta = const VerificationMeta(
    'paidMonth',
  );
  @override
  late final GeneratedColumn<int> paidMonth = GeneratedColumn<int>(
    'paid_month',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isPaidThisMonthMeta = const VerificationMeta(
    'isPaidThisMonth',
  );
  @override
  late final GeneratedColumn<bool> isPaidThisMonth = GeneratedColumn<bool>(
    'is_paid_this_month',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_paid_this_month" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _skinIdMeta = const VerificationMeta('skinId');
  @override
  late final GeneratedColumn<String> skinId = GeneratedColumn<String>(
    'skin_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('brushed_obsidian'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    firstTrackedMonth,
    id,
    lenderName,
    loanName,
    loanType,
    emiAmount,
    emiDay,
    totalEmis,
    paidEmis,
    linkedBankAccountId,
    paidMonth,
    isPaidThisMonth,
    skinId,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'loans';
  @override
  VerificationContext validateIntegrity(
    Insertable<LoanEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('first_tracked_month')) {
      context.handle(
        _firstTrackedMonthMeta,
        firstTrackedMonth.isAcceptableOrUnknown(
          data['first_tracked_month']!,
          _firstTrackedMonthMeta,
        ),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('lender_name')) {
      context.handle(
        _lenderNameMeta,
        lenderName.isAcceptableOrUnknown(data['lender_name']!, _lenderNameMeta),
      );
    } else if (isInserting) {
      context.missing(_lenderNameMeta);
    }
    if (data.containsKey('loan_name')) {
      context.handle(
        _loanNameMeta,
        loanName.isAcceptableOrUnknown(data['loan_name']!, _loanNameMeta),
      );
    } else if (isInserting) {
      context.missing(_loanNameMeta);
    }
    if (data.containsKey('loan_type')) {
      context.handle(
        _loanTypeMeta,
        loanType.isAcceptableOrUnknown(data['loan_type']!, _loanTypeMeta),
      );
    }
    if (data.containsKey('emi_day')) {
      context.handle(
        _emiDayMeta,
        emiDay.isAcceptableOrUnknown(data['emi_day']!, _emiDayMeta),
      );
    } else if (isInserting) {
      context.missing(_emiDayMeta);
    }
    if (data.containsKey('total_emis')) {
      context.handle(
        _totalEmisMeta,
        totalEmis.isAcceptableOrUnknown(data['total_emis']!, _totalEmisMeta),
      );
    } else if (isInserting) {
      context.missing(_totalEmisMeta);
    }
    if (data.containsKey('paid_emis')) {
      context.handle(
        _paidEmisMeta,
        paidEmis.isAcceptableOrUnknown(data['paid_emis']!, _paidEmisMeta),
      );
    }
    if (data.containsKey('linked_bank_account_id')) {
      context.handle(
        _linkedBankAccountIdMeta,
        linkedBankAccountId.isAcceptableOrUnknown(
          data['linked_bank_account_id']!,
          _linkedBankAccountIdMeta,
        ),
      );
    }
    if (data.containsKey('paid_month')) {
      context.handle(
        _paidMonthMeta,
        paidMonth.isAcceptableOrUnknown(data['paid_month']!, _paidMonthMeta),
      );
    }
    if (data.containsKey('is_paid_this_month')) {
      context.handle(
        _isPaidThisMonthMeta,
        isPaidThisMonth.isAcceptableOrUnknown(
          data['is_paid_this_month']!,
          _isPaidThisMonthMeta,
        ),
      );
    }
    if (data.containsKey('skin_id')) {
      context.handle(
        _skinIdMeta,
        skinId.isAcceptableOrUnknown(data['skin_id']!, _skinIdMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LoanEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LoanEntry(
      firstTrackedMonth: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}first_tracked_month'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      lenderName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lender_name'],
      )!,
      loanName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}loan_name'],
      )!,
      loanType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}loan_type'],
      )!,
      emiAmount: $LoansTable.$converteremiAmount.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}emi_amount'],
        )!,
      ),
      emiDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}emi_day'],
      )!,
      totalEmis: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_emis'],
      )!,
      paidEmis: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}paid_emis'],
      )!,
      linkedBankAccountId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}linked_bank_account_id'],
      ),
      paidMonth: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}paid_month'],
      ),
      isPaidThisMonth: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_paid_this_month'],
      )!,
      skinId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}skin_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $LoansTable createAlias(String alias) {
    return $LoansTable(attachedDatabase, alias);
  }

  static TypeConverter<double, int> $converteremiAmount =
      const PaiseConverter();
}

class LoanEntry extends DataClass implements Insertable<LoanEntry> {
  final DateTime? firstTrackedMonth;
  final int id;
  final String lenderName;
  final String loanName;
  final String loanType;
  final double emiAmount;
  final int emiDay;
  final int totalEmis;
  final int paidEmis;
  final int? linkedBankAccountId;
  final int? paidMonth;
  final bool isPaidThisMonth;
  final String skinId;
  final DateTime createdAt;
  const LoanEntry({
    this.firstTrackedMonth,
    required this.id,
    required this.lenderName,
    required this.loanName,
    required this.loanType,
    required this.emiAmount,
    required this.emiDay,
    required this.totalEmis,
    required this.paidEmis,
    this.linkedBankAccountId,
    this.paidMonth,
    required this.isPaidThisMonth,
    required this.skinId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || firstTrackedMonth != null) {
      map['first_tracked_month'] = Variable<DateTime>(firstTrackedMonth);
    }
    map['id'] = Variable<int>(id);
    map['lender_name'] = Variable<String>(lenderName);
    map['loan_name'] = Variable<String>(loanName);
    map['loan_type'] = Variable<String>(loanType);
    {
      map['emi_amount'] = Variable<int>(
        $LoansTable.$converteremiAmount.toSql(emiAmount),
      );
    }
    map['emi_day'] = Variable<int>(emiDay);
    map['total_emis'] = Variable<int>(totalEmis);
    map['paid_emis'] = Variable<int>(paidEmis);
    if (!nullToAbsent || linkedBankAccountId != null) {
      map['linked_bank_account_id'] = Variable<int>(linkedBankAccountId);
    }
    if (!nullToAbsent || paidMonth != null) {
      map['paid_month'] = Variable<int>(paidMonth);
    }
    map['is_paid_this_month'] = Variable<bool>(isPaidThisMonth);
    map['skin_id'] = Variable<String>(skinId);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  LoansCompanion toCompanion(bool nullToAbsent) {
    return LoansCompanion(
      firstTrackedMonth: firstTrackedMonth == null && nullToAbsent
          ? const Value.absent()
          : Value(firstTrackedMonth),
      id: Value(id),
      lenderName: Value(lenderName),
      loanName: Value(loanName),
      loanType: Value(loanType),
      emiAmount: Value(emiAmount),
      emiDay: Value(emiDay),
      totalEmis: Value(totalEmis),
      paidEmis: Value(paidEmis),
      linkedBankAccountId: linkedBankAccountId == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedBankAccountId),
      paidMonth: paidMonth == null && nullToAbsent
          ? const Value.absent()
          : Value(paidMonth),
      isPaidThisMonth: Value(isPaidThisMonth),
      skinId: Value(skinId),
      createdAt: Value(createdAt),
    );
  }

  factory LoanEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LoanEntry(
      firstTrackedMonth: serializer.fromJson<DateTime?>(
        json['firstTrackedMonth'],
      ),
      id: serializer.fromJson<int>(json['id']),
      lenderName: serializer.fromJson<String>(json['lenderName']),
      loanName: serializer.fromJson<String>(json['loanName']),
      loanType: serializer.fromJson<String>(json['loanType']),
      emiAmount: serializer.fromJson<double>(json['emiAmount']),
      emiDay: serializer.fromJson<int>(json['emiDay']),
      totalEmis: serializer.fromJson<int>(json['totalEmis']),
      paidEmis: serializer.fromJson<int>(json['paidEmis']),
      linkedBankAccountId: serializer.fromJson<int?>(
        json['linkedBankAccountId'],
      ),
      paidMonth: serializer.fromJson<int?>(json['paidMonth']),
      isPaidThisMonth: serializer.fromJson<bool>(json['isPaidThisMonth']),
      skinId: serializer.fromJson<String>(json['skinId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'firstTrackedMonth': serializer.toJson<DateTime?>(firstTrackedMonth),
      'id': serializer.toJson<int>(id),
      'lenderName': serializer.toJson<String>(lenderName),
      'loanName': serializer.toJson<String>(loanName),
      'loanType': serializer.toJson<String>(loanType),
      'emiAmount': serializer.toJson<double>(emiAmount),
      'emiDay': serializer.toJson<int>(emiDay),
      'totalEmis': serializer.toJson<int>(totalEmis),
      'paidEmis': serializer.toJson<int>(paidEmis),
      'linkedBankAccountId': serializer.toJson<int?>(linkedBankAccountId),
      'paidMonth': serializer.toJson<int?>(paidMonth),
      'isPaidThisMonth': serializer.toJson<bool>(isPaidThisMonth),
      'skinId': serializer.toJson<String>(skinId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  LoanEntry copyWith({
    Value<DateTime?> firstTrackedMonth = const Value.absent(),
    int? id,
    String? lenderName,
    String? loanName,
    String? loanType,
    double? emiAmount,
    int? emiDay,
    int? totalEmis,
    int? paidEmis,
    Value<int?> linkedBankAccountId = const Value.absent(),
    Value<int?> paidMonth = const Value.absent(),
    bool? isPaidThisMonth,
    String? skinId,
    DateTime? createdAt,
  }) => LoanEntry(
    firstTrackedMonth: firstTrackedMonth.present
        ? firstTrackedMonth.value
        : this.firstTrackedMonth,
    id: id ?? this.id,
    lenderName: lenderName ?? this.lenderName,
    loanName: loanName ?? this.loanName,
    loanType: loanType ?? this.loanType,
    emiAmount: emiAmount ?? this.emiAmount,
    emiDay: emiDay ?? this.emiDay,
    totalEmis: totalEmis ?? this.totalEmis,
    paidEmis: paidEmis ?? this.paidEmis,
    linkedBankAccountId: linkedBankAccountId.present
        ? linkedBankAccountId.value
        : this.linkedBankAccountId,
    paidMonth: paidMonth.present ? paidMonth.value : this.paidMonth,
    isPaidThisMonth: isPaidThisMonth ?? this.isPaidThisMonth,
    skinId: skinId ?? this.skinId,
    createdAt: createdAt ?? this.createdAt,
  );
  LoanEntry copyWithCompanion(LoansCompanion data) {
    return LoanEntry(
      firstTrackedMonth: data.firstTrackedMonth.present
          ? data.firstTrackedMonth.value
          : this.firstTrackedMonth,
      id: data.id.present ? data.id.value : this.id,
      lenderName: data.lenderName.present
          ? data.lenderName.value
          : this.lenderName,
      loanName: data.loanName.present ? data.loanName.value : this.loanName,
      loanType: data.loanType.present ? data.loanType.value : this.loanType,
      emiAmount: data.emiAmount.present ? data.emiAmount.value : this.emiAmount,
      emiDay: data.emiDay.present ? data.emiDay.value : this.emiDay,
      totalEmis: data.totalEmis.present ? data.totalEmis.value : this.totalEmis,
      paidEmis: data.paidEmis.present ? data.paidEmis.value : this.paidEmis,
      linkedBankAccountId: data.linkedBankAccountId.present
          ? data.linkedBankAccountId.value
          : this.linkedBankAccountId,
      paidMonth: data.paidMonth.present ? data.paidMonth.value : this.paidMonth,
      isPaidThisMonth: data.isPaidThisMonth.present
          ? data.isPaidThisMonth.value
          : this.isPaidThisMonth,
      skinId: data.skinId.present ? data.skinId.value : this.skinId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LoanEntry(')
          ..write('firstTrackedMonth: $firstTrackedMonth, ')
          ..write('id: $id, ')
          ..write('lenderName: $lenderName, ')
          ..write('loanName: $loanName, ')
          ..write('loanType: $loanType, ')
          ..write('emiAmount: $emiAmount, ')
          ..write('emiDay: $emiDay, ')
          ..write('totalEmis: $totalEmis, ')
          ..write('paidEmis: $paidEmis, ')
          ..write('linkedBankAccountId: $linkedBankAccountId, ')
          ..write('paidMonth: $paidMonth, ')
          ..write('isPaidThisMonth: $isPaidThisMonth, ')
          ..write('skinId: $skinId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    firstTrackedMonth,
    id,
    lenderName,
    loanName,
    loanType,
    emiAmount,
    emiDay,
    totalEmis,
    paidEmis,
    linkedBankAccountId,
    paidMonth,
    isPaidThisMonth,
    skinId,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LoanEntry &&
          other.firstTrackedMonth == this.firstTrackedMonth &&
          other.id == this.id &&
          other.lenderName == this.lenderName &&
          other.loanName == this.loanName &&
          other.loanType == this.loanType &&
          other.emiAmount == this.emiAmount &&
          other.emiDay == this.emiDay &&
          other.totalEmis == this.totalEmis &&
          other.paidEmis == this.paidEmis &&
          other.linkedBankAccountId == this.linkedBankAccountId &&
          other.paidMonth == this.paidMonth &&
          other.isPaidThisMonth == this.isPaidThisMonth &&
          other.skinId == this.skinId &&
          other.createdAt == this.createdAt);
}

class LoansCompanion extends UpdateCompanion<LoanEntry> {
  final Value<DateTime?> firstTrackedMonth;
  final Value<int> id;
  final Value<String> lenderName;
  final Value<String> loanName;
  final Value<String> loanType;
  final Value<double> emiAmount;
  final Value<int> emiDay;
  final Value<int> totalEmis;
  final Value<int> paidEmis;
  final Value<int?> linkedBankAccountId;
  final Value<int?> paidMonth;
  final Value<bool> isPaidThisMonth;
  final Value<String> skinId;
  final Value<DateTime> createdAt;
  const LoansCompanion({
    this.firstTrackedMonth = const Value.absent(),
    this.id = const Value.absent(),
    this.lenderName = const Value.absent(),
    this.loanName = const Value.absent(),
    this.loanType = const Value.absent(),
    this.emiAmount = const Value.absent(),
    this.emiDay = const Value.absent(),
    this.totalEmis = const Value.absent(),
    this.paidEmis = const Value.absent(),
    this.linkedBankAccountId = const Value.absent(),
    this.paidMonth = const Value.absent(),
    this.isPaidThisMonth = const Value.absent(),
    this.skinId = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  LoansCompanion.insert({
    this.firstTrackedMonth = const Value.absent(),
    this.id = const Value.absent(),
    required String lenderName,
    required String loanName,
    this.loanType = const Value.absent(),
    this.emiAmount = const Value.absent(),
    required int emiDay,
    required int totalEmis,
    this.paidEmis = const Value.absent(),
    this.linkedBankAccountId = const Value.absent(),
    this.paidMonth = const Value.absent(),
    this.isPaidThisMonth = const Value.absent(),
    this.skinId = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : lenderName = Value(lenderName),
       loanName = Value(loanName),
       emiDay = Value(emiDay),
       totalEmis = Value(totalEmis);
  static Insertable<LoanEntry> custom({
    Expression<DateTime>? firstTrackedMonth,
    Expression<int>? id,
    Expression<String>? lenderName,
    Expression<String>? loanName,
    Expression<String>? loanType,
    Expression<int>? emiAmount,
    Expression<int>? emiDay,
    Expression<int>? totalEmis,
    Expression<int>? paidEmis,
    Expression<int>? linkedBankAccountId,
    Expression<int>? paidMonth,
    Expression<bool>? isPaidThisMonth,
    Expression<String>? skinId,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (firstTrackedMonth != null) 'first_tracked_month': firstTrackedMonth,
      if (id != null) 'id': id,
      if (lenderName != null) 'lender_name': lenderName,
      if (loanName != null) 'loan_name': loanName,
      if (loanType != null) 'loan_type': loanType,
      if (emiAmount != null) 'emi_amount': emiAmount,
      if (emiDay != null) 'emi_day': emiDay,
      if (totalEmis != null) 'total_emis': totalEmis,
      if (paidEmis != null) 'paid_emis': paidEmis,
      if (linkedBankAccountId != null)
        'linked_bank_account_id': linkedBankAccountId,
      if (paidMonth != null) 'paid_month': paidMonth,
      if (isPaidThisMonth != null) 'is_paid_this_month': isPaidThisMonth,
      if (skinId != null) 'skin_id': skinId,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  LoansCompanion copyWith({
    Value<DateTime?>? firstTrackedMonth,
    Value<int>? id,
    Value<String>? lenderName,
    Value<String>? loanName,
    Value<String>? loanType,
    Value<double>? emiAmount,
    Value<int>? emiDay,
    Value<int>? totalEmis,
    Value<int>? paidEmis,
    Value<int?>? linkedBankAccountId,
    Value<int?>? paidMonth,
    Value<bool>? isPaidThisMonth,
    Value<String>? skinId,
    Value<DateTime>? createdAt,
  }) {
    return LoansCompanion(
      firstTrackedMonth: firstTrackedMonth ?? this.firstTrackedMonth,
      id: id ?? this.id,
      lenderName: lenderName ?? this.lenderName,
      loanName: loanName ?? this.loanName,
      loanType: loanType ?? this.loanType,
      emiAmount: emiAmount ?? this.emiAmount,
      emiDay: emiDay ?? this.emiDay,
      totalEmis: totalEmis ?? this.totalEmis,
      paidEmis: paidEmis ?? this.paidEmis,
      linkedBankAccountId: linkedBankAccountId ?? this.linkedBankAccountId,
      paidMonth: paidMonth ?? this.paidMonth,
      isPaidThisMonth: isPaidThisMonth ?? this.isPaidThisMonth,
      skinId: skinId ?? this.skinId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (firstTrackedMonth.present) {
      map['first_tracked_month'] = Variable<DateTime>(firstTrackedMonth.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (lenderName.present) {
      map['lender_name'] = Variable<String>(lenderName.value);
    }
    if (loanName.present) {
      map['loan_name'] = Variable<String>(loanName.value);
    }
    if (loanType.present) {
      map['loan_type'] = Variable<String>(loanType.value);
    }
    if (emiAmount.present) {
      map['emi_amount'] = Variable<int>(
        $LoansTable.$converteremiAmount.toSql(emiAmount.value),
      );
    }
    if (emiDay.present) {
      map['emi_day'] = Variable<int>(emiDay.value);
    }
    if (totalEmis.present) {
      map['total_emis'] = Variable<int>(totalEmis.value);
    }
    if (paidEmis.present) {
      map['paid_emis'] = Variable<int>(paidEmis.value);
    }
    if (linkedBankAccountId.present) {
      map['linked_bank_account_id'] = Variable<int>(linkedBankAccountId.value);
    }
    if (paidMonth.present) {
      map['paid_month'] = Variable<int>(paidMonth.value);
    }
    if (isPaidThisMonth.present) {
      map['is_paid_this_month'] = Variable<bool>(isPaidThisMonth.value);
    }
    if (skinId.present) {
      map['skin_id'] = Variable<String>(skinId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LoansCompanion(')
          ..write('firstTrackedMonth: $firstTrackedMonth, ')
          ..write('id: $id, ')
          ..write('lenderName: $lenderName, ')
          ..write('loanName: $loanName, ')
          ..write('loanType: $loanType, ')
          ..write('emiAmount: $emiAmount, ')
          ..write('emiDay: $emiDay, ')
          ..write('totalEmis: $totalEmis, ')
          ..write('paidEmis: $paidEmis, ')
          ..write('linkedBankAccountId: $linkedBankAccountId, ')
          ..write('paidMonth: $paidMonth, ')
          ..write('isPaidThisMonth: $isPaidThisMonth, ')
          ..write('skinId: $skinId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $PaymentHistoryTable extends PaymentHistory
    with TableInfo<$PaymentHistoryTable, PaymentHistoryEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PaymentHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _referenceHashMeta = const VerificationMeta(
    'referenceHash',
  );
  @override
  late final GeneratedColumn<String> referenceHash = GeneratedColumn<String>(
    'reference_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ownsDebitMeta = const VerificationMeta(
    'ownsDebit',
  );
  @override
  late final GeneratedColumn<bool> ownsDebit = GeneratedColumn<bool>(
    'owns_debit',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("owns_debit" IN (0, 1))',
    ),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _entityTypeMeta = const VerificationMeta(
    'entityType',
  );
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
    'entity_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<int> entityId = GeneratedColumn<int>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<double, int> amount =
      GeneratedColumn<int>(
        'amount',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<double>($PaymentHistoryTable.$converteramount);
  static const VerificationMeta _paidAtMeta = const VerificationMeta('paidAt');
  @override
  late final GeneratedColumn<DateTime> paidAt = GeneratedColumn<DateTime>(
    'paid_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _sourceSmsKeyMeta = const VerificationMeta(
    'sourceSmsKey',
  );
  @override
  late final GeneratedColumn<String> sourceSmsKey = GeneratedColumn<String>(
    'source_sms_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cycleAtMeta = const VerificationMeta(
    'cycleAt',
  );
  @override
  late final GeneratedColumn<DateTime> cycleAt = GeneratedColumn<DateTime>(
    'cycle_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bankTxIdMeta = const VerificationMeta(
    'bankTxId',
  );
  @override
  late final GeneratedColumn<int> bankTxId = GeneratedColumn<int>(
    'bank_tx_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES bank_transactions (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _isRevertedMeta = const VerificationMeta(
    'isReverted',
  );
  @override
  late final GeneratedColumn<bool> isReverted = GeneratedColumn<bool>(
    'is_reverted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_reverted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    referenceHash,
    ownsDebit,
    id,
    entityType,
    entityId,
    amount,
    paidAt,
    note,
    sourceSmsKey,
    cycleAt,
    bankTxId,
    isReverted,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'payment_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<PaymentHistoryEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('reference_hash')) {
      context.handle(
        _referenceHashMeta,
        referenceHash.isAcceptableOrUnknown(
          data['reference_hash']!,
          _referenceHashMeta,
        ),
      );
    }
    if (data.containsKey('owns_debit')) {
      context.handle(
        _ownsDebitMeta,
        ownsDebit.isAcceptableOrUnknown(data['owns_debit']!, _ownsDebitMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('entity_type')) {
      context.handle(
        _entityTypeMeta,
        entityType.isAcceptableOrUnknown(data['entity_type']!, _entityTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('paid_at')) {
      context.handle(
        _paidAtMeta,
        paidAt.isAcceptableOrUnknown(data['paid_at']!, _paidAtMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('source_sms_key')) {
      context.handle(
        _sourceSmsKeyMeta,
        sourceSmsKey.isAcceptableOrUnknown(
          data['source_sms_key']!,
          _sourceSmsKeyMeta,
        ),
      );
    }
    if (data.containsKey('cycle_at')) {
      context.handle(
        _cycleAtMeta,
        cycleAt.isAcceptableOrUnknown(data['cycle_at']!, _cycleAtMeta),
      );
    }
    if (data.containsKey('bank_tx_id')) {
      context.handle(
        _bankTxIdMeta,
        bankTxId.isAcceptableOrUnknown(data['bank_tx_id']!, _bankTxIdMeta),
      );
    }
    if (data.containsKey('is_reverted')) {
      context.handle(
        _isRevertedMeta,
        isReverted.isAcceptableOrUnknown(data['is_reverted']!, _isRevertedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PaymentHistoryEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PaymentHistoryEntry(
      referenceHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference_hash'],
      ),
      ownsDebit: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}owns_debit'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      entityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_type'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}entity_id'],
      )!,
      amount: $PaymentHistoryTable.$converteramount.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}amount'],
        )!,
      ),
      paidAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}paid_at'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      sourceSmsKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_sms_key'],
      ),
      cycleAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cycle_at'],
      ),
      bankTxId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bank_tx_id'],
      ),
      isReverted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_reverted'],
      )!,
    );
  }

  @override
  $PaymentHistoryTable createAlias(String alias) {
    return $PaymentHistoryTable(attachedDatabase, alias);
  }

  static TypeConverter<double, int> $converteramount = const PaiseConverter();
}

class PaymentHistoryEntry extends DataClass
    implements Insertable<PaymentHistoryEntry> {
  final String? referenceHash;
  final bool? ownsDebit;
  final int id;
  final String entityType;
  final int entityId;
  final double amount;
  final DateTime paidAt;
  final String note;
  final String? sourceSmsKey;
  final DateTime? cycleAt;
  final int? bankTxId;
  final bool isReverted;
  const PaymentHistoryEntry({
    this.referenceHash,
    this.ownsDebit,
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.amount,
    required this.paidAt,
    required this.note,
    this.sourceSmsKey,
    this.cycleAt,
    this.bankTxId,
    required this.isReverted,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || referenceHash != null) {
      map['reference_hash'] = Variable<String>(referenceHash);
    }
    if (!nullToAbsent || ownsDebit != null) {
      map['owns_debit'] = Variable<bool>(ownsDebit);
    }
    map['id'] = Variable<int>(id);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<int>(entityId);
    {
      map['amount'] = Variable<int>(
        $PaymentHistoryTable.$converteramount.toSql(amount),
      );
    }
    map['paid_at'] = Variable<DateTime>(paidAt);
    map['note'] = Variable<String>(note);
    if (!nullToAbsent || sourceSmsKey != null) {
      map['source_sms_key'] = Variable<String>(sourceSmsKey);
    }
    if (!nullToAbsent || cycleAt != null) {
      map['cycle_at'] = Variable<DateTime>(cycleAt);
    }
    if (!nullToAbsent || bankTxId != null) {
      map['bank_tx_id'] = Variable<int>(bankTxId);
    }
    map['is_reverted'] = Variable<bool>(isReverted);
    return map;
  }

  PaymentHistoryCompanion toCompanion(bool nullToAbsent) {
    return PaymentHistoryCompanion(
      referenceHash: referenceHash == null && nullToAbsent
          ? const Value.absent()
          : Value(referenceHash),
      ownsDebit: ownsDebit == null && nullToAbsent
          ? const Value.absent()
          : Value(ownsDebit),
      id: Value(id),
      entityType: Value(entityType),
      entityId: Value(entityId),
      amount: Value(amount),
      paidAt: Value(paidAt),
      note: Value(note),
      sourceSmsKey: sourceSmsKey == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceSmsKey),
      cycleAt: cycleAt == null && nullToAbsent
          ? const Value.absent()
          : Value(cycleAt),
      bankTxId: bankTxId == null && nullToAbsent
          ? const Value.absent()
          : Value(bankTxId),
      isReverted: Value(isReverted),
    );
  }

  factory PaymentHistoryEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PaymentHistoryEntry(
      referenceHash: serializer.fromJson<String?>(json['referenceHash']),
      ownsDebit: serializer.fromJson<bool?>(json['ownsDebit']),
      id: serializer.fromJson<int>(json['id']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<int>(json['entityId']),
      amount: serializer.fromJson<double>(json['amount']),
      paidAt: serializer.fromJson<DateTime>(json['paidAt']),
      note: serializer.fromJson<String>(json['note']),
      sourceSmsKey: serializer.fromJson<String?>(json['sourceSmsKey']),
      cycleAt: serializer.fromJson<DateTime?>(json['cycleAt']),
      bankTxId: serializer.fromJson<int?>(json['bankTxId']),
      isReverted: serializer.fromJson<bool>(json['isReverted']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'referenceHash': serializer.toJson<String?>(referenceHash),
      'ownsDebit': serializer.toJson<bool?>(ownsDebit),
      'id': serializer.toJson<int>(id),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<int>(entityId),
      'amount': serializer.toJson<double>(amount),
      'paidAt': serializer.toJson<DateTime>(paidAt),
      'note': serializer.toJson<String>(note),
      'sourceSmsKey': serializer.toJson<String?>(sourceSmsKey),
      'cycleAt': serializer.toJson<DateTime?>(cycleAt),
      'bankTxId': serializer.toJson<int?>(bankTxId),
      'isReverted': serializer.toJson<bool>(isReverted),
    };
  }

  PaymentHistoryEntry copyWith({
    Value<String?> referenceHash = const Value.absent(),
    Value<bool?> ownsDebit = const Value.absent(),
    int? id,
    String? entityType,
    int? entityId,
    double? amount,
    DateTime? paidAt,
    String? note,
    Value<String?> sourceSmsKey = const Value.absent(),
    Value<DateTime?> cycleAt = const Value.absent(),
    Value<int?> bankTxId = const Value.absent(),
    bool? isReverted,
  }) => PaymentHistoryEntry(
    referenceHash: referenceHash.present
        ? referenceHash.value
        : this.referenceHash,
    ownsDebit: ownsDebit.present ? ownsDebit.value : this.ownsDebit,
    id: id ?? this.id,
    entityType: entityType ?? this.entityType,
    entityId: entityId ?? this.entityId,
    amount: amount ?? this.amount,
    paidAt: paidAt ?? this.paidAt,
    note: note ?? this.note,
    sourceSmsKey: sourceSmsKey.present ? sourceSmsKey.value : this.sourceSmsKey,
    cycleAt: cycleAt.present ? cycleAt.value : this.cycleAt,
    bankTxId: bankTxId.present ? bankTxId.value : this.bankTxId,
    isReverted: isReverted ?? this.isReverted,
  );
  PaymentHistoryEntry copyWithCompanion(PaymentHistoryCompanion data) {
    return PaymentHistoryEntry(
      referenceHash: data.referenceHash.present
          ? data.referenceHash.value
          : this.referenceHash,
      ownsDebit: data.ownsDebit.present ? data.ownsDebit.value : this.ownsDebit,
      id: data.id.present ? data.id.value : this.id,
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      amount: data.amount.present ? data.amount.value : this.amount,
      paidAt: data.paidAt.present ? data.paidAt.value : this.paidAt,
      note: data.note.present ? data.note.value : this.note,
      sourceSmsKey: data.sourceSmsKey.present
          ? data.sourceSmsKey.value
          : this.sourceSmsKey,
      cycleAt: data.cycleAt.present ? data.cycleAt.value : this.cycleAt,
      bankTxId: data.bankTxId.present ? data.bankTxId.value : this.bankTxId,
      isReverted: data.isReverted.present
          ? data.isReverted.value
          : this.isReverted,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PaymentHistoryEntry(')
          ..write('referenceHash: $referenceHash, ')
          ..write('ownsDebit: $ownsDebit, ')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('amount: $amount, ')
          ..write('paidAt: $paidAt, ')
          ..write('note: $note, ')
          ..write('sourceSmsKey: $sourceSmsKey, ')
          ..write('cycleAt: $cycleAt, ')
          ..write('bankTxId: $bankTxId, ')
          ..write('isReverted: $isReverted')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    referenceHash,
    ownsDebit,
    id,
    entityType,
    entityId,
    amount,
    paidAt,
    note,
    sourceSmsKey,
    cycleAt,
    bankTxId,
    isReverted,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PaymentHistoryEntry &&
          other.referenceHash == this.referenceHash &&
          other.ownsDebit == this.ownsDebit &&
          other.id == this.id &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.amount == this.amount &&
          other.paidAt == this.paidAt &&
          other.note == this.note &&
          other.sourceSmsKey == this.sourceSmsKey &&
          other.cycleAt == this.cycleAt &&
          other.bankTxId == this.bankTxId &&
          other.isReverted == this.isReverted);
}

class PaymentHistoryCompanion extends UpdateCompanion<PaymentHistoryEntry> {
  final Value<String?> referenceHash;
  final Value<bool?> ownsDebit;
  final Value<int> id;
  final Value<String> entityType;
  final Value<int> entityId;
  final Value<double> amount;
  final Value<DateTime> paidAt;
  final Value<String> note;
  final Value<String?> sourceSmsKey;
  final Value<DateTime?> cycleAt;
  final Value<int?> bankTxId;
  final Value<bool> isReverted;
  const PaymentHistoryCompanion({
    this.referenceHash = const Value.absent(),
    this.ownsDebit = const Value.absent(),
    this.id = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.amount = const Value.absent(),
    this.paidAt = const Value.absent(),
    this.note = const Value.absent(),
    this.sourceSmsKey = const Value.absent(),
    this.cycleAt = const Value.absent(),
    this.bankTxId = const Value.absent(),
    this.isReverted = const Value.absent(),
  });
  PaymentHistoryCompanion.insert({
    this.referenceHash = const Value.absent(),
    this.ownsDebit = const Value.absent(),
    this.id = const Value.absent(),
    required String entityType,
    required int entityId,
    required double amount,
    this.paidAt = const Value.absent(),
    this.note = const Value.absent(),
    this.sourceSmsKey = const Value.absent(),
    this.cycleAt = const Value.absent(),
    this.bankTxId = const Value.absent(),
    this.isReverted = const Value.absent(),
  }) : entityType = Value(entityType),
       entityId = Value(entityId),
       amount = Value(amount);
  static Insertable<PaymentHistoryEntry> custom({
    Expression<String>? referenceHash,
    Expression<bool>? ownsDebit,
    Expression<int>? id,
    Expression<String>? entityType,
    Expression<int>? entityId,
    Expression<int>? amount,
    Expression<DateTime>? paidAt,
    Expression<String>? note,
    Expression<String>? sourceSmsKey,
    Expression<DateTime>? cycleAt,
    Expression<int>? bankTxId,
    Expression<bool>? isReverted,
  }) {
    return RawValuesInsertable({
      if (referenceHash != null) 'reference_hash': referenceHash,
      if (ownsDebit != null) 'owns_debit': ownsDebit,
      if (id != null) 'id': id,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (amount != null) 'amount': amount,
      if (paidAt != null) 'paid_at': paidAt,
      if (note != null) 'note': note,
      if (sourceSmsKey != null) 'source_sms_key': sourceSmsKey,
      if (cycleAt != null) 'cycle_at': cycleAt,
      if (bankTxId != null) 'bank_tx_id': bankTxId,
      if (isReverted != null) 'is_reverted': isReverted,
    });
  }

  PaymentHistoryCompanion copyWith({
    Value<String?>? referenceHash,
    Value<bool?>? ownsDebit,
    Value<int>? id,
    Value<String>? entityType,
    Value<int>? entityId,
    Value<double>? amount,
    Value<DateTime>? paidAt,
    Value<String>? note,
    Value<String?>? sourceSmsKey,
    Value<DateTime?>? cycleAt,
    Value<int?>? bankTxId,
    Value<bool>? isReverted,
  }) {
    return PaymentHistoryCompanion(
      referenceHash: referenceHash ?? this.referenceHash,
      ownsDebit: ownsDebit ?? this.ownsDebit,
      id: id ?? this.id,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      amount: amount ?? this.amount,
      paidAt: paidAt ?? this.paidAt,
      note: note ?? this.note,
      sourceSmsKey: sourceSmsKey ?? this.sourceSmsKey,
      cycleAt: cycleAt ?? this.cycleAt,
      bankTxId: bankTxId ?? this.bankTxId,
      isReverted: isReverted ?? this.isReverted,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (referenceHash.present) {
      map['reference_hash'] = Variable<String>(referenceHash.value);
    }
    if (ownsDebit.present) {
      map['owns_debit'] = Variable<bool>(ownsDebit.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<int>(entityId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(
        $PaymentHistoryTable.$converteramount.toSql(amount.value),
      );
    }
    if (paidAt.present) {
      map['paid_at'] = Variable<DateTime>(paidAt.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (sourceSmsKey.present) {
      map['source_sms_key'] = Variable<String>(sourceSmsKey.value);
    }
    if (cycleAt.present) {
      map['cycle_at'] = Variable<DateTime>(cycleAt.value);
    }
    if (bankTxId.present) {
      map['bank_tx_id'] = Variable<int>(bankTxId.value);
    }
    if (isReverted.present) {
      map['is_reverted'] = Variable<bool>(isReverted.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PaymentHistoryCompanion(')
          ..write('referenceHash: $referenceHash, ')
          ..write('ownsDebit: $ownsDebit, ')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('amount: $amount, ')
          ..write('paidAt: $paidAt, ')
          ..write('note: $note, ')
          ..write('sourceSmsKey: $sourceSmsKey, ')
          ..write('cycleAt: $cycleAt, ')
          ..write('bankTxId: $bankTxId, ')
          ..write('isReverted: $isReverted')
          ..write(')'))
        .toString();
  }
}

class $StatementsTable extends Statements
    with TableInfo<$StatementsTable, StatementEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StatementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _cardIdMeta = const VerificationMeta('cardId');
  @override
  late final GeneratedColumn<int> cardId = GeneratedColumn<int>(
    'card_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES credit_cards (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _fingerprintMeta = const VerificationMeta(
    'fingerprint',
  );
  @override
  late final GeneratedColumn<String> fingerprint = GeneratedColumn<String>(
    'fingerprint',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _billingMonthMeta = const VerificationMeta(
    'billingMonth',
  );
  @override
  late final GeneratedColumn<String> billingMonth = GeneratedColumn<String>(
    'billing_month',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 7,
      maxTextLength: 7,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statementDateMeta = const VerificationMeta(
    'statementDate',
  );
  @override
  late final GeneratedColumn<DateTime> statementDate =
      GeneratedColumn<DateTime>(
        'statement_date',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _dueDateMeta = const VerificationMeta(
    'dueDate',
  );
  @override
  late final GeneratedColumn<DateTime> dueDate = GeneratedColumn<DateTime>(
    'due_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _billingPeriodStartMeta =
      const VerificationMeta('billingPeriodStart');
  @override
  late final GeneratedColumn<DateTime> billingPeriodStart =
      GeneratedColumn<DateTime>(
        'billing_period_start',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _billingPeriodEndMeta = const VerificationMeta(
    'billingPeriodEnd',
  );
  @override
  late final GeneratedColumn<DateTime> billingPeriodEnd =
      GeneratedColumn<DateTime>(
        'billing_period_end',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  late final GeneratedColumnWithTypeConverter<double, int> totalDue =
      GeneratedColumn<int>(
        'total_due',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      ).withConverter<double>($StatementsTable.$convertertotalDue);
  @override
  late final GeneratedColumnWithTypeConverter<double, int> minDue =
      GeneratedColumn<int>(
        'min_due',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      ).withConverter<double>($StatementsTable.$converterminDue);
  @override
  late final GeneratedColumnWithTypeConverter<double, int> totalSpend =
      GeneratedColumn<int>(
        'total_spend',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      ).withConverter<double>($StatementsTable.$convertertotalSpend);
  @override
  late final GeneratedColumnWithTypeConverter<double, int> totalCredits =
      GeneratedColumn<int>(
        'total_credits',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      ).withConverter<double>($StatementsTable.$convertertotalCredits);
  @override
  late final GeneratedColumnWithTypeConverter<double, int> totalFees =
      GeneratedColumn<int>(
        'total_fees',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      ).withConverter<double>($StatementsTable.$convertertotalFees);
  @override
  late final GeneratedColumnWithTypeConverter<double?, int> previousDues =
      GeneratedColumn<int>(
        'previous_dues',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<double?>($StatementsTable.$converterpreviousDuesn);
  @override
  late final GeneratedColumnWithTypeConverter<double?, int> paymentsCredits =
      GeneratedColumn<int>(
        'payments_credits',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<double?>($StatementsTable.$converterpaymentsCreditsn);
  @override
  late final GeneratedColumnWithTypeConverter<double?, int> purchasesDebit =
      GeneratedColumn<int>(
        'purchases_debit',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<double?>($StatementsTable.$converterpurchasesDebitn);
  @override
  late final GeneratedColumnWithTypeConverter<double?, int> financeCharges =
      GeneratedColumn<int>(
        'finance_charges',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<double?>($StatementsTable.$converterfinanceChargesn);
  @override
  late final GeneratedColumnWithTypeConverter<double?, int>
  availableCreditLimit = GeneratedColumn<int>(
    'available_credit_limit',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  ).withConverter<double?>($StatementsTable.$converteravailableCreditLimitn);
  @override
  late final GeneratedColumnWithTypeConverter<double?, int> availableCashLimit =
      GeneratedColumn<int>(
        'available_cash_limit',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<double?>($StatementsTable.$converteravailableCashLimitn);
  static const VerificationMeta _rewardPointsMeta = const VerificationMeta(
    'rewardPoints',
  );
  @override
  late final GeneratedColumn<int> rewardPoints = GeneratedColumn<int>(
    'reward_points',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _parsedAtMeta = const VerificationMeta(
    'parsedAt',
  );
  @override
  late final GeneratedColumn<DateTime> parsedAt = GeneratedColumn<DateTime>(
    'parsed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    cardId,
    fingerprint,
    archived,
    billingMonth,
    statementDate,
    dueDate,
    billingPeriodStart,
    billingPeriodEnd,
    totalDue,
    minDue,
    totalSpend,
    totalCredits,
    totalFees,
    previousDues,
    paymentsCredits,
    purchasesDebit,
    financeCharges,
    availableCreditLimit,
    availableCashLimit,
    rewardPoints,
    parsedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'statements';
  @override
  VerificationContext validateIntegrity(
    Insertable<StatementEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('card_id')) {
      context.handle(
        _cardIdMeta,
        cardId.isAcceptableOrUnknown(data['card_id']!, _cardIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cardIdMeta);
    }
    if (data.containsKey('fingerprint')) {
      context.handle(
        _fingerprintMeta,
        fingerprint.isAcceptableOrUnknown(
          data['fingerprint']!,
          _fingerprintMeta,
        ),
      );
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    }
    if (data.containsKey('billing_month')) {
      context.handle(
        _billingMonthMeta,
        billingMonth.isAcceptableOrUnknown(
          data['billing_month']!,
          _billingMonthMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_billingMonthMeta);
    }
    if (data.containsKey('statement_date')) {
      context.handle(
        _statementDateMeta,
        statementDate.isAcceptableOrUnknown(
          data['statement_date']!,
          _statementDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_statementDateMeta);
    }
    if (data.containsKey('due_date')) {
      context.handle(
        _dueDateMeta,
        dueDate.isAcceptableOrUnknown(data['due_date']!, _dueDateMeta),
      );
    } else if (isInserting) {
      context.missing(_dueDateMeta);
    }
    if (data.containsKey('billing_period_start')) {
      context.handle(
        _billingPeriodStartMeta,
        billingPeriodStart.isAcceptableOrUnknown(
          data['billing_period_start']!,
          _billingPeriodStartMeta,
        ),
      );
    }
    if (data.containsKey('billing_period_end')) {
      context.handle(
        _billingPeriodEndMeta,
        billingPeriodEnd.isAcceptableOrUnknown(
          data['billing_period_end']!,
          _billingPeriodEndMeta,
        ),
      );
    }
    if (data.containsKey('reward_points')) {
      context.handle(
        _rewardPointsMeta,
        rewardPoints.isAcceptableOrUnknown(
          data['reward_points']!,
          _rewardPointsMeta,
        ),
      );
    }
    if (data.containsKey('parsed_at')) {
      context.handle(
        _parsedAtMeta,
        parsedAt.isAcceptableOrUnknown(data['parsed_at']!, _parsedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StatementEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StatementEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      cardId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}card_id'],
      )!,
      fingerprint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fingerprint'],
      ),
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
      billingMonth: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}billing_month'],
      )!,
      statementDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}statement_date'],
      )!,
      dueDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}due_date'],
      )!,
      billingPeriodStart: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}billing_period_start'],
      ),
      billingPeriodEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}billing_period_end'],
      ),
      totalDue: $StatementsTable.$convertertotalDue.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}total_due'],
        )!,
      ),
      minDue: $StatementsTable.$converterminDue.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}min_due'],
        )!,
      ),
      totalSpend: $StatementsTable.$convertertotalSpend.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}total_spend'],
        )!,
      ),
      totalCredits: $StatementsTable.$convertertotalCredits.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}total_credits'],
        )!,
      ),
      totalFees: $StatementsTable.$convertertotalFees.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}total_fees'],
        )!,
      ),
      previousDues: $StatementsTable.$converterpreviousDuesn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}previous_dues'],
        ),
      ),
      paymentsCredits: $StatementsTable.$converterpaymentsCreditsn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}payments_credits'],
        ),
      ),
      purchasesDebit: $StatementsTable.$converterpurchasesDebitn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}purchases_debit'],
        ),
      ),
      financeCharges: $StatementsTable.$converterfinanceChargesn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}finance_charges'],
        ),
      ),
      availableCreditLimit: $StatementsTable.$converteravailableCreditLimitn
          .fromSql(
            attachedDatabase.typeMapping.read(
              DriftSqlType.int,
              data['${effectivePrefix}available_credit_limit'],
            ),
          ),
      availableCashLimit: $StatementsTable.$converteravailableCashLimitn
          .fromSql(
            attachedDatabase.typeMapping.read(
              DriftSqlType.int,
              data['${effectivePrefix}available_cash_limit'],
            ),
          ),
      rewardPoints: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reward_points'],
      ),
      parsedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}parsed_at'],
      )!,
    );
  }

  @override
  $StatementsTable createAlias(String alias) {
    return $StatementsTable(attachedDatabase, alias);
  }

  static TypeConverter<double, int> $convertertotalDue = const PaiseConverter();
  static TypeConverter<double, int> $converterminDue = const PaiseConverter();
  static TypeConverter<double, int> $convertertotalSpend =
      const PaiseConverter();
  static TypeConverter<double, int> $convertertotalCredits =
      const PaiseConverter();
  static TypeConverter<double, int> $convertertotalFees =
      const PaiseConverter();
  static TypeConverter<double, int> $converterpreviousDues =
      const PaiseConverter();
  static TypeConverter<double?, int?> $converterpreviousDuesn =
      NullAwareTypeConverter.wrap($converterpreviousDues);
  static TypeConverter<double, int> $converterpaymentsCredits =
      const PaiseConverter();
  static TypeConverter<double?, int?> $converterpaymentsCreditsn =
      NullAwareTypeConverter.wrap($converterpaymentsCredits);
  static TypeConverter<double, int> $converterpurchasesDebit =
      const PaiseConverter();
  static TypeConverter<double?, int?> $converterpurchasesDebitn =
      NullAwareTypeConverter.wrap($converterpurchasesDebit);
  static TypeConverter<double, int> $converterfinanceCharges =
      const PaiseConverter();
  static TypeConverter<double?, int?> $converterfinanceChargesn =
      NullAwareTypeConverter.wrap($converterfinanceCharges);
  static TypeConverter<double, int> $converteravailableCreditLimit =
      const PaiseConverter();
  static TypeConverter<double?, int?> $converteravailableCreditLimitn =
      NullAwareTypeConverter.wrap($converteravailableCreditLimit);
  static TypeConverter<double, int> $converteravailableCashLimit =
      const PaiseConverter();
  static TypeConverter<double?, int?> $converteravailableCashLimitn =
      NullAwareTypeConverter.wrap($converteravailableCashLimit);
}

class StatementEntry extends DataClass implements Insertable<StatementEntry> {
  final int id;
  final int cardId;
  final String? fingerprint;
  final bool archived;
  final String billingMonth;
  final DateTime statementDate;
  final DateTime dueDate;
  final DateTime? billingPeriodStart;
  final DateTime? billingPeriodEnd;
  final double totalDue;
  final double minDue;
  final double totalSpend;
  final double totalCredits;
  final double totalFees;
  final double? previousDues;
  final double? paymentsCredits;
  final double? purchasesDebit;
  final double? financeCharges;
  final double? availableCreditLimit;
  final double? availableCashLimit;
  final int? rewardPoints;
  final DateTime parsedAt;
  const StatementEntry({
    required this.id,
    required this.cardId,
    this.fingerprint,
    required this.archived,
    required this.billingMonth,
    required this.statementDate,
    required this.dueDate,
    this.billingPeriodStart,
    this.billingPeriodEnd,
    required this.totalDue,
    required this.minDue,
    required this.totalSpend,
    required this.totalCredits,
    required this.totalFees,
    this.previousDues,
    this.paymentsCredits,
    this.purchasesDebit,
    this.financeCharges,
    this.availableCreditLimit,
    this.availableCashLimit,
    this.rewardPoints,
    required this.parsedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['card_id'] = Variable<int>(cardId);
    if (!nullToAbsent || fingerprint != null) {
      map['fingerprint'] = Variable<String>(fingerprint);
    }
    map['archived'] = Variable<bool>(archived);
    map['billing_month'] = Variable<String>(billingMonth);
    map['statement_date'] = Variable<DateTime>(statementDate);
    map['due_date'] = Variable<DateTime>(dueDate);
    if (!nullToAbsent || billingPeriodStart != null) {
      map['billing_period_start'] = Variable<DateTime>(billingPeriodStart);
    }
    if (!nullToAbsent || billingPeriodEnd != null) {
      map['billing_period_end'] = Variable<DateTime>(billingPeriodEnd);
    }
    {
      map['total_due'] = Variable<int>(
        $StatementsTable.$convertertotalDue.toSql(totalDue),
      );
    }
    {
      map['min_due'] = Variable<int>(
        $StatementsTable.$converterminDue.toSql(minDue),
      );
    }
    {
      map['total_spend'] = Variable<int>(
        $StatementsTable.$convertertotalSpend.toSql(totalSpend),
      );
    }
    {
      map['total_credits'] = Variable<int>(
        $StatementsTable.$convertertotalCredits.toSql(totalCredits),
      );
    }
    {
      map['total_fees'] = Variable<int>(
        $StatementsTable.$convertertotalFees.toSql(totalFees),
      );
    }
    if (!nullToAbsent || previousDues != null) {
      map['previous_dues'] = Variable<int>(
        $StatementsTable.$converterpreviousDuesn.toSql(previousDues),
      );
    }
    if (!nullToAbsent || paymentsCredits != null) {
      map['payments_credits'] = Variable<int>(
        $StatementsTable.$converterpaymentsCreditsn.toSql(paymentsCredits),
      );
    }
    if (!nullToAbsent || purchasesDebit != null) {
      map['purchases_debit'] = Variable<int>(
        $StatementsTable.$converterpurchasesDebitn.toSql(purchasesDebit),
      );
    }
    if (!nullToAbsent || financeCharges != null) {
      map['finance_charges'] = Variable<int>(
        $StatementsTable.$converterfinanceChargesn.toSql(financeCharges),
      );
    }
    if (!nullToAbsent || availableCreditLimit != null) {
      map['available_credit_limit'] = Variable<int>(
        $StatementsTable.$converteravailableCreditLimitn.toSql(
          availableCreditLimit,
        ),
      );
    }
    if (!nullToAbsent || availableCashLimit != null) {
      map['available_cash_limit'] = Variable<int>(
        $StatementsTable.$converteravailableCashLimitn.toSql(
          availableCashLimit,
        ),
      );
    }
    if (!nullToAbsent || rewardPoints != null) {
      map['reward_points'] = Variable<int>(rewardPoints);
    }
    map['parsed_at'] = Variable<DateTime>(parsedAt);
    return map;
  }

  StatementsCompanion toCompanion(bool nullToAbsent) {
    return StatementsCompanion(
      id: Value(id),
      cardId: Value(cardId),
      fingerprint: fingerprint == null && nullToAbsent
          ? const Value.absent()
          : Value(fingerprint),
      archived: Value(archived),
      billingMonth: Value(billingMonth),
      statementDate: Value(statementDate),
      dueDate: Value(dueDate),
      billingPeriodStart: billingPeriodStart == null && nullToAbsent
          ? const Value.absent()
          : Value(billingPeriodStart),
      billingPeriodEnd: billingPeriodEnd == null && nullToAbsent
          ? const Value.absent()
          : Value(billingPeriodEnd),
      totalDue: Value(totalDue),
      minDue: Value(minDue),
      totalSpend: Value(totalSpend),
      totalCredits: Value(totalCredits),
      totalFees: Value(totalFees),
      previousDues: previousDues == null && nullToAbsent
          ? const Value.absent()
          : Value(previousDues),
      paymentsCredits: paymentsCredits == null && nullToAbsent
          ? const Value.absent()
          : Value(paymentsCredits),
      purchasesDebit: purchasesDebit == null && nullToAbsent
          ? const Value.absent()
          : Value(purchasesDebit),
      financeCharges: financeCharges == null && nullToAbsent
          ? const Value.absent()
          : Value(financeCharges),
      availableCreditLimit: availableCreditLimit == null && nullToAbsent
          ? const Value.absent()
          : Value(availableCreditLimit),
      availableCashLimit: availableCashLimit == null && nullToAbsent
          ? const Value.absent()
          : Value(availableCashLimit),
      rewardPoints: rewardPoints == null && nullToAbsent
          ? const Value.absent()
          : Value(rewardPoints),
      parsedAt: Value(parsedAt),
    );
  }

  factory StatementEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StatementEntry(
      id: serializer.fromJson<int>(json['id']),
      cardId: serializer.fromJson<int>(json['cardId']),
      fingerprint: serializer.fromJson<String?>(json['fingerprint']),
      archived: serializer.fromJson<bool>(json['archived']),
      billingMonth: serializer.fromJson<String>(json['billingMonth']),
      statementDate: serializer.fromJson<DateTime>(json['statementDate']),
      dueDate: serializer.fromJson<DateTime>(json['dueDate']),
      billingPeriodStart: serializer.fromJson<DateTime?>(
        json['billingPeriodStart'],
      ),
      billingPeriodEnd: serializer.fromJson<DateTime?>(
        json['billingPeriodEnd'],
      ),
      totalDue: serializer.fromJson<double>(json['totalDue']),
      minDue: serializer.fromJson<double>(json['minDue']),
      totalSpend: serializer.fromJson<double>(json['totalSpend']),
      totalCredits: serializer.fromJson<double>(json['totalCredits']),
      totalFees: serializer.fromJson<double>(json['totalFees']),
      previousDues: serializer.fromJson<double?>(json['previousDues']),
      paymentsCredits: serializer.fromJson<double?>(json['paymentsCredits']),
      purchasesDebit: serializer.fromJson<double?>(json['purchasesDebit']),
      financeCharges: serializer.fromJson<double?>(json['financeCharges']),
      availableCreditLimit: serializer.fromJson<double?>(
        json['availableCreditLimit'],
      ),
      availableCashLimit: serializer.fromJson<double?>(
        json['availableCashLimit'],
      ),
      rewardPoints: serializer.fromJson<int?>(json['rewardPoints']),
      parsedAt: serializer.fromJson<DateTime>(json['parsedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'cardId': serializer.toJson<int>(cardId),
      'fingerprint': serializer.toJson<String?>(fingerprint),
      'archived': serializer.toJson<bool>(archived),
      'billingMonth': serializer.toJson<String>(billingMonth),
      'statementDate': serializer.toJson<DateTime>(statementDate),
      'dueDate': serializer.toJson<DateTime>(dueDate),
      'billingPeriodStart': serializer.toJson<DateTime?>(billingPeriodStart),
      'billingPeriodEnd': serializer.toJson<DateTime?>(billingPeriodEnd),
      'totalDue': serializer.toJson<double>(totalDue),
      'minDue': serializer.toJson<double>(minDue),
      'totalSpend': serializer.toJson<double>(totalSpend),
      'totalCredits': serializer.toJson<double>(totalCredits),
      'totalFees': serializer.toJson<double>(totalFees),
      'previousDues': serializer.toJson<double?>(previousDues),
      'paymentsCredits': serializer.toJson<double?>(paymentsCredits),
      'purchasesDebit': serializer.toJson<double?>(purchasesDebit),
      'financeCharges': serializer.toJson<double?>(financeCharges),
      'availableCreditLimit': serializer.toJson<double?>(availableCreditLimit),
      'availableCashLimit': serializer.toJson<double?>(availableCashLimit),
      'rewardPoints': serializer.toJson<int?>(rewardPoints),
      'parsedAt': serializer.toJson<DateTime>(parsedAt),
    };
  }

  StatementEntry copyWith({
    int? id,
    int? cardId,
    Value<String?> fingerprint = const Value.absent(),
    bool? archived,
    String? billingMonth,
    DateTime? statementDate,
    DateTime? dueDate,
    Value<DateTime?> billingPeriodStart = const Value.absent(),
    Value<DateTime?> billingPeriodEnd = const Value.absent(),
    double? totalDue,
    double? minDue,
    double? totalSpend,
    double? totalCredits,
    double? totalFees,
    Value<double?> previousDues = const Value.absent(),
    Value<double?> paymentsCredits = const Value.absent(),
    Value<double?> purchasesDebit = const Value.absent(),
    Value<double?> financeCharges = const Value.absent(),
    Value<double?> availableCreditLimit = const Value.absent(),
    Value<double?> availableCashLimit = const Value.absent(),
    Value<int?> rewardPoints = const Value.absent(),
    DateTime? parsedAt,
  }) => StatementEntry(
    id: id ?? this.id,
    cardId: cardId ?? this.cardId,
    fingerprint: fingerprint.present ? fingerprint.value : this.fingerprint,
    archived: archived ?? this.archived,
    billingMonth: billingMonth ?? this.billingMonth,
    statementDate: statementDate ?? this.statementDate,
    dueDate: dueDate ?? this.dueDate,
    billingPeriodStart: billingPeriodStart.present
        ? billingPeriodStart.value
        : this.billingPeriodStart,
    billingPeriodEnd: billingPeriodEnd.present
        ? billingPeriodEnd.value
        : this.billingPeriodEnd,
    totalDue: totalDue ?? this.totalDue,
    minDue: minDue ?? this.minDue,
    totalSpend: totalSpend ?? this.totalSpend,
    totalCredits: totalCredits ?? this.totalCredits,
    totalFees: totalFees ?? this.totalFees,
    previousDues: previousDues.present ? previousDues.value : this.previousDues,
    paymentsCredits: paymentsCredits.present
        ? paymentsCredits.value
        : this.paymentsCredits,
    purchasesDebit: purchasesDebit.present
        ? purchasesDebit.value
        : this.purchasesDebit,
    financeCharges: financeCharges.present
        ? financeCharges.value
        : this.financeCharges,
    availableCreditLimit: availableCreditLimit.present
        ? availableCreditLimit.value
        : this.availableCreditLimit,
    availableCashLimit: availableCashLimit.present
        ? availableCashLimit.value
        : this.availableCashLimit,
    rewardPoints: rewardPoints.present ? rewardPoints.value : this.rewardPoints,
    parsedAt: parsedAt ?? this.parsedAt,
  );
  StatementEntry copyWithCompanion(StatementsCompanion data) {
    return StatementEntry(
      id: data.id.present ? data.id.value : this.id,
      cardId: data.cardId.present ? data.cardId.value : this.cardId,
      fingerprint: data.fingerprint.present
          ? data.fingerprint.value
          : this.fingerprint,
      archived: data.archived.present ? data.archived.value : this.archived,
      billingMonth: data.billingMonth.present
          ? data.billingMonth.value
          : this.billingMonth,
      statementDate: data.statementDate.present
          ? data.statementDate.value
          : this.statementDate,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      billingPeriodStart: data.billingPeriodStart.present
          ? data.billingPeriodStart.value
          : this.billingPeriodStart,
      billingPeriodEnd: data.billingPeriodEnd.present
          ? data.billingPeriodEnd.value
          : this.billingPeriodEnd,
      totalDue: data.totalDue.present ? data.totalDue.value : this.totalDue,
      minDue: data.minDue.present ? data.minDue.value : this.minDue,
      totalSpend: data.totalSpend.present
          ? data.totalSpend.value
          : this.totalSpend,
      totalCredits: data.totalCredits.present
          ? data.totalCredits.value
          : this.totalCredits,
      totalFees: data.totalFees.present ? data.totalFees.value : this.totalFees,
      previousDues: data.previousDues.present
          ? data.previousDues.value
          : this.previousDues,
      paymentsCredits: data.paymentsCredits.present
          ? data.paymentsCredits.value
          : this.paymentsCredits,
      purchasesDebit: data.purchasesDebit.present
          ? data.purchasesDebit.value
          : this.purchasesDebit,
      financeCharges: data.financeCharges.present
          ? data.financeCharges.value
          : this.financeCharges,
      availableCreditLimit: data.availableCreditLimit.present
          ? data.availableCreditLimit.value
          : this.availableCreditLimit,
      availableCashLimit: data.availableCashLimit.present
          ? data.availableCashLimit.value
          : this.availableCashLimit,
      rewardPoints: data.rewardPoints.present
          ? data.rewardPoints.value
          : this.rewardPoints,
      parsedAt: data.parsedAt.present ? data.parsedAt.value : this.parsedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StatementEntry(')
          ..write('id: $id, ')
          ..write('cardId: $cardId, ')
          ..write('fingerprint: $fingerprint, ')
          ..write('archived: $archived, ')
          ..write('billingMonth: $billingMonth, ')
          ..write('statementDate: $statementDate, ')
          ..write('dueDate: $dueDate, ')
          ..write('billingPeriodStart: $billingPeriodStart, ')
          ..write('billingPeriodEnd: $billingPeriodEnd, ')
          ..write('totalDue: $totalDue, ')
          ..write('minDue: $minDue, ')
          ..write('totalSpend: $totalSpend, ')
          ..write('totalCredits: $totalCredits, ')
          ..write('totalFees: $totalFees, ')
          ..write('previousDues: $previousDues, ')
          ..write('paymentsCredits: $paymentsCredits, ')
          ..write('purchasesDebit: $purchasesDebit, ')
          ..write('financeCharges: $financeCharges, ')
          ..write('availableCreditLimit: $availableCreditLimit, ')
          ..write('availableCashLimit: $availableCashLimit, ')
          ..write('rewardPoints: $rewardPoints, ')
          ..write('parsedAt: $parsedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    cardId,
    fingerprint,
    archived,
    billingMonth,
    statementDate,
    dueDate,
    billingPeriodStart,
    billingPeriodEnd,
    totalDue,
    minDue,
    totalSpend,
    totalCredits,
    totalFees,
    previousDues,
    paymentsCredits,
    purchasesDebit,
    financeCharges,
    availableCreditLimit,
    availableCashLimit,
    rewardPoints,
    parsedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StatementEntry &&
          other.id == this.id &&
          other.cardId == this.cardId &&
          other.fingerprint == this.fingerprint &&
          other.archived == this.archived &&
          other.billingMonth == this.billingMonth &&
          other.statementDate == this.statementDate &&
          other.dueDate == this.dueDate &&
          other.billingPeriodStart == this.billingPeriodStart &&
          other.billingPeriodEnd == this.billingPeriodEnd &&
          other.totalDue == this.totalDue &&
          other.minDue == this.minDue &&
          other.totalSpend == this.totalSpend &&
          other.totalCredits == this.totalCredits &&
          other.totalFees == this.totalFees &&
          other.previousDues == this.previousDues &&
          other.paymentsCredits == this.paymentsCredits &&
          other.purchasesDebit == this.purchasesDebit &&
          other.financeCharges == this.financeCharges &&
          other.availableCreditLimit == this.availableCreditLimit &&
          other.availableCashLimit == this.availableCashLimit &&
          other.rewardPoints == this.rewardPoints &&
          other.parsedAt == this.parsedAt);
}

class StatementsCompanion extends UpdateCompanion<StatementEntry> {
  final Value<int> id;
  final Value<int> cardId;
  final Value<String?> fingerprint;
  final Value<bool> archived;
  final Value<String> billingMonth;
  final Value<DateTime> statementDate;
  final Value<DateTime> dueDate;
  final Value<DateTime?> billingPeriodStart;
  final Value<DateTime?> billingPeriodEnd;
  final Value<double> totalDue;
  final Value<double> minDue;
  final Value<double> totalSpend;
  final Value<double> totalCredits;
  final Value<double> totalFees;
  final Value<double?> previousDues;
  final Value<double?> paymentsCredits;
  final Value<double?> purchasesDebit;
  final Value<double?> financeCharges;
  final Value<double?> availableCreditLimit;
  final Value<double?> availableCashLimit;
  final Value<int?> rewardPoints;
  final Value<DateTime> parsedAt;
  const StatementsCompanion({
    this.id = const Value.absent(),
    this.cardId = const Value.absent(),
    this.fingerprint = const Value.absent(),
    this.archived = const Value.absent(),
    this.billingMonth = const Value.absent(),
    this.statementDate = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.billingPeriodStart = const Value.absent(),
    this.billingPeriodEnd = const Value.absent(),
    this.totalDue = const Value.absent(),
    this.minDue = const Value.absent(),
    this.totalSpend = const Value.absent(),
    this.totalCredits = const Value.absent(),
    this.totalFees = const Value.absent(),
    this.previousDues = const Value.absent(),
    this.paymentsCredits = const Value.absent(),
    this.purchasesDebit = const Value.absent(),
    this.financeCharges = const Value.absent(),
    this.availableCreditLimit = const Value.absent(),
    this.availableCashLimit = const Value.absent(),
    this.rewardPoints = const Value.absent(),
    this.parsedAt = const Value.absent(),
  });
  StatementsCompanion.insert({
    this.id = const Value.absent(),
    required int cardId,
    this.fingerprint = const Value.absent(),
    this.archived = const Value.absent(),
    required String billingMonth,
    required DateTime statementDate,
    required DateTime dueDate,
    this.billingPeriodStart = const Value.absent(),
    this.billingPeriodEnd = const Value.absent(),
    this.totalDue = const Value.absent(),
    this.minDue = const Value.absent(),
    this.totalSpend = const Value.absent(),
    this.totalCredits = const Value.absent(),
    this.totalFees = const Value.absent(),
    this.previousDues = const Value.absent(),
    this.paymentsCredits = const Value.absent(),
    this.purchasesDebit = const Value.absent(),
    this.financeCharges = const Value.absent(),
    this.availableCreditLimit = const Value.absent(),
    this.availableCashLimit = const Value.absent(),
    this.rewardPoints = const Value.absent(),
    this.parsedAt = const Value.absent(),
  }) : cardId = Value(cardId),
       billingMonth = Value(billingMonth),
       statementDate = Value(statementDate),
       dueDate = Value(dueDate);
  static Insertable<StatementEntry> custom({
    Expression<int>? id,
    Expression<int>? cardId,
    Expression<String>? fingerprint,
    Expression<bool>? archived,
    Expression<String>? billingMonth,
    Expression<DateTime>? statementDate,
    Expression<DateTime>? dueDate,
    Expression<DateTime>? billingPeriodStart,
    Expression<DateTime>? billingPeriodEnd,
    Expression<int>? totalDue,
    Expression<int>? minDue,
    Expression<int>? totalSpend,
    Expression<int>? totalCredits,
    Expression<int>? totalFees,
    Expression<int>? previousDues,
    Expression<int>? paymentsCredits,
    Expression<int>? purchasesDebit,
    Expression<int>? financeCharges,
    Expression<int>? availableCreditLimit,
    Expression<int>? availableCashLimit,
    Expression<int>? rewardPoints,
    Expression<DateTime>? parsedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (cardId != null) 'card_id': cardId,
      if (fingerprint != null) 'fingerprint': fingerprint,
      if (archived != null) 'archived': archived,
      if (billingMonth != null) 'billing_month': billingMonth,
      if (statementDate != null) 'statement_date': statementDate,
      if (dueDate != null) 'due_date': dueDate,
      if (billingPeriodStart != null)
        'billing_period_start': billingPeriodStart,
      if (billingPeriodEnd != null) 'billing_period_end': billingPeriodEnd,
      if (totalDue != null) 'total_due': totalDue,
      if (minDue != null) 'min_due': minDue,
      if (totalSpend != null) 'total_spend': totalSpend,
      if (totalCredits != null) 'total_credits': totalCredits,
      if (totalFees != null) 'total_fees': totalFees,
      if (previousDues != null) 'previous_dues': previousDues,
      if (paymentsCredits != null) 'payments_credits': paymentsCredits,
      if (purchasesDebit != null) 'purchases_debit': purchasesDebit,
      if (financeCharges != null) 'finance_charges': financeCharges,
      if (availableCreditLimit != null)
        'available_credit_limit': availableCreditLimit,
      if (availableCashLimit != null)
        'available_cash_limit': availableCashLimit,
      if (rewardPoints != null) 'reward_points': rewardPoints,
      if (parsedAt != null) 'parsed_at': parsedAt,
    });
  }

  StatementsCompanion copyWith({
    Value<int>? id,
    Value<int>? cardId,
    Value<String?>? fingerprint,
    Value<bool>? archived,
    Value<String>? billingMonth,
    Value<DateTime>? statementDate,
    Value<DateTime>? dueDate,
    Value<DateTime?>? billingPeriodStart,
    Value<DateTime?>? billingPeriodEnd,
    Value<double>? totalDue,
    Value<double>? minDue,
    Value<double>? totalSpend,
    Value<double>? totalCredits,
    Value<double>? totalFees,
    Value<double?>? previousDues,
    Value<double?>? paymentsCredits,
    Value<double?>? purchasesDebit,
    Value<double?>? financeCharges,
    Value<double?>? availableCreditLimit,
    Value<double?>? availableCashLimit,
    Value<int?>? rewardPoints,
    Value<DateTime>? parsedAt,
  }) {
    return StatementsCompanion(
      id: id ?? this.id,
      cardId: cardId ?? this.cardId,
      fingerprint: fingerprint ?? this.fingerprint,
      archived: archived ?? this.archived,
      billingMonth: billingMonth ?? this.billingMonth,
      statementDate: statementDate ?? this.statementDate,
      dueDate: dueDate ?? this.dueDate,
      billingPeriodStart: billingPeriodStart ?? this.billingPeriodStart,
      billingPeriodEnd: billingPeriodEnd ?? this.billingPeriodEnd,
      totalDue: totalDue ?? this.totalDue,
      minDue: minDue ?? this.minDue,
      totalSpend: totalSpend ?? this.totalSpend,
      totalCredits: totalCredits ?? this.totalCredits,
      totalFees: totalFees ?? this.totalFees,
      previousDues: previousDues ?? this.previousDues,
      paymentsCredits: paymentsCredits ?? this.paymentsCredits,
      purchasesDebit: purchasesDebit ?? this.purchasesDebit,
      financeCharges: financeCharges ?? this.financeCharges,
      availableCreditLimit: availableCreditLimit ?? this.availableCreditLimit,
      availableCashLimit: availableCashLimit ?? this.availableCashLimit,
      rewardPoints: rewardPoints ?? this.rewardPoints,
      parsedAt: parsedAt ?? this.parsedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (cardId.present) {
      map['card_id'] = Variable<int>(cardId.value);
    }
    if (fingerprint.present) {
      map['fingerprint'] = Variable<String>(fingerprint.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (billingMonth.present) {
      map['billing_month'] = Variable<String>(billingMonth.value);
    }
    if (statementDate.present) {
      map['statement_date'] = Variable<DateTime>(statementDate.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<DateTime>(dueDate.value);
    }
    if (billingPeriodStart.present) {
      map['billing_period_start'] = Variable<DateTime>(
        billingPeriodStart.value,
      );
    }
    if (billingPeriodEnd.present) {
      map['billing_period_end'] = Variable<DateTime>(billingPeriodEnd.value);
    }
    if (totalDue.present) {
      map['total_due'] = Variable<int>(
        $StatementsTable.$convertertotalDue.toSql(totalDue.value),
      );
    }
    if (minDue.present) {
      map['min_due'] = Variable<int>(
        $StatementsTable.$converterminDue.toSql(minDue.value),
      );
    }
    if (totalSpend.present) {
      map['total_spend'] = Variable<int>(
        $StatementsTable.$convertertotalSpend.toSql(totalSpend.value),
      );
    }
    if (totalCredits.present) {
      map['total_credits'] = Variable<int>(
        $StatementsTable.$convertertotalCredits.toSql(totalCredits.value),
      );
    }
    if (totalFees.present) {
      map['total_fees'] = Variable<int>(
        $StatementsTable.$convertertotalFees.toSql(totalFees.value),
      );
    }
    if (previousDues.present) {
      map['previous_dues'] = Variable<int>(
        $StatementsTable.$converterpreviousDuesn.toSql(previousDues.value),
      );
    }
    if (paymentsCredits.present) {
      map['payments_credits'] = Variable<int>(
        $StatementsTable.$converterpaymentsCreditsn.toSql(
          paymentsCredits.value,
        ),
      );
    }
    if (purchasesDebit.present) {
      map['purchases_debit'] = Variable<int>(
        $StatementsTable.$converterpurchasesDebitn.toSql(purchasesDebit.value),
      );
    }
    if (financeCharges.present) {
      map['finance_charges'] = Variable<int>(
        $StatementsTable.$converterfinanceChargesn.toSql(financeCharges.value),
      );
    }
    if (availableCreditLimit.present) {
      map['available_credit_limit'] = Variable<int>(
        $StatementsTable.$converteravailableCreditLimitn.toSql(
          availableCreditLimit.value,
        ),
      );
    }
    if (availableCashLimit.present) {
      map['available_cash_limit'] = Variable<int>(
        $StatementsTable.$converteravailableCashLimitn.toSql(
          availableCashLimit.value,
        ),
      );
    }
    if (rewardPoints.present) {
      map['reward_points'] = Variable<int>(rewardPoints.value);
    }
    if (parsedAt.present) {
      map['parsed_at'] = Variable<DateTime>(parsedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StatementsCompanion(')
          ..write('id: $id, ')
          ..write('cardId: $cardId, ')
          ..write('fingerprint: $fingerprint, ')
          ..write('archived: $archived, ')
          ..write('billingMonth: $billingMonth, ')
          ..write('statementDate: $statementDate, ')
          ..write('dueDate: $dueDate, ')
          ..write('billingPeriodStart: $billingPeriodStart, ')
          ..write('billingPeriodEnd: $billingPeriodEnd, ')
          ..write('totalDue: $totalDue, ')
          ..write('minDue: $minDue, ')
          ..write('totalSpend: $totalSpend, ')
          ..write('totalCredits: $totalCredits, ')
          ..write('totalFees: $totalFees, ')
          ..write('previousDues: $previousDues, ')
          ..write('paymentsCredits: $paymentsCredits, ')
          ..write('purchasesDebit: $purchasesDebit, ')
          ..write('financeCharges: $financeCharges, ')
          ..write('availableCreditLimit: $availableCreditLimit, ')
          ..write('availableCashLimit: $availableCashLimit, ')
          ..write('rewardPoints: $rewardPoints, ')
          ..write('parsedAt: $parsedAt')
          ..write(')'))
        .toString();
  }
}

class $StatementTransactionsTable extends StatementTransactions
    with TableInfo<$StatementTransactionsTable, StatementTransactionEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StatementTransactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ledgerIdMeta = const VerificationMeta(
    'ledgerId',
  );
  @override
  late final GeneratedColumn<int> ledgerId = GeneratedColumn<int>(
    'ledger_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _statementIdMeta = const VerificationMeta(
    'statementId',
  );
  @override
  late final GeneratedColumn<int> statementId = GeneratedColumn<int>(
    'statement_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES statements (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _cardIdMeta = const VerificationMeta('cardId');
  @override
  late final GeneratedColumn<int> cardId = GeneratedColumn<int>(
    'card_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES credit_cards (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _txDateMeta = const VerificationMeta('txDate');
  @override
  late final GeneratedColumn<DateTime> txDate = GeneratedColumn<DateTime>(
    'tx_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _merchantMeta = const VerificationMeta(
    'merchant',
  );
  @override
  late final GeneratedColumn<String> merchant = GeneratedColumn<String>(
    'merchant',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 200,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<double, int> amount =
      GeneratedColumn<int>(
        'amount',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<double>($StatementTransactionsTable.$converteramount);
  static const VerificationMeta _isCreditMeta = const VerificationMeta(
    'isCredit',
  );
  @override
  late final GeneratedColumn<bool> isCredit = GeneratedColumn<bool>(
    'is_credit',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_credit" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Other'),
  );
  static const VerificationMeta _isFlaggedFeeMeta = const VerificationMeta(
    'isFlaggedFee',
  );
  @override
  late final GeneratedColumn<bool> isFlaggedFee = GeneratedColumn<bool>(
    'is_flagged_fee',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_flagged_fee" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _flagReasonMeta = const VerificationMeta(
    'flagReason',
  );
  @override
  late final GeneratedColumn<String> flagReason = GeneratedColumn<String>(
    'flag_reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    ledgerId,
    id,
    statementId,
    cardId,
    txDate,
    merchant,
    amount,
    isCredit,
    category,
    isFlaggedFee,
    flagReason,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'statement_transactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<StatementTransactionEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('ledger_id')) {
      context.handle(
        _ledgerIdMeta,
        ledgerId.isAcceptableOrUnknown(data['ledger_id']!, _ledgerIdMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('statement_id')) {
      context.handle(
        _statementIdMeta,
        statementId.isAcceptableOrUnknown(
          data['statement_id']!,
          _statementIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_statementIdMeta);
    }
    if (data.containsKey('card_id')) {
      context.handle(
        _cardIdMeta,
        cardId.isAcceptableOrUnknown(data['card_id']!, _cardIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cardIdMeta);
    }
    if (data.containsKey('tx_date')) {
      context.handle(
        _txDateMeta,
        txDate.isAcceptableOrUnknown(data['tx_date']!, _txDateMeta),
      );
    } else if (isInserting) {
      context.missing(_txDateMeta);
    }
    if (data.containsKey('merchant')) {
      context.handle(
        _merchantMeta,
        merchant.isAcceptableOrUnknown(data['merchant']!, _merchantMeta),
      );
    } else if (isInserting) {
      context.missing(_merchantMeta);
    }
    if (data.containsKey('is_credit')) {
      context.handle(
        _isCreditMeta,
        isCredit.isAcceptableOrUnknown(data['is_credit']!, _isCreditMeta),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('is_flagged_fee')) {
      context.handle(
        _isFlaggedFeeMeta,
        isFlaggedFee.isAcceptableOrUnknown(
          data['is_flagged_fee']!,
          _isFlaggedFeeMeta,
        ),
      );
    }
    if (data.containsKey('flag_reason')) {
      context.handle(
        _flagReasonMeta,
        flagReason.isAcceptableOrUnknown(data['flag_reason']!, _flagReasonMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StatementTransactionEntry map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StatementTransactionEntry(
      ledgerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ledger_id'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      statementId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}statement_id'],
      )!,
      cardId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}card_id'],
      )!,
      txDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}tx_date'],
      )!,
      merchant: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}merchant'],
      )!,
      amount: $StatementTransactionsTable.$converteramount.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}amount'],
        )!,
      ),
      isCredit: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_credit'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      isFlaggedFee: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_flagged_fee'],
      )!,
      flagReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}flag_reason'],
      )!,
    );
  }

  @override
  $StatementTransactionsTable createAlias(String alias) {
    return $StatementTransactionsTable(attachedDatabase, alias);
  }

  static TypeConverter<double, int> $converteramount = const PaiseConverter();
}

class StatementTransactionEntry extends DataClass
    implements Insertable<StatementTransactionEntry> {
  final int? ledgerId;
  final int id;
  final int statementId;
  final int cardId;
  final DateTime txDate;
  final String merchant;
  final double amount;
  final bool isCredit;
  final String category;
  final bool isFlaggedFee;
  final String flagReason;
  const StatementTransactionEntry({
    this.ledgerId,
    required this.id,
    required this.statementId,
    required this.cardId,
    required this.txDate,
    required this.merchant,
    required this.amount,
    required this.isCredit,
    required this.category,
    required this.isFlaggedFee,
    required this.flagReason,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || ledgerId != null) {
      map['ledger_id'] = Variable<int>(ledgerId);
    }
    map['id'] = Variable<int>(id);
    map['statement_id'] = Variable<int>(statementId);
    map['card_id'] = Variable<int>(cardId);
    map['tx_date'] = Variable<DateTime>(txDate);
    map['merchant'] = Variable<String>(merchant);
    {
      map['amount'] = Variable<int>(
        $StatementTransactionsTable.$converteramount.toSql(amount),
      );
    }
    map['is_credit'] = Variable<bool>(isCredit);
    map['category'] = Variable<String>(category);
    map['is_flagged_fee'] = Variable<bool>(isFlaggedFee);
    map['flag_reason'] = Variable<String>(flagReason);
    return map;
  }

  StatementTransactionsCompanion toCompanion(bool nullToAbsent) {
    return StatementTransactionsCompanion(
      ledgerId: ledgerId == null && nullToAbsent
          ? const Value.absent()
          : Value(ledgerId),
      id: Value(id),
      statementId: Value(statementId),
      cardId: Value(cardId),
      txDate: Value(txDate),
      merchant: Value(merchant),
      amount: Value(amount),
      isCredit: Value(isCredit),
      category: Value(category),
      isFlaggedFee: Value(isFlaggedFee),
      flagReason: Value(flagReason),
    );
  }

  factory StatementTransactionEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StatementTransactionEntry(
      ledgerId: serializer.fromJson<int?>(json['ledgerId']),
      id: serializer.fromJson<int>(json['id']),
      statementId: serializer.fromJson<int>(json['statementId']),
      cardId: serializer.fromJson<int>(json['cardId']),
      txDate: serializer.fromJson<DateTime>(json['txDate']),
      merchant: serializer.fromJson<String>(json['merchant']),
      amount: serializer.fromJson<double>(json['amount']),
      isCredit: serializer.fromJson<bool>(json['isCredit']),
      category: serializer.fromJson<String>(json['category']),
      isFlaggedFee: serializer.fromJson<bool>(json['isFlaggedFee']),
      flagReason: serializer.fromJson<String>(json['flagReason']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ledgerId': serializer.toJson<int?>(ledgerId),
      'id': serializer.toJson<int>(id),
      'statementId': serializer.toJson<int>(statementId),
      'cardId': serializer.toJson<int>(cardId),
      'txDate': serializer.toJson<DateTime>(txDate),
      'merchant': serializer.toJson<String>(merchant),
      'amount': serializer.toJson<double>(amount),
      'isCredit': serializer.toJson<bool>(isCredit),
      'category': serializer.toJson<String>(category),
      'isFlaggedFee': serializer.toJson<bool>(isFlaggedFee),
      'flagReason': serializer.toJson<String>(flagReason),
    };
  }

  StatementTransactionEntry copyWith({
    Value<int?> ledgerId = const Value.absent(),
    int? id,
    int? statementId,
    int? cardId,
    DateTime? txDate,
    String? merchant,
    double? amount,
    bool? isCredit,
    String? category,
    bool? isFlaggedFee,
    String? flagReason,
  }) => StatementTransactionEntry(
    ledgerId: ledgerId.present ? ledgerId.value : this.ledgerId,
    id: id ?? this.id,
    statementId: statementId ?? this.statementId,
    cardId: cardId ?? this.cardId,
    txDate: txDate ?? this.txDate,
    merchant: merchant ?? this.merchant,
    amount: amount ?? this.amount,
    isCredit: isCredit ?? this.isCredit,
    category: category ?? this.category,
    isFlaggedFee: isFlaggedFee ?? this.isFlaggedFee,
    flagReason: flagReason ?? this.flagReason,
  );
  StatementTransactionEntry copyWithCompanion(
    StatementTransactionsCompanion data,
  ) {
    return StatementTransactionEntry(
      ledgerId: data.ledgerId.present ? data.ledgerId.value : this.ledgerId,
      id: data.id.present ? data.id.value : this.id,
      statementId: data.statementId.present
          ? data.statementId.value
          : this.statementId,
      cardId: data.cardId.present ? data.cardId.value : this.cardId,
      txDate: data.txDate.present ? data.txDate.value : this.txDate,
      merchant: data.merchant.present ? data.merchant.value : this.merchant,
      amount: data.amount.present ? data.amount.value : this.amount,
      isCredit: data.isCredit.present ? data.isCredit.value : this.isCredit,
      category: data.category.present ? data.category.value : this.category,
      isFlaggedFee: data.isFlaggedFee.present
          ? data.isFlaggedFee.value
          : this.isFlaggedFee,
      flagReason: data.flagReason.present
          ? data.flagReason.value
          : this.flagReason,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StatementTransactionEntry(')
          ..write('ledgerId: $ledgerId, ')
          ..write('id: $id, ')
          ..write('statementId: $statementId, ')
          ..write('cardId: $cardId, ')
          ..write('txDate: $txDate, ')
          ..write('merchant: $merchant, ')
          ..write('amount: $amount, ')
          ..write('isCredit: $isCredit, ')
          ..write('category: $category, ')
          ..write('isFlaggedFee: $isFlaggedFee, ')
          ..write('flagReason: $flagReason')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    ledgerId,
    id,
    statementId,
    cardId,
    txDate,
    merchant,
    amount,
    isCredit,
    category,
    isFlaggedFee,
    flagReason,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StatementTransactionEntry &&
          other.ledgerId == this.ledgerId &&
          other.id == this.id &&
          other.statementId == this.statementId &&
          other.cardId == this.cardId &&
          other.txDate == this.txDate &&
          other.merchant == this.merchant &&
          other.amount == this.amount &&
          other.isCredit == this.isCredit &&
          other.category == this.category &&
          other.isFlaggedFee == this.isFlaggedFee &&
          other.flagReason == this.flagReason);
}

class StatementTransactionsCompanion
    extends UpdateCompanion<StatementTransactionEntry> {
  final Value<int?> ledgerId;
  final Value<int> id;
  final Value<int> statementId;
  final Value<int> cardId;
  final Value<DateTime> txDate;
  final Value<String> merchant;
  final Value<double> amount;
  final Value<bool> isCredit;
  final Value<String> category;
  final Value<bool> isFlaggedFee;
  final Value<String> flagReason;
  const StatementTransactionsCompanion({
    this.ledgerId = const Value.absent(),
    this.id = const Value.absent(),
    this.statementId = const Value.absent(),
    this.cardId = const Value.absent(),
    this.txDate = const Value.absent(),
    this.merchant = const Value.absent(),
    this.amount = const Value.absent(),
    this.isCredit = const Value.absent(),
    this.category = const Value.absent(),
    this.isFlaggedFee = const Value.absent(),
    this.flagReason = const Value.absent(),
  });
  StatementTransactionsCompanion.insert({
    this.ledgerId = const Value.absent(),
    this.id = const Value.absent(),
    required int statementId,
    required int cardId,
    required DateTime txDate,
    required String merchant,
    required double amount,
    this.isCredit = const Value.absent(),
    this.category = const Value.absent(),
    this.isFlaggedFee = const Value.absent(),
    this.flagReason = const Value.absent(),
  }) : statementId = Value(statementId),
       cardId = Value(cardId),
       txDate = Value(txDate),
       merchant = Value(merchant),
       amount = Value(amount);
  static Insertable<StatementTransactionEntry> custom({
    Expression<int>? ledgerId,
    Expression<int>? id,
    Expression<int>? statementId,
    Expression<int>? cardId,
    Expression<DateTime>? txDate,
    Expression<String>? merchant,
    Expression<int>? amount,
    Expression<bool>? isCredit,
    Expression<String>? category,
    Expression<bool>? isFlaggedFee,
    Expression<String>? flagReason,
  }) {
    return RawValuesInsertable({
      if (ledgerId != null) 'ledger_id': ledgerId,
      if (id != null) 'id': id,
      if (statementId != null) 'statement_id': statementId,
      if (cardId != null) 'card_id': cardId,
      if (txDate != null) 'tx_date': txDate,
      if (merchant != null) 'merchant': merchant,
      if (amount != null) 'amount': amount,
      if (isCredit != null) 'is_credit': isCredit,
      if (category != null) 'category': category,
      if (isFlaggedFee != null) 'is_flagged_fee': isFlaggedFee,
      if (flagReason != null) 'flag_reason': flagReason,
    });
  }

  StatementTransactionsCompanion copyWith({
    Value<int?>? ledgerId,
    Value<int>? id,
    Value<int>? statementId,
    Value<int>? cardId,
    Value<DateTime>? txDate,
    Value<String>? merchant,
    Value<double>? amount,
    Value<bool>? isCredit,
    Value<String>? category,
    Value<bool>? isFlaggedFee,
    Value<String>? flagReason,
  }) {
    return StatementTransactionsCompanion(
      ledgerId: ledgerId ?? this.ledgerId,
      id: id ?? this.id,
      statementId: statementId ?? this.statementId,
      cardId: cardId ?? this.cardId,
      txDate: txDate ?? this.txDate,
      merchant: merchant ?? this.merchant,
      amount: amount ?? this.amount,
      isCredit: isCredit ?? this.isCredit,
      category: category ?? this.category,
      isFlaggedFee: isFlaggedFee ?? this.isFlaggedFee,
      flagReason: flagReason ?? this.flagReason,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ledgerId.present) {
      map['ledger_id'] = Variable<int>(ledgerId.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (statementId.present) {
      map['statement_id'] = Variable<int>(statementId.value);
    }
    if (cardId.present) {
      map['card_id'] = Variable<int>(cardId.value);
    }
    if (txDate.present) {
      map['tx_date'] = Variable<DateTime>(txDate.value);
    }
    if (merchant.present) {
      map['merchant'] = Variable<String>(merchant.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(
        $StatementTransactionsTable.$converteramount.toSql(amount.value),
      );
    }
    if (isCredit.present) {
      map['is_credit'] = Variable<bool>(isCredit.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (isFlaggedFee.present) {
      map['is_flagged_fee'] = Variable<bool>(isFlaggedFee.value);
    }
    if (flagReason.present) {
      map['flag_reason'] = Variable<String>(flagReason.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StatementTransactionsCompanion(')
          ..write('ledgerId: $ledgerId, ')
          ..write('id: $id, ')
          ..write('statementId: $statementId, ')
          ..write('cardId: $cardId, ')
          ..write('txDate: $txDate, ')
          ..write('merchant: $merchant, ')
          ..write('amount: $amount, ')
          ..write('isCredit: $isCredit, ')
          ..write('category: $category, ')
          ..write('isFlaggedFee: $isFlaggedFee, ')
          ..write('flagReason: $flagReason')
          ..write(')'))
        .toString();
  }
}

class $CardTransactionsTable extends CardTransactions
    with TableInfo<$CardTransactionsTable, CardTransactionEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CardTransactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _cardIdMeta = const VerificationMeta('cardId');
  @override
  late final GeneratedColumn<int> cardId = GeneratedColumn<int>(
    'card_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES credit_cards (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _statementIdMeta = const VerificationMeta(
    'statementId',
  );
  @override
  late final GeneratedColumn<int> statementId = GeneratedColumn<int>(
    'statement_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES statements (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _txDateMeta = const VerificationMeta('txDate');
  @override
  late final GeneratedColumn<DateTime> txDate = GeneratedColumn<DateTime>(
    'tx_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _merchantMeta = const VerificationMeta(
    'merchant',
  );
  @override
  late final GeneratedColumn<String> merchant = GeneratedColumn<String>(
    'merchant',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 200,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<double, int> amount =
      GeneratedColumn<int>(
        'amount',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<double>($CardTransactionsTable.$converteramount);
  static const VerificationMeta _isCreditMeta = const VerificationMeta(
    'isCredit',
  );
  @override
  late final GeneratedColumn<bool> isCredit = GeneratedColumn<bool>(
    'is_credit',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_credit" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Other'),
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('manual'),
  );
  static const VerificationMeta _isFlaggedFeeMeta = const VerificationMeta(
    'isFlaggedFee',
  );
  @override
  late final GeneratedColumn<bool> isFlaggedFee = GeneratedColumn<bool>(
    'is_flagged_fee',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_flagged_fee" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _flagReasonMeta = const VerificationMeta(
    'flagReason',
  );
  @override
  late final GeneratedColumn<String> flagReason = GeneratedColumn<String>(
    'flag_reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _eventKeyMeta = const VerificationMeta(
    'eventKey',
  );
  @override
  late final GeneratedColumn<String> eventKey = GeneratedColumn<String>(
    'event_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isEmiInstallmentMeta = const VerificationMeta(
    'isEmiInstallment',
  );
  @override
  late final GeneratedColumn<bool> isEmiInstallment = GeneratedColumn<bool>(
    'is_emi_installment',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_emi_installment" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    cardId,
    statementId,
    txDate,
    merchant,
    amount,
    isCredit,
    category,
    source,
    isFlaggedFee,
    flagReason,
    eventKey,
    isEmiInstallment,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'card_transactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<CardTransactionEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('card_id')) {
      context.handle(
        _cardIdMeta,
        cardId.isAcceptableOrUnknown(data['card_id']!, _cardIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cardIdMeta);
    }
    if (data.containsKey('statement_id')) {
      context.handle(
        _statementIdMeta,
        statementId.isAcceptableOrUnknown(
          data['statement_id']!,
          _statementIdMeta,
        ),
      );
    }
    if (data.containsKey('tx_date')) {
      context.handle(
        _txDateMeta,
        txDate.isAcceptableOrUnknown(data['tx_date']!, _txDateMeta),
      );
    } else if (isInserting) {
      context.missing(_txDateMeta);
    }
    if (data.containsKey('merchant')) {
      context.handle(
        _merchantMeta,
        merchant.isAcceptableOrUnknown(data['merchant']!, _merchantMeta),
      );
    } else if (isInserting) {
      context.missing(_merchantMeta);
    }
    if (data.containsKey('is_credit')) {
      context.handle(
        _isCreditMeta,
        isCredit.isAcceptableOrUnknown(data['is_credit']!, _isCreditMeta),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('is_flagged_fee')) {
      context.handle(
        _isFlaggedFeeMeta,
        isFlaggedFee.isAcceptableOrUnknown(
          data['is_flagged_fee']!,
          _isFlaggedFeeMeta,
        ),
      );
    }
    if (data.containsKey('flag_reason')) {
      context.handle(
        _flagReasonMeta,
        flagReason.isAcceptableOrUnknown(data['flag_reason']!, _flagReasonMeta),
      );
    }
    if (data.containsKey('event_key')) {
      context.handle(
        _eventKeyMeta,
        eventKey.isAcceptableOrUnknown(data['event_key']!, _eventKeyMeta),
      );
    }
    if (data.containsKey('is_emi_installment')) {
      context.handle(
        _isEmiInstallmentMeta,
        isEmiInstallment.isAcceptableOrUnknown(
          data['is_emi_installment']!,
          _isEmiInstallmentMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CardTransactionEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CardTransactionEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      cardId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}card_id'],
      )!,
      statementId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}statement_id'],
      ),
      txDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}tx_date'],
      )!,
      merchant: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}merchant'],
      )!,
      amount: $CardTransactionsTable.$converteramount.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}amount'],
        )!,
      ),
      isCredit: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_credit'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      isFlaggedFee: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_flagged_fee'],
      )!,
      flagReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}flag_reason'],
      )!,
      eventKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_key'],
      ),
      isEmiInstallment: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_emi_installment'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CardTransactionsTable createAlias(String alias) {
    return $CardTransactionsTable(attachedDatabase, alias);
  }

  static TypeConverter<double, int> $converteramount = const PaiseConverter();
}

class CardTransactionEntry extends DataClass
    implements Insertable<CardTransactionEntry> {
  final int id;
  final int cardId;
  final int? statementId;
  final DateTime txDate;
  final String merchant;
  final double amount;
  final bool isCredit;
  final String category;
  final String source;
  final bool isFlaggedFee;
  final String flagReason;
  final String? eventKey;
  final bool isEmiInstallment;
  final DateTime createdAt;
  const CardTransactionEntry({
    required this.id,
    required this.cardId,
    this.statementId,
    required this.txDate,
    required this.merchant,
    required this.amount,
    required this.isCredit,
    required this.category,
    required this.source,
    required this.isFlaggedFee,
    required this.flagReason,
    this.eventKey,
    required this.isEmiInstallment,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['card_id'] = Variable<int>(cardId);
    if (!nullToAbsent || statementId != null) {
      map['statement_id'] = Variable<int>(statementId);
    }
    map['tx_date'] = Variable<DateTime>(txDate);
    map['merchant'] = Variable<String>(merchant);
    {
      map['amount'] = Variable<int>(
        $CardTransactionsTable.$converteramount.toSql(amount),
      );
    }
    map['is_credit'] = Variable<bool>(isCredit);
    map['category'] = Variable<String>(category);
    map['source'] = Variable<String>(source);
    map['is_flagged_fee'] = Variable<bool>(isFlaggedFee);
    map['flag_reason'] = Variable<String>(flagReason);
    if (!nullToAbsent || eventKey != null) {
      map['event_key'] = Variable<String>(eventKey);
    }
    map['is_emi_installment'] = Variable<bool>(isEmiInstallment);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  CardTransactionsCompanion toCompanion(bool nullToAbsent) {
    return CardTransactionsCompanion(
      id: Value(id),
      cardId: Value(cardId),
      statementId: statementId == null && nullToAbsent
          ? const Value.absent()
          : Value(statementId),
      txDate: Value(txDate),
      merchant: Value(merchant),
      amount: Value(amount),
      isCredit: Value(isCredit),
      category: Value(category),
      source: Value(source),
      isFlaggedFee: Value(isFlaggedFee),
      flagReason: Value(flagReason),
      eventKey: eventKey == null && nullToAbsent
          ? const Value.absent()
          : Value(eventKey),
      isEmiInstallment: Value(isEmiInstallment),
      createdAt: Value(createdAt),
    );
  }

  factory CardTransactionEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CardTransactionEntry(
      id: serializer.fromJson<int>(json['id']),
      cardId: serializer.fromJson<int>(json['cardId']),
      statementId: serializer.fromJson<int?>(json['statementId']),
      txDate: serializer.fromJson<DateTime>(json['txDate']),
      merchant: serializer.fromJson<String>(json['merchant']),
      amount: serializer.fromJson<double>(json['amount']),
      isCredit: serializer.fromJson<bool>(json['isCredit']),
      category: serializer.fromJson<String>(json['category']),
      source: serializer.fromJson<String>(json['source']),
      isFlaggedFee: serializer.fromJson<bool>(json['isFlaggedFee']),
      flagReason: serializer.fromJson<String>(json['flagReason']),
      eventKey: serializer.fromJson<String?>(json['eventKey']),
      isEmiInstallment: serializer.fromJson<bool>(json['isEmiInstallment']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'cardId': serializer.toJson<int>(cardId),
      'statementId': serializer.toJson<int?>(statementId),
      'txDate': serializer.toJson<DateTime>(txDate),
      'merchant': serializer.toJson<String>(merchant),
      'amount': serializer.toJson<double>(amount),
      'isCredit': serializer.toJson<bool>(isCredit),
      'category': serializer.toJson<String>(category),
      'source': serializer.toJson<String>(source),
      'isFlaggedFee': serializer.toJson<bool>(isFlaggedFee),
      'flagReason': serializer.toJson<String>(flagReason),
      'eventKey': serializer.toJson<String?>(eventKey),
      'isEmiInstallment': serializer.toJson<bool>(isEmiInstallment),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  CardTransactionEntry copyWith({
    int? id,
    int? cardId,
    Value<int?> statementId = const Value.absent(),
    DateTime? txDate,
    String? merchant,
    double? amount,
    bool? isCredit,
    String? category,
    String? source,
    bool? isFlaggedFee,
    String? flagReason,
    Value<String?> eventKey = const Value.absent(),
    bool? isEmiInstallment,
    DateTime? createdAt,
  }) => CardTransactionEntry(
    id: id ?? this.id,
    cardId: cardId ?? this.cardId,
    statementId: statementId.present ? statementId.value : this.statementId,
    txDate: txDate ?? this.txDate,
    merchant: merchant ?? this.merchant,
    amount: amount ?? this.amount,
    isCredit: isCredit ?? this.isCredit,
    category: category ?? this.category,
    source: source ?? this.source,
    isFlaggedFee: isFlaggedFee ?? this.isFlaggedFee,
    flagReason: flagReason ?? this.flagReason,
    eventKey: eventKey.present ? eventKey.value : this.eventKey,
    isEmiInstallment: isEmiInstallment ?? this.isEmiInstallment,
    createdAt: createdAt ?? this.createdAt,
  );
  CardTransactionEntry copyWithCompanion(CardTransactionsCompanion data) {
    return CardTransactionEntry(
      id: data.id.present ? data.id.value : this.id,
      cardId: data.cardId.present ? data.cardId.value : this.cardId,
      statementId: data.statementId.present
          ? data.statementId.value
          : this.statementId,
      txDate: data.txDate.present ? data.txDate.value : this.txDate,
      merchant: data.merchant.present ? data.merchant.value : this.merchant,
      amount: data.amount.present ? data.amount.value : this.amount,
      isCredit: data.isCredit.present ? data.isCredit.value : this.isCredit,
      category: data.category.present ? data.category.value : this.category,
      source: data.source.present ? data.source.value : this.source,
      isFlaggedFee: data.isFlaggedFee.present
          ? data.isFlaggedFee.value
          : this.isFlaggedFee,
      flagReason: data.flagReason.present
          ? data.flagReason.value
          : this.flagReason,
      eventKey: data.eventKey.present ? data.eventKey.value : this.eventKey,
      isEmiInstallment: data.isEmiInstallment.present
          ? data.isEmiInstallment.value
          : this.isEmiInstallment,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CardTransactionEntry(')
          ..write('id: $id, ')
          ..write('cardId: $cardId, ')
          ..write('statementId: $statementId, ')
          ..write('txDate: $txDate, ')
          ..write('merchant: $merchant, ')
          ..write('amount: $amount, ')
          ..write('isCredit: $isCredit, ')
          ..write('category: $category, ')
          ..write('source: $source, ')
          ..write('isFlaggedFee: $isFlaggedFee, ')
          ..write('flagReason: $flagReason, ')
          ..write('eventKey: $eventKey, ')
          ..write('isEmiInstallment: $isEmiInstallment, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    cardId,
    statementId,
    txDate,
    merchant,
    amount,
    isCredit,
    category,
    source,
    isFlaggedFee,
    flagReason,
    eventKey,
    isEmiInstallment,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CardTransactionEntry &&
          other.id == this.id &&
          other.cardId == this.cardId &&
          other.statementId == this.statementId &&
          other.txDate == this.txDate &&
          other.merchant == this.merchant &&
          other.amount == this.amount &&
          other.isCredit == this.isCredit &&
          other.category == this.category &&
          other.source == this.source &&
          other.isFlaggedFee == this.isFlaggedFee &&
          other.flagReason == this.flagReason &&
          other.eventKey == this.eventKey &&
          other.isEmiInstallment == this.isEmiInstallment &&
          other.createdAt == this.createdAt);
}

class CardTransactionsCompanion extends UpdateCompanion<CardTransactionEntry> {
  final Value<int> id;
  final Value<int> cardId;
  final Value<int?> statementId;
  final Value<DateTime> txDate;
  final Value<String> merchant;
  final Value<double> amount;
  final Value<bool> isCredit;
  final Value<String> category;
  final Value<String> source;
  final Value<bool> isFlaggedFee;
  final Value<String> flagReason;
  final Value<String?> eventKey;
  final Value<bool> isEmiInstallment;
  final Value<DateTime> createdAt;
  const CardTransactionsCompanion({
    this.id = const Value.absent(),
    this.cardId = const Value.absent(),
    this.statementId = const Value.absent(),
    this.txDate = const Value.absent(),
    this.merchant = const Value.absent(),
    this.amount = const Value.absent(),
    this.isCredit = const Value.absent(),
    this.category = const Value.absent(),
    this.source = const Value.absent(),
    this.isFlaggedFee = const Value.absent(),
    this.flagReason = const Value.absent(),
    this.eventKey = const Value.absent(),
    this.isEmiInstallment = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  CardTransactionsCompanion.insert({
    this.id = const Value.absent(),
    required int cardId,
    this.statementId = const Value.absent(),
    required DateTime txDate,
    required String merchant,
    required double amount,
    this.isCredit = const Value.absent(),
    this.category = const Value.absent(),
    this.source = const Value.absent(),
    this.isFlaggedFee = const Value.absent(),
    this.flagReason = const Value.absent(),
    this.eventKey = const Value.absent(),
    this.isEmiInstallment = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : cardId = Value(cardId),
       txDate = Value(txDate),
       merchant = Value(merchant),
       amount = Value(amount);
  static Insertable<CardTransactionEntry> custom({
    Expression<int>? id,
    Expression<int>? cardId,
    Expression<int>? statementId,
    Expression<DateTime>? txDate,
    Expression<String>? merchant,
    Expression<int>? amount,
    Expression<bool>? isCredit,
    Expression<String>? category,
    Expression<String>? source,
    Expression<bool>? isFlaggedFee,
    Expression<String>? flagReason,
    Expression<String>? eventKey,
    Expression<bool>? isEmiInstallment,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (cardId != null) 'card_id': cardId,
      if (statementId != null) 'statement_id': statementId,
      if (txDate != null) 'tx_date': txDate,
      if (merchant != null) 'merchant': merchant,
      if (amount != null) 'amount': amount,
      if (isCredit != null) 'is_credit': isCredit,
      if (category != null) 'category': category,
      if (source != null) 'source': source,
      if (isFlaggedFee != null) 'is_flagged_fee': isFlaggedFee,
      if (flagReason != null) 'flag_reason': flagReason,
      if (eventKey != null) 'event_key': eventKey,
      if (isEmiInstallment != null) 'is_emi_installment': isEmiInstallment,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  CardTransactionsCompanion copyWith({
    Value<int>? id,
    Value<int>? cardId,
    Value<int?>? statementId,
    Value<DateTime>? txDate,
    Value<String>? merchant,
    Value<double>? amount,
    Value<bool>? isCredit,
    Value<String>? category,
    Value<String>? source,
    Value<bool>? isFlaggedFee,
    Value<String>? flagReason,
    Value<String?>? eventKey,
    Value<bool>? isEmiInstallment,
    Value<DateTime>? createdAt,
  }) {
    return CardTransactionsCompanion(
      id: id ?? this.id,
      cardId: cardId ?? this.cardId,
      statementId: statementId ?? this.statementId,
      txDate: txDate ?? this.txDate,
      merchant: merchant ?? this.merchant,
      amount: amount ?? this.amount,
      isCredit: isCredit ?? this.isCredit,
      category: category ?? this.category,
      source: source ?? this.source,
      isFlaggedFee: isFlaggedFee ?? this.isFlaggedFee,
      flagReason: flagReason ?? this.flagReason,
      eventKey: eventKey ?? this.eventKey,
      isEmiInstallment: isEmiInstallment ?? this.isEmiInstallment,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (cardId.present) {
      map['card_id'] = Variable<int>(cardId.value);
    }
    if (statementId.present) {
      map['statement_id'] = Variable<int>(statementId.value);
    }
    if (txDate.present) {
      map['tx_date'] = Variable<DateTime>(txDate.value);
    }
    if (merchant.present) {
      map['merchant'] = Variable<String>(merchant.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(
        $CardTransactionsTable.$converteramount.toSql(amount.value),
      );
    }
    if (isCredit.present) {
      map['is_credit'] = Variable<bool>(isCredit.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (isFlaggedFee.present) {
      map['is_flagged_fee'] = Variable<bool>(isFlaggedFee.value);
    }
    if (flagReason.present) {
      map['flag_reason'] = Variable<String>(flagReason.value);
    }
    if (eventKey.present) {
      map['event_key'] = Variable<String>(eventKey.value);
    }
    if (isEmiInstallment.present) {
      map['is_emi_installment'] = Variable<bool>(isEmiInstallment.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CardTransactionsCompanion(')
          ..write('id: $id, ')
          ..write('cardId: $cardId, ')
          ..write('statementId: $statementId, ')
          ..write('txDate: $txDate, ')
          ..write('merchant: $merchant, ')
          ..write('amount: $amount, ')
          ..write('isCredit: $isCredit, ')
          ..write('category: $category, ')
          ..write('source: $source, ')
          ..write('isFlaggedFee: $isFlaggedFee, ')
          ..write('flagReason: $flagReason, ')
          ..write('eventKey: $eventKey, ')
          ..write('isEmiInstallment: $isEmiInstallment, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $SmsSyncCheckpointsTable extends SmsSyncCheckpoints
    with TableInfo<$SmsSyncCheckpointsTable, SmsSyncCheckpointEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SmsSyncCheckpointsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _lastSmsDateMsMeta = const VerificationMeta(
    'lastSmsDateMs',
  );
  @override
  late final GeneratedColumn<int> lastSmsDateMs = GeneratedColumn<int>(
    'last_sms_date_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastSmsIdMeta = const VerificationMeta(
    'lastSmsId',
  );
  @override
  late final GeneratedColumn<int> lastSmsId = GeneratedColumn<int>(
    'last_sms_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    lastSmsDateMs,
    lastSmsId,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sms_sync_checkpoints';
  @override
  VerificationContext validateIntegrity(
    Insertable<SmsSyncCheckpointEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('last_sms_date_ms')) {
      context.handle(
        _lastSmsDateMsMeta,
        lastSmsDateMs.isAcceptableOrUnknown(
          data['last_sms_date_ms']!,
          _lastSmsDateMsMeta,
        ),
      );
    }
    if (data.containsKey('last_sms_id')) {
      context.handle(
        _lastSmsIdMeta,
        lastSmsId.isAcceptableOrUnknown(data['last_sms_id']!, _lastSmsIdMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SmsSyncCheckpointEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SmsSyncCheckpointEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      lastSmsDateMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_sms_date_ms'],
      )!,
      lastSmsId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_sms_id'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SmsSyncCheckpointsTable createAlias(String alias) {
    return $SmsSyncCheckpointsTable(attachedDatabase, alias);
  }
}

class SmsSyncCheckpointEntry extends DataClass
    implements Insertable<SmsSyncCheckpointEntry> {
  final int id;
  final int lastSmsDateMs;
  final int lastSmsId;
  final DateTime updatedAt;
  const SmsSyncCheckpointEntry({
    required this.id,
    required this.lastSmsDateMs,
    required this.lastSmsId,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['last_sms_date_ms'] = Variable<int>(lastSmsDateMs);
    map['last_sms_id'] = Variable<int>(lastSmsId);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SmsSyncCheckpointsCompanion toCompanion(bool nullToAbsent) {
    return SmsSyncCheckpointsCompanion(
      id: Value(id),
      lastSmsDateMs: Value(lastSmsDateMs),
      lastSmsId: Value(lastSmsId),
      updatedAt: Value(updatedAt),
    );
  }

  factory SmsSyncCheckpointEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SmsSyncCheckpointEntry(
      id: serializer.fromJson<int>(json['id']),
      lastSmsDateMs: serializer.fromJson<int>(json['lastSmsDateMs']),
      lastSmsId: serializer.fromJson<int>(json['lastSmsId']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'lastSmsDateMs': serializer.toJson<int>(lastSmsDateMs),
      'lastSmsId': serializer.toJson<int>(lastSmsId),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SmsSyncCheckpointEntry copyWith({
    int? id,
    int? lastSmsDateMs,
    int? lastSmsId,
    DateTime? updatedAt,
  }) => SmsSyncCheckpointEntry(
    id: id ?? this.id,
    lastSmsDateMs: lastSmsDateMs ?? this.lastSmsDateMs,
    lastSmsId: lastSmsId ?? this.lastSmsId,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  SmsSyncCheckpointEntry copyWithCompanion(SmsSyncCheckpointsCompanion data) {
    return SmsSyncCheckpointEntry(
      id: data.id.present ? data.id.value : this.id,
      lastSmsDateMs: data.lastSmsDateMs.present
          ? data.lastSmsDateMs.value
          : this.lastSmsDateMs,
      lastSmsId: data.lastSmsId.present ? data.lastSmsId.value : this.lastSmsId,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SmsSyncCheckpointEntry(')
          ..write('id: $id, ')
          ..write('lastSmsDateMs: $lastSmsDateMs, ')
          ..write('lastSmsId: $lastSmsId, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, lastSmsDateMs, lastSmsId, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SmsSyncCheckpointEntry &&
          other.id == this.id &&
          other.lastSmsDateMs == this.lastSmsDateMs &&
          other.lastSmsId == this.lastSmsId &&
          other.updatedAt == this.updatedAt);
}

class SmsSyncCheckpointsCompanion
    extends UpdateCompanion<SmsSyncCheckpointEntry> {
  final Value<int> id;
  final Value<int> lastSmsDateMs;
  final Value<int> lastSmsId;
  final Value<DateTime> updatedAt;
  const SmsSyncCheckpointsCompanion({
    this.id = const Value.absent(),
    this.lastSmsDateMs = const Value.absent(),
    this.lastSmsId = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  SmsSyncCheckpointsCompanion.insert({
    this.id = const Value.absent(),
    this.lastSmsDateMs = const Value.absent(),
    this.lastSmsId = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  static Insertable<SmsSyncCheckpointEntry> custom({
    Expression<int>? id,
    Expression<int>? lastSmsDateMs,
    Expression<int>? lastSmsId,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (lastSmsDateMs != null) 'last_sms_date_ms': lastSmsDateMs,
      if (lastSmsId != null) 'last_sms_id': lastSmsId,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  SmsSyncCheckpointsCompanion copyWith({
    Value<int>? id,
    Value<int>? lastSmsDateMs,
    Value<int>? lastSmsId,
    Value<DateTime>? updatedAt,
  }) {
    return SmsSyncCheckpointsCompanion(
      id: id ?? this.id,
      lastSmsDateMs: lastSmsDateMs ?? this.lastSmsDateMs,
      lastSmsId: lastSmsId ?? this.lastSmsId,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (lastSmsDateMs.present) {
      map['last_sms_date_ms'] = Variable<int>(lastSmsDateMs.value);
    }
    if (lastSmsId.present) {
      map['last_sms_id'] = Variable<int>(lastSmsId.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SmsSyncCheckpointsCompanion(')
          ..write('id: $id, ')
          ..write('lastSmsDateMs: $lastSmsDateMs, ')
          ..write('lastSmsId: $lastSmsId, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ProcessedSmsKeysTable extends ProcessedSmsKeys
    with TableInfo<$ProcessedSmsKeysTable, ProcessedSmsKeyEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProcessedSmsKeysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _dedupeKeyMeta = const VerificationMeta(
    'dedupeKey',
  );
  @override
  late final GeneratedColumn<String> dedupeKey = GeneratedColumn<String>(
    'dedupe_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _cardIdMeta = const VerificationMeta('cardId');
  @override
  late final GeneratedColumn<int> cardId = GeneratedColumn<int>(
    'card_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES credit_cards (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _cycleDateMeta = const VerificationMeta(
    'cycleDate',
  );
  @override
  late final GeneratedColumn<DateTime> cycleDate = GeneratedColumn<DateTime>(
    'cycle_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _smsDateMsMeta = const VerificationMeta(
    'smsDateMs',
  );
  @override
  late final GeneratedColumn<int> smsDateMs = GeneratedColumn<int>(
    'sms_date_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dedupeKey,
    cardId,
    cycleDate,
    status,
    smsDateMs,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'processed_sms_keys';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProcessedSmsKeyEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('dedupe_key')) {
      context.handle(
        _dedupeKeyMeta,
        dedupeKey.isAcceptableOrUnknown(data['dedupe_key']!, _dedupeKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dedupeKeyMeta);
    }
    if (data.containsKey('card_id')) {
      context.handle(
        _cardIdMeta,
        cardId.isAcceptableOrUnknown(data['card_id']!, _cardIdMeta),
      );
    }
    if (data.containsKey('cycle_date')) {
      context.handle(
        _cycleDateMeta,
        cycleDate.isAcceptableOrUnknown(data['cycle_date']!, _cycleDateMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('sms_date_ms')) {
      context.handle(
        _smsDateMsMeta,
        smsDateMs.isAcceptableOrUnknown(data['sms_date_ms']!, _smsDateMsMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProcessedSmsKeyEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProcessedSmsKeyEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      dedupeKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dedupe_key'],
      )!,
      cardId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}card_id'],
      ),
      cycleDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cycle_date'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      smsDateMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sms_date_ms'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ProcessedSmsKeysTable createAlias(String alias) {
    return $ProcessedSmsKeysTable(attachedDatabase, alias);
  }
}

class ProcessedSmsKeyEntry extends DataClass
    implements Insertable<ProcessedSmsKeyEntry> {
  final int id;
  final String dedupeKey;
  final int? cardId;
  final DateTime? cycleDate;
  final String status;
  final int smsDateMs;
  final DateTime updatedAt;
  const ProcessedSmsKeyEntry({
    required this.id,
    required this.dedupeKey,
    this.cardId,
    this.cycleDate,
    required this.status,
    required this.smsDateMs,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['dedupe_key'] = Variable<String>(dedupeKey);
    if (!nullToAbsent || cardId != null) {
      map['card_id'] = Variable<int>(cardId);
    }
    if (!nullToAbsent || cycleDate != null) {
      map['cycle_date'] = Variable<DateTime>(cycleDate);
    }
    map['status'] = Variable<String>(status);
    map['sms_date_ms'] = Variable<int>(smsDateMs);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ProcessedSmsKeysCompanion toCompanion(bool nullToAbsent) {
    return ProcessedSmsKeysCompanion(
      id: Value(id),
      dedupeKey: Value(dedupeKey),
      cardId: cardId == null && nullToAbsent
          ? const Value.absent()
          : Value(cardId),
      cycleDate: cycleDate == null && nullToAbsent
          ? const Value.absent()
          : Value(cycleDate),
      status: Value(status),
      smsDateMs: Value(smsDateMs),
      updatedAt: Value(updatedAt),
    );
  }

  factory ProcessedSmsKeyEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProcessedSmsKeyEntry(
      id: serializer.fromJson<int>(json['id']),
      dedupeKey: serializer.fromJson<String>(json['dedupeKey']),
      cardId: serializer.fromJson<int?>(json['cardId']),
      cycleDate: serializer.fromJson<DateTime?>(json['cycleDate']),
      status: serializer.fromJson<String>(json['status']),
      smsDateMs: serializer.fromJson<int>(json['smsDateMs']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'dedupeKey': serializer.toJson<String>(dedupeKey),
      'cardId': serializer.toJson<int?>(cardId),
      'cycleDate': serializer.toJson<DateTime?>(cycleDate),
      'status': serializer.toJson<String>(status),
      'smsDateMs': serializer.toJson<int>(smsDateMs),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ProcessedSmsKeyEntry copyWith({
    int? id,
    String? dedupeKey,
    Value<int?> cardId = const Value.absent(),
    Value<DateTime?> cycleDate = const Value.absent(),
    String? status,
    int? smsDateMs,
    DateTime? updatedAt,
  }) => ProcessedSmsKeyEntry(
    id: id ?? this.id,
    dedupeKey: dedupeKey ?? this.dedupeKey,
    cardId: cardId.present ? cardId.value : this.cardId,
    cycleDate: cycleDate.present ? cycleDate.value : this.cycleDate,
    status: status ?? this.status,
    smsDateMs: smsDateMs ?? this.smsDateMs,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ProcessedSmsKeyEntry copyWithCompanion(ProcessedSmsKeysCompanion data) {
    return ProcessedSmsKeyEntry(
      id: data.id.present ? data.id.value : this.id,
      dedupeKey: data.dedupeKey.present ? data.dedupeKey.value : this.dedupeKey,
      cardId: data.cardId.present ? data.cardId.value : this.cardId,
      cycleDate: data.cycleDate.present ? data.cycleDate.value : this.cycleDate,
      status: data.status.present ? data.status.value : this.status,
      smsDateMs: data.smsDateMs.present ? data.smsDateMs.value : this.smsDateMs,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProcessedSmsKeyEntry(')
          ..write('id: $id, ')
          ..write('dedupeKey: $dedupeKey, ')
          ..write('cardId: $cardId, ')
          ..write('cycleDate: $cycleDate, ')
          ..write('status: $status, ')
          ..write('smsDateMs: $smsDateMs, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    dedupeKey,
    cardId,
    cycleDate,
    status,
    smsDateMs,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProcessedSmsKeyEntry &&
          other.id == this.id &&
          other.dedupeKey == this.dedupeKey &&
          other.cardId == this.cardId &&
          other.cycleDate == this.cycleDate &&
          other.status == this.status &&
          other.smsDateMs == this.smsDateMs &&
          other.updatedAt == this.updatedAt);
}

class ProcessedSmsKeysCompanion extends UpdateCompanion<ProcessedSmsKeyEntry> {
  final Value<int> id;
  final Value<String> dedupeKey;
  final Value<int?> cardId;
  final Value<DateTime?> cycleDate;
  final Value<String> status;
  final Value<int> smsDateMs;
  final Value<DateTime> updatedAt;
  const ProcessedSmsKeysCompanion({
    this.id = const Value.absent(),
    this.dedupeKey = const Value.absent(),
    this.cardId = const Value.absent(),
    this.cycleDate = const Value.absent(),
    this.status = const Value.absent(),
    this.smsDateMs = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ProcessedSmsKeysCompanion.insert({
    this.id = const Value.absent(),
    required String dedupeKey,
    this.cardId = const Value.absent(),
    this.cycleDate = const Value.absent(),
    required String status,
    this.smsDateMs = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : dedupeKey = Value(dedupeKey),
       status = Value(status);
  static Insertable<ProcessedSmsKeyEntry> custom({
    Expression<int>? id,
    Expression<String>? dedupeKey,
    Expression<int>? cardId,
    Expression<DateTime>? cycleDate,
    Expression<String>? status,
    Expression<int>? smsDateMs,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dedupeKey != null) 'dedupe_key': dedupeKey,
      if (cardId != null) 'card_id': cardId,
      if (cycleDate != null) 'cycle_date': cycleDate,
      if (status != null) 'status': status,
      if (smsDateMs != null) 'sms_date_ms': smsDateMs,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ProcessedSmsKeysCompanion copyWith({
    Value<int>? id,
    Value<String>? dedupeKey,
    Value<int?>? cardId,
    Value<DateTime?>? cycleDate,
    Value<String>? status,
    Value<int>? smsDateMs,
    Value<DateTime>? updatedAt,
  }) {
    return ProcessedSmsKeysCompanion(
      id: id ?? this.id,
      dedupeKey: dedupeKey ?? this.dedupeKey,
      cardId: cardId ?? this.cardId,
      cycleDate: cycleDate ?? this.cycleDate,
      status: status ?? this.status,
      smsDateMs: smsDateMs ?? this.smsDateMs,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (dedupeKey.present) {
      map['dedupe_key'] = Variable<String>(dedupeKey.value);
    }
    if (cardId.present) {
      map['card_id'] = Variable<int>(cardId.value);
    }
    if (cycleDate.present) {
      map['cycle_date'] = Variable<DateTime>(cycleDate.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (smsDateMs.present) {
      map['sms_date_ms'] = Variable<int>(smsDateMs.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProcessedSmsKeysCompanion(')
          ..write('id: $id, ')
          ..write('dedupeKey: $dedupeKey, ')
          ..write('cardId: $cardId, ')
          ..write('cycleDate: $cycleDate, ')
          ..write('status: $status, ')
          ..write('smsDateMs: $smsDateMs, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ProcessedImapUidsTable extends ProcessedImapUids
    with TableInfo<$ProcessedImapUidsTable, ProcessedImapUidEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProcessedImapUidsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _scopeHashMeta = const VerificationMeta(
    'scopeHash',
  );
  @override
  late final GeneratedColumn<String> scopeHash = GeneratedColumn<String>(
    'scope_hash',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 64,
      maxTextLength: 64,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _uidMeta = const VerificationMeta('uid');
  @override
  late final GeneratedColumn<int> uid = GeneratedColumn<int>(
    'uid',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _processedAtMeta = const VerificationMeta(
    'processedAt',
  );
  @override
  late final GeneratedColumn<DateTime> processedAt = GeneratedColumn<DateTime>(
    'processed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    scopeHash,
    uid,
    status,
    processedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'processed_imap_uids';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProcessedImapUidEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('scope_hash')) {
      context.handle(
        _scopeHashMeta,
        scopeHash.isAcceptableOrUnknown(data['scope_hash']!, _scopeHashMeta),
      );
    } else if (isInserting) {
      context.missing(_scopeHashMeta);
    }
    if (data.containsKey('uid')) {
      context.handle(
        _uidMeta,
        uid.isAcceptableOrUnknown(data['uid']!, _uidMeta),
      );
    } else if (isInserting) {
      context.missing(_uidMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('processed_at')) {
      context.handle(
        _processedAtMeta,
        processedAt.isAcceptableOrUnknown(
          data['processed_at']!,
          _processedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {scopeHash, uid},
  ];
  @override
  ProcessedImapUidEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProcessedImapUidEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      scopeHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scope_hash'],
      )!,
      uid: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}uid'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      processedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}processed_at'],
      )!,
    );
  }

  @override
  $ProcessedImapUidsTable createAlias(String alias) {
    return $ProcessedImapUidsTable(attachedDatabase, alias);
  }
}

class ProcessedImapUidEntry extends DataClass
    implements Insertable<ProcessedImapUidEntry> {
  final int id;
  final String scopeHash;
  final int uid;
  final String status;
  final DateTime processedAt;
  const ProcessedImapUidEntry({
    required this.id,
    required this.scopeHash,
    required this.uid,
    required this.status,
    required this.processedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['scope_hash'] = Variable<String>(scopeHash);
    map['uid'] = Variable<int>(uid);
    map['status'] = Variable<String>(status);
    map['processed_at'] = Variable<DateTime>(processedAt);
    return map;
  }

  ProcessedImapUidsCompanion toCompanion(bool nullToAbsent) {
    return ProcessedImapUidsCompanion(
      id: Value(id),
      scopeHash: Value(scopeHash),
      uid: Value(uid),
      status: Value(status),
      processedAt: Value(processedAt),
    );
  }

  factory ProcessedImapUidEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProcessedImapUidEntry(
      id: serializer.fromJson<int>(json['id']),
      scopeHash: serializer.fromJson<String>(json['scopeHash']),
      uid: serializer.fromJson<int>(json['uid']),
      status: serializer.fromJson<String>(json['status']),
      processedAt: serializer.fromJson<DateTime>(json['processedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'scopeHash': serializer.toJson<String>(scopeHash),
      'uid': serializer.toJson<int>(uid),
      'status': serializer.toJson<String>(status),
      'processedAt': serializer.toJson<DateTime>(processedAt),
    };
  }

  ProcessedImapUidEntry copyWith({
    int? id,
    String? scopeHash,
    int? uid,
    String? status,
    DateTime? processedAt,
  }) => ProcessedImapUidEntry(
    id: id ?? this.id,
    scopeHash: scopeHash ?? this.scopeHash,
    uid: uid ?? this.uid,
    status: status ?? this.status,
    processedAt: processedAt ?? this.processedAt,
  );
  ProcessedImapUidEntry copyWithCompanion(ProcessedImapUidsCompanion data) {
    return ProcessedImapUidEntry(
      id: data.id.present ? data.id.value : this.id,
      scopeHash: data.scopeHash.present ? data.scopeHash.value : this.scopeHash,
      uid: data.uid.present ? data.uid.value : this.uid,
      status: data.status.present ? data.status.value : this.status,
      processedAt: data.processedAt.present
          ? data.processedAt.value
          : this.processedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProcessedImapUidEntry(')
          ..write('id: $id, ')
          ..write('scopeHash: $scopeHash, ')
          ..write('uid: $uid, ')
          ..write('status: $status, ')
          ..write('processedAt: $processedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, scopeHash, uid, status, processedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProcessedImapUidEntry &&
          other.id == this.id &&
          other.scopeHash == this.scopeHash &&
          other.uid == this.uid &&
          other.status == this.status &&
          other.processedAt == this.processedAt);
}

class ProcessedImapUidsCompanion
    extends UpdateCompanion<ProcessedImapUidEntry> {
  final Value<int> id;
  final Value<String> scopeHash;
  final Value<int> uid;
  final Value<String> status;
  final Value<DateTime> processedAt;
  const ProcessedImapUidsCompanion({
    this.id = const Value.absent(),
    this.scopeHash = const Value.absent(),
    this.uid = const Value.absent(),
    this.status = const Value.absent(),
    this.processedAt = const Value.absent(),
  });
  ProcessedImapUidsCompanion.insert({
    this.id = const Value.absent(),
    required String scopeHash,
    required int uid,
    required String status,
    this.processedAt = const Value.absent(),
  }) : scopeHash = Value(scopeHash),
       uid = Value(uid),
       status = Value(status);
  static Insertable<ProcessedImapUidEntry> custom({
    Expression<int>? id,
    Expression<String>? scopeHash,
    Expression<int>? uid,
    Expression<String>? status,
    Expression<DateTime>? processedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (scopeHash != null) 'scope_hash': scopeHash,
      if (uid != null) 'uid': uid,
      if (status != null) 'status': status,
      if (processedAt != null) 'processed_at': processedAt,
    });
  }

  ProcessedImapUidsCompanion copyWith({
    Value<int>? id,
    Value<String>? scopeHash,
    Value<int>? uid,
    Value<String>? status,
    Value<DateTime>? processedAt,
  }) {
    return ProcessedImapUidsCompanion(
      id: id ?? this.id,
      scopeHash: scopeHash ?? this.scopeHash,
      uid: uid ?? this.uid,
      status: status ?? this.status,
      processedAt: processedAt ?? this.processedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (scopeHash.present) {
      map['scope_hash'] = Variable<String>(scopeHash.value);
    }
    if (uid.present) {
      map['uid'] = Variable<int>(uid.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (processedAt.present) {
      map['processed_at'] = Variable<DateTime>(processedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProcessedImapUidsCompanion(')
          ..write('id: $id, ')
          ..write('scopeHash: $scopeHash, ')
          ..write('uid: $uid, ')
          ..write('status: $status, ')
          ..write('processedAt: $processedAt')
          ..write(')'))
        .toString();
  }
}

class $CardBillingCyclesTable extends CardBillingCycles
    with TableInfo<$CardBillingCyclesTable, BillingEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CardBillingCyclesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _cardIdMeta = const VerificationMeta('cardId');
  @override
  late final GeneratedColumn<int> cardId = GeneratedColumn<int>(
    'card_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES credit_cards (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _statementDateMeta = const VerificationMeta(
    'statementDate',
  );
  @override
  late final GeneratedColumn<DateTime> statementDate =
      GeneratedColumn<DateTime>(
        'statement_date',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _dueDateMeta = const VerificationMeta(
    'dueDate',
  );
  @override
  late final GeneratedColumn<DateTime> dueDate = GeneratedColumn<DateTime>(
    'due_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _billedPaiseMeta = const VerificationMeta(
    'billedPaise',
  );
  @override
  late final GeneratedColumn<int> billedPaise = GeneratedColumn<int>(
    'billed_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minimumPaiseMeta = const VerificationMeta(
    'minimumPaise',
  );
  @override
  late final GeneratedColumn<int> minimumPaise = GeneratedColumn<int>(
    'minimum_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _needsReviewMeta = const VerificationMeta(
    'needsReview',
  );
  @override
  late final GeneratedColumn<bool> needsReview = GeneratedColumn<bool>(
    'needs_review',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("needs_review" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    cardId,
    statementDate,
    dueDate,
    billedPaise,
    minimumPaise,
    source,
    needsReview,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'card_billing_cycles';
  @override
  VerificationContext validateIntegrity(
    Insertable<BillingEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('card_id')) {
      context.handle(
        _cardIdMeta,
        cardId.isAcceptableOrUnknown(data['card_id']!, _cardIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cardIdMeta);
    }
    if (data.containsKey('statement_date')) {
      context.handle(
        _statementDateMeta,
        statementDate.isAcceptableOrUnknown(
          data['statement_date']!,
          _statementDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_statementDateMeta);
    }
    if (data.containsKey('due_date')) {
      context.handle(
        _dueDateMeta,
        dueDate.isAcceptableOrUnknown(data['due_date']!, _dueDateMeta),
      );
    } else if (isInserting) {
      context.missing(_dueDateMeta);
    }
    if (data.containsKey('billed_paise')) {
      context.handle(
        _billedPaiseMeta,
        billedPaise.isAcceptableOrUnknown(
          data['billed_paise']!,
          _billedPaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_billedPaiseMeta);
    }
    if (data.containsKey('minimum_paise')) {
      context.handle(
        _minimumPaiseMeta,
        minimumPaise.isAcceptableOrUnknown(
          data['minimum_paise']!,
          _minimumPaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_minimumPaiseMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('needs_review')) {
      context.handle(
        _needsReviewMeta,
        needsReview.isAcceptableOrUnknown(
          data['needs_review']!,
          _needsReviewMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {cardId, statementDate};
  @override
  BillingEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BillingEntry(
      cardId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}card_id'],
      )!,
      statementDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}statement_date'],
      )!,
      dueDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}due_date'],
      )!,
      billedPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}billed_paise'],
      )!,
      minimumPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minimum_paise'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      needsReview: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}needs_review'],
      )!,
    );
  }

  @override
  $CardBillingCyclesTable createAlias(String alias) {
    return $CardBillingCyclesTable(attachedDatabase, alias);
  }
}

class BillingEntry extends DataClass implements Insertable<BillingEntry> {
  final int cardId;
  final DateTime statementDate;
  final DateTime dueDate;
  final int billedPaise;
  final int minimumPaise;
  final String source;
  final bool needsReview;
  const BillingEntry({
    required this.cardId,
    required this.statementDate,
    required this.dueDate,
    required this.billedPaise,
    required this.minimumPaise,
    required this.source,
    required this.needsReview,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['card_id'] = Variable<int>(cardId);
    map['statement_date'] = Variable<DateTime>(statementDate);
    map['due_date'] = Variable<DateTime>(dueDate);
    map['billed_paise'] = Variable<int>(billedPaise);
    map['minimum_paise'] = Variable<int>(minimumPaise);
    map['source'] = Variable<String>(source);
    map['needs_review'] = Variable<bool>(needsReview);
    return map;
  }

  CardBillingCyclesCompanion toCompanion(bool nullToAbsent) {
    return CardBillingCyclesCompanion(
      cardId: Value(cardId),
      statementDate: Value(statementDate),
      dueDate: Value(dueDate),
      billedPaise: Value(billedPaise),
      minimumPaise: Value(minimumPaise),
      source: Value(source),
      needsReview: Value(needsReview),
    );
  }

  factory BillingEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BillingEntry(
      cardId: serializer.fromJson<int>(json['cardId']),
      statementDate: serializer.fromJson<DateTime>(json['statementDate']),
      dueDate: serializer.fromJson<DateTime>(json['dueDate']),
      billedPaise: serializer.fromJson<int>(json['billedPaise']),
      minimumPaise: serializer.fromJson<int>(json['minimumPaise']),
      source: serializer.fromJson<String>(json['source']),
      needsReview: serializer.fromJson<bool>(json['needsReview']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'cardId': serializer.toJson<int>(cardId),
      'statementDate': serializer.toJson<DateTime>(statementDate),
      'dueDate': serializer.toJson<DateTime>(dueDate),
      'billedPaise': serializer.toJson<int>(billedPaise),
      'minimumPaise': serializer.toJson<int>(minimumPaise),
      'source': serializer.toJson<String>(source),
      'needsReview': serializer.toJson<bool>(needsReview),
    };
  }

  BillingEntry copyWith({
    int? cardId,
    DateTime? statementDate,
    DateTime? dueDate,
    int? billedPaise,
    int? minimumPaise,
    String? source,
    bool? needsReview,
  }) => BillingEntry(
    cardId: cardId ?? this.cardId,
    statementDate: statementDate ?? this.statementDate,
    dueDate: dueDate ?? this.dueDate,
    billedPaise: billedPaise ?? this.billedPaise,
    minimumPaise: minimumPaise ?? this.minimumPaise,
    source: source ?? this.source,
    needsReview: needsReview ?? this.needsReview,
  );
  BillingEntry copyWithCompanion(CardBillingCyclesCompanion data) {
    return BillingEntry(
      cardId: data.cardId.present ? data.cardId.value : this.cardId,
      statementDate: data.statementDate.present
          ? data.statementDate.value
          : this.statementDate,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      billedPaise: data.billedPaise.present
          ? data.billedPaise.value
          : this.billedPaise,
      minimumPaise: data.minimumPaise.present
          ? data.minimumPaise.value
          : this.minimumPaise,
      source: data.source.present ? data.source.value : this.source,
      needsReview: data.needsReview.present
          ? data.needsReview.value
          : this.needsReview,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BillingEntry(')
          ..write('cardId: $cardId, ')
          ..write('statementDate: $statementDate, ')
          ..write('dueDate: $dueDate, ')
          ..write('billedPaise: $billedPaise, ')
          ..write('minimumPaise: $minimumPaise, ')
          ..write('source: $source, ')
          ..write('needsReview: $needsReview')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    cardId,
    statementDate,
    dueDate,
    billedPaise,
    minimumPaise,
    source,
    needsReview,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BillingEntry &&
          other.cardId == this.cardId &&
          other.statementDate == this.statementDate &&
          other.dueDate == this.dueDate &&
          other.billedPaise == this.billedPaise &&
          other.minimumPaise == this.minimumPaise &&
          other.source == this.source &&
          other.needsReview == this.needsReview);
}

class CardBillingCyclesCompanion extends UpdateCompanion<BillingEntry> {
  final Value<int> cardId;
  final Value<DateTime> statementDate;
  final Value<DateTime> dueDate;
  final Value<int> billedPaise;
  final Value<int> minimumPaise;
  final Value<String> source;
  final Value<bool> needsReview;
  final Value<int> rowid;
  const CardBillingCyclesCompanion({
    this.cardId = const Value.absent(),
    this.statementDate = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.billedPaise = const Value.absent(),
    this.minimumPaise = const Value.absent(),
    this.source = const Value.absent(),
    this.needsReview = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CardBillingCyclesCompanion.insert({
    required int cardId,
    required DateTime statementDate,
    required DateTime dueDate,
    required int billedPaise,
    required int minimumPaise,
    required String source,
    this.needsReview = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : cardId = Value(cardId),
       statementDate = Value(statementDate),
       dueDate = Value(dueDate),
       billedPaise = Value(billedPaise),
       minimumPaise = Value(minimumPaise),
       source = Value(source);
  static Insertable<BillingEntry> custom({
    Expression<int>? cardId,
    Expression<DateTime>? statementDate,
    Expression<DateTime>? dueDate,
    Expression<int>? billedPaise,
    Expression<int>? minimumPaise,
    Expression<String>? source,
    Expression<bool>? needsReview,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (cardId != null) 'card_id': cardId,
      if (statementDate != null) 'statement_date': statementDate,
      if (dueDate != null) 'due_date': dueDate,
      if (billedPaise != null) 'billed_paise': billedPaise,
      if (minimumPaise != null) 'minimum_paise': minimumPaise,
      if (source != null) 'source': source,
      if (needsReview != null) 'needs_review': needsReview,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CardBillingCyclesCompanion copyWith({
    Value<int>? cardId,
    Value<DateTime>? statementDate,
    Value<DateTime>? dueDate,
    Value<int>? billedPaise,
    Value<int>? minimumPaise,
    Value<String>? source,
    Value<bool>? needsReview,
    Value<int>? rowid,
  }) {
    return CardBillingCyclesCompanion(
      cardId: cardId ?? this.cardId,
      statementDate: statementDate ?? this.statementDate,
      dueDate: dueDate ?? this.dueDate,
      billedPaise: billedPaise ?? this.billedPaise,
      minimumPaise: minimumPaise ?? this.minimumPaise,
      source: source ?? this.source,
      needsReview: needsReview ?? this.needsReview,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (cardId.present) {
      map['card_id'] = Variable<int>(cardId.value);
    }
    if (statementDate.present) {
      map['statement_date'] = Variable<DateTime>(statementDate.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<DateTime>(dueDate.value);
    }
    if (billedPaise.present) {
      map['billed_paise'] = Variable<int>(billedPaise.value);
    }
    if (minimumPaise.present) {
      map['minimum_paise'] = Variable<int>(minimumPaise.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (needsReview.present) {
      map['needs_review'] = Variable<bool>(needsReview.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CardBillingCyclesCompanion(')
          ..write('cardId: $cardId, ')
          ..write('statementDate: $statementDate, ')
          ..write('dueDate: $dueDate, ')
          ..write('billedPaise: $billedPaise, ')
          ..write('minimumPaise: $minimumPaise, ')
          ..write('source: $source, ')
          ..write('needsReview: $needsReview, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncReviewItemsTable extends SyncReviewItems
    with TableInfo<$SyncReviewItemsTable, ReviewEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncReviewItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _digestMeta = const VerificationMeta('digest');
  @override
  late final GeneratedColumn<String> digest = GeneratedColumn<String>(
    'digest',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [digest, payload];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_review_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReviewEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('digest')) {
      context.handle(
        _digestMeta,
        digest.isAcceptableOrUnknown(data['digest']!, _digestMeta),
      );
    } else if (isInserting) {
      context.missing(_digestMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {digest};
  @override
  ReviewEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReviewEntry(
      digest: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}digest'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
    );
  }

  @override
  $SyncReviewItemsTable createAlias(String alias) {
    return $SyncReviewItemsTable(attachedDatabase, alias);
  }
}

class ReviewEntry extends DataClass implements Insertable<ReviewEntry> {
  final String digest;
  final String payload;
  const ReviewEntry({required this.digest, required this.payload});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['digest'] = Variable<String>(digest);
    map['payload'] = Variable<String>(payload);
    return map;
  }

  SyncReviewItemsCompanion toCompanion(bool nullToAbsent) {
    return SyncReviewItemsCompanion(
      digest: Value(digest),
      payload: Value(payload),
    );
  }

  factory ReviewEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReviewEntry(
      digest: serializer.fromJson<String>(json['digest']),
      payload: serializer.fromJson<String>(json['payload']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'digest': serializer.toJson<String>(digest),
      'payload': serializer.toJson<String>(payload),
    };
  }

  ReviewEntry copyWith({String? digest, String? payload}) => ReviewEntry(
    digest: digest ?? this.digest,
    payload: payload ?? this.payload,
  );
  ReviewEntry copyWithCompanion(SyncReviewItemsCompanion data) {
    return ReviewEntry(
      digest: data.digest.present ? data.digest.value : this.digest,
      payload: data.payload.present ? data.payload.value : this.payload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReviewEntry(')
          ..write('digest: $digest, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(digest, payload);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReviewEntry &&
          other.digest == this.digest &&
          other.payload == this.payload);
}

class SyncReviewItemsCompanion extends UpdateCompanion<ReviewEntry> {
  final Value<String> digest;
  final Value<String> payload;
  final Value<int> rowid;
  const SyncReviewItemsCompanion({
    this.digest = const Value.absent(),
    this.payload = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncReviewItemsCompanion.insert({
    required String digest,
    required String payload,
    this.rowid = const Value.absent(),
  }) : digest = Value(digest),
       payload = Value(payload);
  static Insertable<ReviewEntry> custom({
    Expression<String>? digest,
    Expression<String>? payload,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (digest != null) 'digest': digest,
      if (payload != null) 'payload': payload,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncReviewItemsCompanion copyWith({
    Value<String>? digest,
    Value<String>? payload,
    Value<int>? rowid,
  }) {
    return SyncReviewItemsCompanion(
      digest: digest ?? this.digest,
      payload: payload ?? this.payload,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (digest.present) {
      map['digest'] = Variable<String>(digest.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncReviewItemsCompanion(')
          ..write('digest: $digest, ')
          ..write('payload: $payload, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StandardRecordsTable extends StandardRecords
    with TableInfo<$StandardRecordsTable, StandardRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StandardRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tokenMeta = const VerificationMeta('token');
  @override
  late final GeneratedColumn<String> token = GeneratedColumn<String>(
    'token',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerMeta = const VerificationMeta('owner');
  @override
  late final GeneratedColumn<String> owner = GeneratedColumn<String>(
    'owner',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _paiseMeta = const VerificationMeta('paise');
  @override
  late final GeneratedColumn<int> paise = GeneratedColumn<int>(
    'paise',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('active'),
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    kind,
    token,
    owner,
    at,
    paise,
    status,
    payload,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'standard_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<StandardRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('token')) {
      context.handle(
        _tokenMeta,
        token.isAcceptableOrUnknown(data['token']!, _tokenMeta),
      );
    } else if (isInserting) {
      context.missing(_tokenMeta);
    }
    if (data.containsKey('owner')) {
      context.handle(
        _ownerMeta,
        owner.isAcceptableOrUnknown(data['owner']!, _ownerMeta),
      );
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('paise')) {
      context.handle(
        _paiseMeta,
        paise.isAcceptableOrUnknown(data['paise']!, _paiseMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {kind, token};
  @override
  StandardRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StandardRow(
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      token: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}token'],
      )!,
      owner: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
      paise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}paise'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
    );
  }

  @override
  $StandardRecordsTable createAlias(String alias) {
    return $StandardRecordsTable(attachedDatabase, alias);
  }
}

class StandardRow extends DataClass implements Insertable<StandardRow> {
  final String kind;
  final String token;
  final String owner;
  final DateTime at;
  final int? paise;
  final String status;
  final String payload;
  const StandardRow({
    required this.kind,
    required this.token,
    required this.owner,
    required this.at,
    this.paise,
    required this.status,
    required this.payload,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['kind'] = Variable<String>(kind);
    map['token'] = Variable<String>(token);
    map['owner'] = Variable<String>(owner);
    map['at'] = Variable<DateTime>(at);
    if (!nullToAbsent || paise != null) {
      map['paise'] = Variable<int>(paise);
    }
    map['status'] = Variable<String>(status);
    map['payload'] = Variable<String>(payload);
    return map;
  }

  StandardRecordsCompanion toCompanion(bool nullToAbsent) {
    return StandardRecordsCompanion(
      kind: Value(kind),
      token: Value(token),
      owner: Value(owner),
      at: Value(at),
      paise: paise == null && nullToAbsent
          ? const Value.absent()
          : Value(paise),
      status: Value(status),
      payload: Value(payload),
    );
  }

  factory StandardRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StandardRow(
      kind: serializer.fromJson<String>(json['kind']),
      token: serializer.fromJson<String>(json['token']),
      owner: serializer.fromJson<String>(json['owner']),
      at: serializer.fromJson<DateTime>(json['at']),
      paise: serializer.fromJson<int?>(json['paise']),
      status: serializer.fromJson<String>(json['status']),
      payload: serializer.fromJson<String>(json['payload']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'kind': serializer.toJson<String>(kind),
      'token': serializer.toJson<String>(token),
      'owner': serializer.toJson<String>(owner),
      'at': serializer.toJson<DateTime>(at),
      'paise': serializer.toJson<int?>(paise),
      'status': serializer.toJson<String>(status),
      'payload': serializer.toJson<String>(payload),
    };
  }

  StandardRow copyWith({
    String? kind,
    String? token,
    String? owner,
    DateTime? at,
    Value<int?> paise = const Value.absent(),
    String? status,
    String? payload,
  }) => StandardRow(
    kind: kind ?? this.kind,
    token: token ?? this.token,
    owner: owner ?? this.owner,
    at: at ?? this.at,
    paise: paise.present ? paise.value : this.paise,
    status: status ?? this.status,
    payload: payload ?? this.payload,
  );
  StandardRow copyWithCompanion(StandardRecordsCompanion data) {
    return StandardRow(
      kind: data.kind.present ? data.kind.value : this.kind,
      token: data.token.present ? data.token.value : this.token,
      owner: data.owner.present ? data.owner.value : this.owner,
      at: data.at.present ? data.at.value : this.at,
      paise: data.paise.present ? data.paise.value : this.paise,
      status: data.status.present ? data.status.value : this.status,
      payload: data.payload.present ? data.payload.value : this.payload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StandardRow(')
          ..write('kind: $kind, ')
          ..write('token: $token, ')
          ..write('owner: $owner, ')
          ..write('at: $at, ')
          ..write('paise: $paise, ')
          ..write('status: $status, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(kind, token, owner, at, paise, status, payload);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StandardRow &&
          other.kind == this.kind &&
          other.token == this.token &&
          other.owner == this.owner &&
          other.at == this.at &&
          other.paise == this.paise &&
          other.status == this.status &&
          other.payload == this.payload);
}

class StandardRecordsCompanion extends UpdateCompanion<StandardRow> {
  final Value<String> kind;
  final Value<String> token;
  final Value<String> owner;
  final Value<DateTime> at;
  final Value<int?> paise;
  final Value<String> status;
  final Value<String> payload;
  final Value<int> rowid;
  const StandardRecordsCompanion({
    this.kind = const Value.absent(),
    this.token = const Value.absent(),
    this.owner = const Value.absent(),
    this.at = const Value.absent(),
    this.paise = const Value.absent(),
    this.status = const Value.absent(),
    this.payload = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StandardRecordsCompanion.insert({
    required String kind,
    required String token,
    this.owner = const Value.absent(),
    required DateTime at,
    this.paise = const Value.absent(),
    this.status = const Value.absent(),
    this.payload = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : kind = Value(kind),
       token = Value(token),
       at = Value(at);
  static Insertable<StandardRow> custom({
    Expression<String>? kind,
    Expression<String>? token,
    Expression<String>? owner,
    Expression<DateTime>? at,
    Expression<int>? paise,
    Expression<String>? status,
    Expression<String>? payload,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (kind != null) 'kind': kind,
      if (token != null) 'token': token,
      if (owner != null) 'owner': owner,
      if (at != null) 'at': at,
      if (paise != null) 'paise': paise,
      if (status != null) 'status': status,
      if (payload != null) 'payload': payload,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StandardRecordsCompanion copyWith({
    Value<String>? kind,
    Value<String>? token,
    Value<String>? owner,
    Value<DateTime>? at,
    Value<int?>? paise,
    Value<String>? status,
    Value<String>? payload,
    Value<int>? rowid,
  }) {
    return StandardRecordsCompanion(
      kind: kind ?? this.kind,
      token: token ?? this.token,
      owner: owner ?? this.owner,
      at: at ?? this.at,
      paise: paise ?? this.paise,
      status: status ?? this.status,
      payload: payload ?? this.payload,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (token.present) {
      map['token'] = Variable<String>(token.value);
    }
    if (owner.present) {
      map['owner'] = Variable<String>(owner.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (paise.present) {
      map['paise'] = Variable<int>(paise.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StandardRecordsCompanion(')
          ..write('kind: $kind, ')
          ..write('token: $token, ')
          ..write('owner: $owner, ')
          ..write('at: $at, ')
          ..write('paise: $paise, ')
          ..write('status: $status, ')
          ..write('payload: $payload, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $BankAccountsTable bankAccounts = $BankAccountsTable(this);
  late final $CreditCardsTable creditCards = $CreditCardsTable(this);
  late final $BankTransactionsTable bankTransactions = $BankTransactionsTable(
    this,
  );
  late final $LoansTable loans = $LoansTable(this);
  late final $PaymentHistoryTable paymentHistory = $PaymentHistoryTable(this);
  late final $StatementsTable statements = $StatementsTable(this);
  late final $StatementTransactionsTable statementTransactions =
      $StatementTransactionsTable(this);
  late final $CardTransactionsTable cardTransactions = $CardTransactionsTable(
    this,
  );
  late final $SmsSyncCheckpointsTable smsSyncCheckpoints =
      $SmsSyncCheckpointsTable(this);
  late final $ProcessedSmsKeysTable processedSmsKeys = $ProcessedSmsKeysTable(
    this,
  );
  late final $ProcessedImapUidsTable processedImapUids =
      $ProcessedImapUidsTable(this);
  late final $CardBillingCyclesTable cardBillingCycles =
      $CardBillingCyclesTable(this);
  late final $SyncReviewItemsTable syncReviewItems = $SyncReviewItemsTable(
    this,
  );
  late final $StandardRecordsTable standardRecords = $StandardRecordsTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    bankAccounts,
    creditCards,
    bankTransactions,
    loans,
    paymentHistory,
    statements,
    statementTransactions,
    cardTransactions,
    smsSyncCheckpoints,
    processedSmsKeys,
    processedImapUids,
    cardBillingCycles,
    syncReviewItems,
    standardRecords,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'bank_accounts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('credit_cards', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'bank_accounts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('bank_transactions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'bank_accounts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('loans', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'bank_transactions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('payment_history', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'credit_cards',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('statements', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'statements',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('statement_transactions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'credit_cards',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('statement_transactions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'credit_cards',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('card_transactions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'statements',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('card_transactions', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'credit_cards',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('processed_sms_keys', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'credit_cards',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('card_billing_cycles', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$BankAccountsTableCreateCompanionBuilder =
    BankAccountsCompanion Function({
      Value<bool?> balanceKnown,
      Value<int> id,
      required String bankName,
      required String accountNickname,
      Value<String> accountType,
      required String last4,
      Value<double> currentBalance,
      Value<DateTime> balanceUpdatedAt,
      Value<String> lastBalanceSource,
      Value<String> skinId,
      Value<DateTime> updatedAt,
    });
typedef $$BankAccountsTableUpdateCompanionBuilder =
    BankAccountsCompanion Function({
      Value<bool?> balanceKnown,
      Value<int> id,
      Value<String> bankName,
      Value<String> accountNickname,
      Value<String> accountType,
      Value<String> last4,
      Value<double> currentBalance,
      Value<DateTime> balanceUpdatedAt,
      Value<String> lastBalanceSource,
      Value<String> skinId,
      Value<DateTime> updatedAt,
    });

final class $$BankAccountsTableReferences
    extends
        BaseReferences<_$AppDatabase, $BankAccountsTable, BankAccountEntry> {
  $$BankAccountsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$CreditCardsTable, List<CreditCardEntry>>
  _creditCardsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.creditCards,
    aliasName: 'bank_accounts__id__credit_cards__funding_bank_id',
  );

  $$CreditCardsTableProcessedTableManager get creditCardsRefs {
    final manager = $$CreditCardsTableTableManager(
      $_db,
      $_db.creditCards,
    ).filter((f) => f.fundingBankId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_creditCardsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$BankTransactionsTable, List<BankTransactionEntry>>
  _bankTransactionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.bankTransactions,
    aliasName: 'bank_accounts__id__bank_transactions__account_id',
  );

  $$BankTransactionsTableProcessedTableManager get bankTransactionsRefs {
    final manager = $$BankTransactionsTableTableManager(
      $_db,
      $_db.bankTransactions,
    ).filter((f) => f.accountId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _bankTransactionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LoansTable, List<LoanEntry>> _loansRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.loans,
    aliasName: 'bank_accounts__id__loans__linked_bank_account_id',
  );

  $$LoansTableProcessedTableManager get loansRefs {
    final manager = $$LoansTableTableManager($_db, $_db.loans).filter(
      (f) => f.linkedBankAccountId.id.sqlEquals($_itemColumn<int>('id')!),
    );

    final cache = $_typedResult.readTableOrNull(_loansRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$BankAccountsTableFilterComposer
    extends Composer<_$AppDatabase, $BankAccountsTable> {
  $$BankAccountsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<bool> get balanceKnown => $composableBuilder(
    column: $table.balanceKnown,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bankName => $composableBuilder(
    column: $table.bankName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountNickname => $composableBuilder(
    column: $table.accountNickname,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountType => $composableBuilder(
    column: $table.accountType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get last4 => $composableBuilder(
    column: $table.last4,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<double, double, int> get currentBalance =>
      $composableBuilder(
        column: $table.currentBalance,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get balanceUpdatedAt => $composableBuilder(
    column: $table.balanceUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastBalanceSource => $composableBuilder(
    column: $table.lastBalanceSource,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get skinId => $composableBuilder(
    column: $table.skinId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> creditCardsRefs(
    Expression<bool> Function($$CreditCardsTableFilterComposer f) f,
  ) {
    final $$CreditCardsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.fundingBankId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableFilterComposer(
            $db: $db,
            $table: $db.creditCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> bankTransactionsRefs(
    Expression<bool> Function($$BankTransactionsTableFilterComposer f) f,
  ) {
    final $$BankTransactionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bankTransactions,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BankTransactionsTableFilterComposer(
            $db: $db,
            $table: $db.bankTransactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> loansRefs(
    Expression<bool> Function($$LoansTableFilterComposer f) f,
  ) {
    final $$LoansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.loans,
      getReferencedColumn: (t) => t.linkedBankAccountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoansTableFilterComposer(
            $db: $db,
            $table: $db.loans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BankAccountsTableOrderingComposer
    extends Composer<_$AppDatabase, $BankAccountsTable> {
  $$BankAccountsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<bool> get balanceKnown => $composableBuilder(
    column: $table.balanceKnown,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bankName => $composableBuilder(
    column: $table.bankName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountNickname => $composableBuilder(
    column: $table.accountNickname,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountType => $composableBuilder(
    column: $table.accountType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get last4 => $composableBuilder(
    column: $table.last4,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currentBalance => $composableBuilder(
    column: $table.currentBalance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get balanceUpdatedAt => $composableBuilder(
    column: $table.balanceUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastBalanceSource => $composableBuilder(
    column: $table.lastBalanceSource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get skinId => $composableBuilder(
    column: $table.skinId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BankAccountsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BankAccountsTable> {
  $$BankAccountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<bool> get balanceKnown => $composableBuilder(
    column: $table.balanceKnown,
    builder: (column) => column,
  );

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get bankName =>
      $composableBuilder(column: $table.bankName, builder: (column) => column);

  GeneratedColumn<String> get accountNickname => $composableBuilder(
    column: $table.accountNickname,
    builder: (column) => column,
  );

  GeneratedColumn<String> get accountType => $composableBuilder(
    column: $table.accountType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get last4 =>
      $composableBuilder(column: $table.last4, builder: (column) => column);

  GeneratedColumnWithTypeConverter<double, int> get currentBalance =>
      $composableBuilder(
        column: $table.currentBalance,
        builder: (column) => column,
      );

  GeneratedColumn<DateTime> get balanceUpdatedAt => $composableBuilder(
    column: $table.balanceUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastBalanceSource => $composableBuilder(
    column: $table.lastBalanceSource,
    builder: (column) => column,
  );

  GeneratedColumn<String> get skinId =>
      $composableBuilder(column: $table.skinId, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> creditCardsRefs<T extends Object>(
    Expression<T> Function($$CreditCardsTableAnnotationComposer a) f,
  ) {
    final $$CreditCardsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.fundingBankId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableAnnotationComposer(
            $db: $db,
            $table: $db.creditCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> bankTransactionsRefs<T extends Object>(
    Expression<T> Function($$BankTransactionsTableAnnotationComposer a) f,
  ) {
    final $$BankTransactionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bankTransactions,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BankTransactionsTableAnnotationComposer(
            $db: $db,
            $table: $db.bankTransactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> loansRefs<T extends Object>(
    Expression<T> Function($$LoansTableAnnotationComposer a) f,
  ) {
    final $$LoansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.loans,
      getReferencedColumn: (t) => t.linkedBankAccountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoansTableAnnotationComposer(
            $db: $db,
            $table: $db.loans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BankAccountsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BankAccountsTable,
          BankAccountEntry,
          $$BankAccountsTableFilterComposer,
          $$BankAccountsTableOrderingComposer,
          $$BankAccountsTableAnnotationComposer,
          $$BankAccountsTableCreateCompanionBuilder,
          $$BankAccountsTableUpdateCompanionBuilder,
          (BankAccountEntry, $$BankAccountsTableReferences),
          BankAccountEntry,
          PrefetchHooks Function({
            bool creditCardsRefs,
            bool bankTransactionsRefs,
            bool loansRefs,
          })
        > {
  $$BankAccountsTableTableManager(_$AppDatabase db, $BankAccountsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BankAccountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BankAccountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BankAccountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<bool?> balanceKnown = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<String> bankName = const Value.absent(),
                Value<String> accountNickname = const Value.absent(),
                Value<String> accountType = const Value.absent(),
                Value<String> last4 = const Value.absent(),
                Value<double> currentBalance = const Value.absent(),
                Value<DateTime> balanceUpdatedAt = const Value.absent(),
                Value<String> lastBalanceSource = const Value.absent(),
                Value<String> skinId = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => BankAccountsCompanion(
                balanceKnown: balanceKnown,
                id: id,
                bankName: bankName,
                accountNickname: accountNickname,
                accountType: accountType,
                last4: last4,
                currentBalance: currentBalance,
                balanceUpdatedAt: balanceUpdatedAt,
                lastBalanceSource: lastBalanceSource,
                skinId: skinId,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<bool?> balanceKnown = const Value.absent(),
                Value<int> id = const Value.absent(),
                required String bankName,
                required String accountNickname,
                Value<String> accountType = const Value.absent(),
                required String last4,
                Value<double> currentBalance = const Value.absent(),
                Value<DateTime> balanceUpdatedAt = const Value.absent(),
                Value<String> lastBalanceSource = const Value.absent(),
                Value<String> skinId = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => BankAccountsCompanion.insert(
                balanceKnown: balanceKnown,
                id: id,
                bankName: bankName,
                accountNickname: accountNickname,
                accountType: accountType,
                last4: last4,
                currentBalance: currentBalance,
                balanceUpdatedAt: balanceUpdatedAt,
                lastBalanceSource: lastBalanceSource,
                skinId: skinId,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BankAccountsTable, BankAccountEntry>(table),
                  $$BankAccountsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                creditCardsRefs = false,
                bankTransactionsRefs = false,
                loansRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (creditCardsRefs) db.creditCards,
                    if (bankTransactionsRefs) db.bankTransactions,
                    if (loansRefs) db.loans,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (creditCardsRefs)
                        await $_getPrefetchedDataByColumns<
                          BankAccountEntry,
                          $BankAccountsTable,
                          CreditCardEntry,
                          $CreditCardsTable
                        >(
                          currentTable: table,
                          referencedTable: $$BankAccountsTableReferences
                              ._creditCardsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BankAccountsTableReferences(
                                db,
                                table,
                                p0,
                              ).creditCardsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'funding_bank_id',
                          typedResults: items,
                        ),
                      if (bankTransactionsRefs)
                        await $_getPrefetchedDataByColumns<
                          BankAccountEntry,
                          $BankAccountsTable,
                          BankTransactionEntry,
                          $BankTransactionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$BankAccountsTableReferences
                              ._bankTransactionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BankAccountsTableReferences(
                                db,
                                table,
                                p0,
                              ).bankTransactionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'account_id',
                          typedResults: items,
                        ),
                      if (loansRefs)
                        await $_getPrefetchedDataByColumns<
                          BankAccountEntry,
                          $BankAccountsTable,
                          LoanEntry,
                          $LoansTable
                        >(
                          currentTable: table,
                          referencedTable: $$BankAccountsTableReferences
                              ._loansRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BankAccountsTableReferences(
                                db,
                                table,
                                p0,
                              ).loansRefs,
                          currentColumn: 'id',
                          referencedColumn: 'linked_bank_account_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$BankAccountsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BankAccountsTable,
      BankAccountEntry,
      $$BankAccountsTableFilterComposer,
      $$BankAccountsTableOrderingComposer,
      $$BankAccountsTableAnnotationComposer,
      $$BankAccountsTableCreateCompanionBuilder,
      $$BankAccountsTableUpdateCompanionBuilder,
      (BankAccountEntry, $$BankAccountsTableReferences),
      BankAccountEntry,
      PrefetchHooks Function({
        bool creditCardsRefs,
        bool bankTransactionsRefs,
        bool loansRefs,
      })
    >;
typedef $$CreditCardsTableCreateCompanionBuilder =
    CreditCardsCompanion Function({
      Value<int?> fundingBankId,
      Value<int> id,
      required String bankName,
      required String cardName,
      Value<String> network,
      required String last4,
      Value<double> creditLimit,
      Value<double?> availableLimit,
      Value<double?> cashLimit,
      Value<DateTime?> limitUpdatedAt,
      required int statementDay,
      required int dueDay,
      Value<double> totalDue,
      Value<double> minDue,
      Value<double> paidAmount,
      Value<bool> isPaidThisCycle,
      Value<String> skinId,
      Value<int> sortOrder,
      Value<String?> pdfPassword,
      Value<String?> billPayVpa,
      Value<String?> preferredUpiPackage,
      Value<DateTime?> activeStatementDate,
      Value<DateTime?> activeDueDate,
      Value<String> billSource,
      Value<DateTime?> lastPaidCycleDate,
      Value<DateTime?> manualBillAnchorAt,
      Value<DateTime> createdAt,
    });
typedef $$CreditCardsTableUpdateCompanionBuilder =
    CreditCardsCompanion Function({
      Value<int?> fundingBankId,
      Value<int> id,
      Value<String> bankName,
      Value<String> cardName,
      Value<String> network,
      Value<String> last4,
      Value<double> creditLimit,
      Value<double?> availableLimit,
      Value<double?> cashLimit,
      Value<DateTime?> limitUpdatedAt,
      Value<int> statementDay,
      Value<int> dueDay,
      Value<double> totalDue,
      Value<double> minDue,
      Value<double> paidAmount,
      Value<bool> isPaidThisCycle,
      Value<String> skinId,
      Value<int> sortOrder,
      Value<String?> pdfPassword,
      Value<String?> billPayVpa,
      Value<String?> preferredUpiPackage,
      Value<DateTime?> activeStatementDate,
      Value<DateTime?> activeDueDate,
      Value<String> billSource,
      Value<DateTime?> lastPaidCycleDate,
      Value<DateTime?> manualBillAnchorAt,
      Value<DateTime> createdAt,
    });

final class $$CreditCardsTableReferences
    extends BaseReferences<_$AppDatabase, $CreditCardsTable, CreditCardEntry> {
  $$CreditCardsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BankAccountsTable _fundingBankIdTable(_$AppDatabase db) => db
      .bankAccounts
      .createAlias('credit_cards__funding_bank_id__bank_accounts__id');

  $$BankAccountsTableProcessedTableManager? get fundingBankId {
    final $_column = $_itemColumn<int>('funding_bank_id');
    if ($_column == null) return null;
    final manager = $$BankAccountsTableTableManager(
      $_db,
      $_db.bankAccounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_fundingBankIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$StatementsTable, List<StatementEntry>>
  _statementsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.statements,
    aliasName: 'credit_cards__id__statements__card_id',
  );

  $$StatementsTableProcessedTableManager get statementsRefs {
    final manager = $$StatementsTableTableManager(
      $_db,
      $_db.statements,
    ).filter((f) => f.cardId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_statementsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $StatementTransactionsTable,
    List<StatementTransactionEntry>
  >
  _statementTransactionsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.statementTransactions,
        aliasName: 'credit_cards__id__statement_transactions__card_id',
      );

  $$StatementTransactionsTableProcessedTableManager
  get statementTransactionsRefs {
    final manager = $$StatementTransactionsTableTableManager(
      $_db,
      $_db.statementTransactions,
    ).filter((f) => f.cardId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _statementTransactionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CardTransactionsTable, List<CardTransactionEntry>>
  _cardTransactionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.cardTransactions,
    aliasName: 'credit_cards__id__card_transactions__card_id',
  );

  $$CardTransactionsTableProcessedTableManager get cardTransactionsRefs {
    final manager = $$CardTransactionsTableTableManager(
      $_db,
      $_db.cardTransactions,
    ).filter((f) => f.cardId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _cardTransactionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ProcessedSmsKeysTable, List<ProcessedSmsKeyEntry>>
  _processedSmsKeysRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.processedSmsKeys,
    aliasName: 'credit_cards__id__processed_sms_keys__card_id',
  );

  $$ProcessedSmsKeysTableProcessedTableManager get processedSmsKeysRefs {
    final manager = $$ProcessedSmsKeysTableTableManager(
      $_db,
      $_db.processedSmsKeys,
    ).filter((f) => f.cardId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _processedSmsKeysRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CardBillingCyclesTable, List<BillingEntry>>
  _cardBillingCyclesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.cardBillingCycles,
        aliasName: 'credit_cards__id__card_billing_cycles__card_id',
      );

  $$CardBillingCyclesTableProcessedTableManager get cardBillingCyclesRefs {
    final manager = $$CardBillingCyclesTableTableManager(
      $_db,
      $_db.cardBillingCycles,
    ).filter((f) => f.cardId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _cardBillingCyclesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CreditCardsTableFilterComposer
    extends Composer<_$AppDatabase, $CreditCardsTable> {
  $$CreditCardsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bankName => $composableBuilder(
    column: $table.bankName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cardName => $composableBuilder(
    column: $table.cardName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get network => $composableBuilder(
    column: $table.network,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get last4 => $composableBuilder(
    column: $table.last4,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<double, double, int> get creditLimit =>
      $composableBuilder(
        column: $table.creditLimit,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<double?, double, int> get availableLimit =>
      $composableBuilder(
        column: $table.availableLimit,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<double?, double, int> get cashLimit =>
      $composableBuilder(
        column: $table.cashLimit,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get limitUpdatedAt => $composableBuilder(
    column: $table.limitUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get statementDay => $composableBuilder(
    column: $table.statementDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dueDay => $composableBuilder(
    column: $table.dueDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<double, double, int> get totalDue =>
      $composableBuilder(
        column: $table.totalDue,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<double, double, int> get minDue =>
      $composableBuilder(
        column: $table.minDue,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<double, double, int> get paidAmount =>
      $composableBuilder(
        column: $table.paidAmount,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<bool> get isPaidThisCycle => $composableBuilder(
    column: $table.isPaidThisCycle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get skinId => $composableBuilder(
    column: $table.skinId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pdfPassword => $composableBuilder(
    column: $table.pdfPassword,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get billPayVpa => $composableBuilder(
    column: $table.billPayVpa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get preferredUpiPackage => $composableBuilder(
    column: $table.preferredUpiPackage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get activeStatementDate => $composableBuilder(
    column: $table.activeStatementDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get activeDueDate => $composableBuilder(
    column: $table.activeDueDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get billSource => $composableBuilder(
    column: $table.billSource,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastPaidCycleDate => $composableBuilder(
    column: $table.lastPaidCycleDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get manualBillAnchorAt => $composableBuilder(
    column: $table.manualBillAnchorAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$BankAccountsTableFilterComposer get fundingBankId {
    final $$BankAccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fundingBankId,
      referencedTable: $db.bankAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BankAccountsTableFilterComposer(
            $db: $db,
            $table: $db.bankAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> statementsRefs(
    Expression<bool> Function($$StatementsTableFilterComposer f) f,
  ) {
    final $$StatementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.statements,
      getReferencedColumn: (t) => t.cardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StatementsTableFilterComposer(
            $db: $db,
            $table: $db.statements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> statementTransactionsRefs(
    Expression<bool> Function($$StatementTransactionsTableFilterComposer f) f,
  ) {
    final $$StatementTransactionsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.statementTransactions,
          getReferencedColumn: (t) => t.cardId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$StatementTransactionsTableFilterComposer(
                $db: $db,
                $table: $db.statementTransactions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> cardTransactionsRefs(
    Expression<bool> Function($$CardTransactionsTableFilterComposer f) f,
  ) {
    final $$CardTransactionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cardTransactions,
      getReferencedColumn: (t) => t.cardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardTransactionsTableFilterComposer(
            $db: $db,
            $table: $db.cardTransactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> processedSmsKeysRefs(
    Expression<bool> Function($$ProcessedSmsKeysTableFilterComposer f) f,
  ) {
    final $$ProcessedSmsKeysTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.processedSmsKeys,
      getReferencedColumn: (t) => t.cardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProcessedSmsKeysTableFilterComposer(
            $db: $db,
            $table: $db.processedSmsKeys,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> cardBillingCyclesRefs(
    Expression<bool> Function($$CardBillingCyclesTableFilterComposer f) f,
  ) {
    final $$CardBillingCyclesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cardBillingCycles,
      getReferencedColumn: (t) => t.cardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardBillingCyclesTableFilterComposer(
            $db: $db,
            $table: $db.cardBillingCycles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CreditCardsTableOrderingComposer
    extends Composer<_$AppDatabase, $CreditCardsTable> {
  $$CreditCardsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bankName => $composableBuilder(
    column: $table.bankName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cardName => $composableBuilder(
    column: $table.cardName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get network => $composableBuilder(
    column: $table.network,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get last4 => $composableBuilder(
    column: $table.last4,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get creditLimit => $composableBuilder(
    column: $table.creditLimit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get availableLimit => $composableBuilder(
    column: $table.availableLimit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cashLimit => $composableBuilder(
    column: $table.cashLimit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get limitUpdatedAt => $composableBuilder(
    column: $table.limitUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get statementDay => $composableBuilder(
    column: $table.statementDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dueDay => $composableBuilder(
    column: $table.dueDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalDue => $composableBuilder(
    column: $table.totalDue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minDue => $composableBuilder(
    column: $table.minDue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get paidAmount => $composableBuilder(
    column: $table.paidAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPaidThisCycle => $composableBuilder(
    column: $table.isPaidThisCycle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get skinId => $composableBuilder(
    column: $table.skinId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pdfPassword => $composableBuilder(
    column: $table.pdfPassword,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get billPayVpa => $composableBuilder(
    column: $table.billPayVpa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get preferredUpiPackage => $composableBuilder(
    column: $table.preferredUpiPackage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get activeStatementDate => $composableBuilder(
    column: $table.activeStatementDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get activeDueDate => $composableBuilder(
    column: $table.activeDueDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get billSource => $composableBuilder(
    column: $table.billSource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastPaidCycleDate => $composableBuilder(
    column: $table.lastPaidCycleDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get manualBillAnchorAt => $composableBuilder(
    column: $table.manualBillAnchorAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$BankAccountsTableOrderingComposer get fundingBankId {
    final $$BankAccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fundingBankId,
      referencedTable: $db.bankAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BankAccountsTableOrderingComposer(
            $db: $db,
            $table: $db.bankAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CreditCardsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CreditCardsTable> {
  $$CreditCardsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get bankName =>
      $composableBuilder(column: $table.bankName, builder: (column) => column);

  GeneratedColumn<String> get cardName =>
      $composableBuilder(column: $table.cardName, builder: (column) => column);

  GeneratedColumn<String> get network =>
      $composableBuilder(column: $table.network, builder: (column) => column);

  GeneratedColumn<String> get last4 =>
      $composableBuilder(column: $table.last4, builder: (column) => column);

  GeneratedColumnWithTypeConverter<double, int> get creditLimit =>
      $composableBuilder(
        column: $table.creditLimit,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<double?, int> get availableLimit =>
      $composableBuilder(
        column: $table.availableLimit,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<double?, int> get cashLimit =>
      $composableBuilder(column: $table.cashLimit, builder: (column) => column);

  GeneratedColumn<DateTime> get limitUpdatedAt => $composableBuilder(
    column: $table.limitUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get statementDay => $composableBuilder(
    column: $table.statementDay,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dueDay =>
      $composableBuilder(column: $table.dueDay, builder: (column) => column);

  GeneratedColumnWithTypeConverter<double, int> get totalDue =>
      $composableBuilder(column: $table.totalDue, builder: (column) => column);

  GeneratedColumnWithTypeConverter<double, int> get minDue =>
      $composableBuilder(column: $table.minDue, builder: (column) => column);

  GeneratedColumnWithTypeConverter<double, int> get paidAmount =>
      $composableBuilder(
        column: $table.paidAmount,
        builder: (column) => column,
      );

  GeneratedColumn<bool> get isPaidThisCycle => $composableBuilder(
    column: $table.isPaidThisCycle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get skinId =>
      $composableBuilder(column: $table.skinId, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<String> get pdfPassword => $composableBuilder(
    column: $table.pdfPassword,
    builder: (column) => column,
  );

  GeneratedColumn<String> get billPayVpa => $composableBuilder(
    column: $table.billPayVpa,
    builder: (column) => column,
  );

  GeneratedColumn<String> get preferredUpiPackage => $composableBuilder(
    column: $table.preferredUpiPackage,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get activeStatementDate => $composableBuilder(
    column: $table.activeStatementDate,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get activeDueDate => $composableBuilder(
    column: $table.activeDueDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get billSource => $composableBuilder(
    column: $table.billSource,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastPaidCycleDate => $composableBuilder(
    column: $table.lastPaidCycleDate,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get manualBillAnchorAt => $composableBuilder(
    column: $table.manualBillAnchorAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$BankAccountsTableAnnotationComposer get fundingBankId {
    final $$BankAccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fundingBankId,
      referencedTable: $db.bankAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BankAccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.bankAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> statementsRefs<T extends Object>(
    Expression<T> Function($$StatementsTableAnnotationComposer a) f,
  ) {
    final $$StatementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.statements,
      getReferencedColumn: (t) => t.cardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StatementsTableAnnotationComposer(
            $db: $db,
            $table: $db.statements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> statementTransactionsRefs<T extends Object>(
    Expression<T> Function($$StatementTransactionsTableAnnotationComposer a) f,
  ) {
    final $$StatementTransactionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.statementTransactions,
          getReferencedColumn: (t) => t.cardId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$StatementTransactionsTableAnnotationComposer(
                $db: $db,
                $table: $db.statementTransactions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> cardTransactionsRefs<T extends Object>(
    Expression<T> Function($$CardTransactionsTableAnnotationComposer a) f,
  ) {
    final $$CardTransactionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cardTransactions,
      getReferencedColumn: (t) => t.cardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardTransactionsTableAnnotationComposer(
            $db: $db,
            $table: $db.cardTransactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> processedSmsKeysRefs<T extends Object>(
    Expression<T> Function($$ProcessedSmsKeysTableAnnotationComposer a) f,
  ) {
    final $$ProcessedSmsKeysTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.processedSmsKeys,
      getReferencedColumn: (t) => t.cardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProcessedSmsKeysTableAnnotationComposer(
            $db: $db,
            $table: $db.processedSmsKeys,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> cardBillingCyclesRefs<T extends Object>(
    Expression<T> Function($$CardBillingCyclesTableAnnotationComposer a) f,
  ) {
    final $$CardBillingCyclesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.cardBillingCycles,
          getReferencedColumn: (t) => t.cardId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CardBillingCyclesTableAnnotationComposer(
                $db: $db,
                $table: $db.cardBillingCycles,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$CreditCardsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CreditCardsTable,
          CreditCardEntry,
          $$CreditCardsTableFilterComposer,
          $$CreditCardsTableOrderingComposer,
          $$CreditCardsTableAnnotationComposer,
          $$CreditCardsTableCreateCompanionBuilder,
          $$CreditCardsTableUpdateCompanionBuilder,
          (CreditCardEntry, $$CreditCardsTableReferences),
          CreditCardEntry,
          PrefetchHooks Function({
            bool fundingBankId,
            bool statementsRefs,
            bool statementTransactionsRefs,
            bool cardTransactionsRefs,
            bool processedSmsKeysRefs,
            bool cardBillingCyclesRefs,
          })
        > {
  $$CreditCardsTableTableManager(_$AppDatabase db, $CreditCardsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CreditCardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CreditCardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CreditCardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int?> fundingBankId = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<String> bankName = const Value.absent(),
                Value<String> cardName = const Value.absent(),
                Value<String> network = const Value.absent(),
                Value<String> last4 = const Value.absent(),
                Value<double> creditLimit = const Value.absent(),
                Value<double?> availableLimit = const Value.absent(),
                Value<double?> cashLimit = const Value.absent(),
                Value<DateTime?> limitUpdatedAt = const Value.absent(),
                Value<int> statementDay = const Value.absent(),
                Value<int> dueDay = const Value.absent(),
                Value<double> totalDue = const Value.absent(),
                Value<double> minDue = const Value.absent(),
                Value<double> paidAmount = const Value.absent(),
                Value<bool> isPaidThisCycle = const Value.absent(),
                Value<String> skinId = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String?> pdfPassword = const Value.absent(),
                Value<String?> billPayVpa = const Value.absent(),
                Value<String?> preferredUpiPackage = const Value.absent(),
                Value<DateTime?> activeStatementDate = const Value.absent(),
                Value<DateTime?> activeDueDate = const Value.absent(),
                Value<String> billSource = const Value.absent(),
                Value<DateTime?> lastPaidCycleDate = const Value.absent(),
                Value<DateTime?> manualBillAnchorAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => CreditCardsCompanion(
                fundingBankId: fundingBankId,
                id: id,
                bankName: bankName,
                cardName: cardName,
                network: network,
                last4: last4,
                creditLimit: creditLimit,
                availableLimit: availableLimit,
                cashLimit: cashLimit,
                limitUpdatedAt: limitUpdatedAt,
                statementDay: statementDay,
                dueDay: dueDay,
                totalDue: totalDue,
                minDue: minDue,
                paidAmount: paidAmount,
                isPaidThisCycle: isPaidThisCycle,
                skinId: skinId,
                sortOrder: sortOrder,
                pdfPassword: pdfPassword,
                billPayVpa: billPayVpa,
                preferredUpiPackage: preferredUpiPackage,
                activeStatementDate: activeStatementDate,
                activeDueDate: activeDueDate,
                billSource: billSource,
                lastPaidCycleDate: lastPaidCycleDate,
                manualBillAnchorAt: manualBillAnchorAt,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int?> fundingBankId = const Value.absent(),
                Value<int> id = const Value.absent(),
                required String bankName,
                required String cardName,
                Value<String> network = const Value.absent(),
                required String last4,
                Value<double> creditLimit = const Value.absent(),
                Value<double?> availableLimit = const Value.absent(),
                Value<double?> cashLimit = const Value.absent(),
                Value<DateTime?> limitUpdatedAt = const Value.absent(),
                required int statementDay,
                required int dueDay,
                Value<double> totalDue = const Value.absent(),
                Value<double> minDue = const Value.absent(),
                Value<double> paidAmount = const Value.absent(),
                Value<bool> isPaidThisCycle = const Value.absent(),
                Value<String> skinId = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String?> pdfPassword = const Value.absent(),
                Value<String?> billPayVpa = const Value.absent(),
                Value<String?> preferredUpiPackage = const Value.absent(),
                Value<DateTime?> activeStatementDate = const Value.absent(),
                Value<DateTime?> activeDueDate = const Value.absent(),
                Value<String> billSource = const Value.absent(),
                Value<DateTime?> lastPaidCycleDate = const Value.absent(),
                Value<DateTime?> manualBillAnchorAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => CreditCardsCompanion.insert(
                fundingBankId: fundingBankId,
                id: id,
                bankName: bankName,
                cardName: cardName,
                network: network,
                last4: last4,
                creditLimit: creditLimit,
                availableLimit: availableLimit,
                cashLimit: cashLimit,
                limitUpdatedAt: limitUpdatedAt,
                statementDay: statementDay,
                dueDay: dueDay,
                totalDue: totalDue,
                minDue: minDue,
                paidAmount: paidAmount,
                isPaidThisCycle: isPaidThisCycle,
                skinId: skinId,
                sortOrder: sortOrder,
                pdfPassword: pdfPassword,
                billPayVpa: billPayVpa,
                preferredUpiPackage: preferredUpiPackage,
                activeStatementDate: activeStatementDate,
                activeDueDate: activeDueDate,
                billSource: billSource,
                lastPaidCycleDate: lastPaidCycleDate,
                manualBillAnchorAt: manualBillAnchorAt,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CreditCardsTable, CreditCardEntry>(table),
                  $$CreditCardsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                fundingBankId = false,
                statementsRefs = false,
                statementTransactionsRefs = false,
                cardTransactionsRefs = false,
                processedSmsKeysRefs = false,
                cardBillingCyclesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (statementsRefs) db.statements,
                    if (statementTransactionsRefs) db.statementTransactions,
                    if (cardTransactionsRefs) db.cardTransactions,
                    if (processedSmsKeysRefs) db.processedSmsKeys,
                    if (cardBillingCyclesRefs) db.cardBillingCycles,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (fundingBankId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.fundingBankId,
                            referencedTable: $$CreditCardsTableReferences
                                ._fundingBankIdTable(db),
                            referencedColumn: $$CreditCardsTableReferences
                                ._fundingBankIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (statementsRefs)
                        await $_getPrefetchedDataByColumns<
                          CreditCardEntry,
                          $CreditCardsTable,
                          StatementEntry,
                          $StatementsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CreditCardsTableReferences
                              ._statementsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CreditCardsTableReferences(
                                db,
                                table,
                                p0,
                              ).statementsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'card_id',
                          typedResults: items,
                        ),
                      if (statementTransactionsRefs)
                        await $_getPrefetchedDataByColumns<
                          CreditCardEntry,
                          $CreditCardsTable,
                          StatementTransactionEntry,
                          $StatementTransactionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CreditCardsTableReferences
                              ._statementTransactionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CreditCardsTableReferences(
                                db,
                                table,
                                p0,
                              ).statementTransactionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'card_id',
                          typedResults: items,
                        ),
                      if (cardTransactionsRefs)
                        await $_getPrefetchedDataByColumns<
                          CreditCardEntry,
                          $CreditCardsTable,
                          CardTransactionEntry,
                          $CardTransactionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CreditCardsTableReferences
                              ._cardTransactionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CreditCardsTableReferences(
                                db,
                                table,
                                p0,
                              ).cardTransactionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'card_id',
                          typedResults: items,
                        ),
                      if (processedSmsKeysRefs)
                        await $_getPrefetchedDataByColumns<
                          CreditCardEntry,
                          $CreditCardsTable,
                          ProcessedSmsKeyEntry,
                          $ProcessedSmsKeysTable
                        >(
                          currentTable: table,
                          referencedTable: $$CreditCardsTableReferences
                              ._processedSmsKeysRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CreditCardsTableReferences(
                                db,
                                table,
                                p0,
                              ).processedSmsKeysRefs,
                          currentColumn: 'id',
                          referencedColumn: 'card_id',
                          typedResults: items,
                        ),
                      if (cardBillingCyclesRefs)
                        await $_getPrefetchedDataByColumns<
                          CreditCardEntry,
                          $CreditCardsTable,
                          BillingEntry,
                          $CardBillingCyclesTable
                        >(
                          currentTable: table,
                          referencedTable: $$CreditCardsTableReferences
                              ._cardBillingCyclesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CreditCardsTableReferences(
                                db,
                                table,
                                p0,
                              ).cardBillingCyclesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'card_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CreditCardsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CreditCardsTable,
      CreditCardEntry,
      $$CreditCardsTableFilterComposer,
      $$CreditCardsTableOrderingComposer,
      $$CreditCardsTableAnnotationComposer,
      $$CreditCardsTableCreateCompanionBuilder,
      $$CreditCardsTableUpdateCompanionBuilder,
      (CreditCardEntry, $$CreditCardsTableReferences),
      CreditCardEntry,
      PrefetchHooks Function({
        bool fundingBankId,
        bool statementsRefs,
        bool statementTransactionsRefs,
        bool cardTransactionsRefs,
        bool processedSmsKeysRefs,
        bool cardBillingCyclesRefs,
      })
    >;
typedef $$BankTransactionsTableCreateCompanionBuilder =
    BankTransactionsCompanion Function({
      Value<int> id,
      required int accountId,
      required DateTime txDate,
      required double amount,
      required String direction,
      Value<String> counterparty,
      Value<String> paymentMode,
      Value<String?> referenceId,
      Value<double?> balanceAfter,
      Value<String> source,
      Value<String?> transferTag,
      required String dedupeKey,
      Value<DateTime> createdAt,
    });
typedef $$BankTransactionsTableUpdateCompanionBuilder =
    BankTransactionsCompanion Function({
      Value<int> id,
      Value<int> accountId,
      Value<DateTime> txDate,
      Value<double> amount,
      Value<String> direction,
      Value<String> counterparty,
      Value<String> paymentMode,
      Value<String?> referenceId,
      Value<double?> balanceAfter,
      Value<String> source,
      Value<String?> transferTag,
      Value<String> dedupeKey,
      Value<DateTime> createdAt,
    });

final class $$BankTransactionsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $BankTransactionsTable,
          BankTransactionEntry
        > {
  $$BankTransactionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $BankAccountsTable _accountIdTable(_$AppDatabase db) => db.bankAccounts
      .createAlias('bank_transactions__account_id__bank_accounts__id');

  $$BankAccountsTableProcessedTableManager get accountId {
    final $_column = $_itemColumn<int>('account_id')!;

    final manager = $$BankAccountsTableTableManager(
      $_db,
      $_db.bankAccounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_accountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$PaymentHistoryTable, List<PaymentHistoryEntry>>
  _paymentHistoryRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.paymentHistory,
    aliasName: 'bank_transactions__id__payment_history__bank_tx_id',
  );

  $$PaymentHistoryTableProcessedTableManager get paymentHistoryRefs {
    final manager = $$PaymentHistoryTableTableManager(
      $_db,
      $_db.paymentHistory,
    ).filter((f) => f.bankTxId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_paymentHistoryRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$BankTransactionsTableFilterComposer
    extends Composer<_$AppDatabase, $BankTransactionsTable> {
  $$BankTransactionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get txDate => $composableBuilder(
    column: $table.txDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<double, double, int> get amount =>
      $composableBuilder(
        column: $table.amount,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get counterparty => $composableBuilder(
    column: $table.counterparty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paymentMode => $composableBuilder(
    column: $table.paymentMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get referenceId => $composableBuilder(
    column: $table.referenceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<double?, double, int> get balanceAfter =>
      $composableBuilder(
        column: $table.balanceAfter,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transferTag => $composableBuilder(
    column: $table.transferTag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dedupeKey => $composableBuilder(
    column: $table.dedupeKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$BankAccountsTableFilterComposer get accountId {
    final $$BankAccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.bankAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BankAccountsTableFilterComposer(
            $db: $db,
            $table: $db.bankAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> paymentHistoryRefs(
    Expression<bool> Function($$PaymentHistoryTableFilterComposer f) f,
  ) {
    final $$PaymentHistoryTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.paymentHistory,
      getReferencedColumn: (t) => t.bankTxId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentHistoryTableFilterComposer(
            $db: $db,
            $table: $db.paymentHistory,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BankTransactionsTableOrderingComposer
    extends Composer<_$AppDatabase, $BankTransactionsTable> {
  $$BankTransactionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get txDate => $composableBuilder(
    column: $table.txDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get counterparty => $composableBuilder(
    column: $table.counterparty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paymentMode => $composableBuilder(
    column: $table.paymentMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referenceId => $composableBuilder(
    column: $table.referenceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get balanceAfter => $composableBuilder(
    column: $table.balanceAfter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transferTag => $composableBuilder(
    column: $table.transferTag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dedupeKey => $composableBuilder(
    column: $table.dedupeKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$BankAccountsTableOrderingComposer get accountId {
    final $$BankAccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.bankAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BankAccountsTableOrderingComposer(
            $db: $db,
            $table: $db.bankAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BankTransactionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BankTransactionsTable> {
  $$BankTransactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get txDate =>
      $composableBuilder(column: $table.txDate, builder: (column) => column);

  GeneratedColumnWithTypeConverter<double, int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get direction =>
      $composableBuilder(column: $table.direction, builder: (column) => column);

  GeneratedColumn<String> get counterparty => $composableBuilder(
    column: $table.counterparty,
    builder: (column) => column,
  );

  GeneratedColumn<String> get paymentMode => $composableBuilder(
    column: $table.paymentMode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get referenceId => $composableBuilder(
    column: $table.referenceId,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<double?, int> get balanceAfter =>
      $composableBuilder(
        column: $table.balanceAfter,
        builder: (column) => column,
      );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get transferTag => $composableBuilder(
    column: $table.transferTag,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dedupeKey =>
      $composableBuilder(column: $table.dedupeKey, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$BankAccountsTableAnnotationComposer get accountId {
    final $$BankAccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.bankAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BankAccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.bankAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> paymentHistoryRefs<T extends Object>(
    Expression<T> Function($$PaymentHistoryTableAnnotationComposer a) f,
  ) {
    final $$PaymentHistoryTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.paymentHistory,
      getReferencedColumn: (t) => t.bankTxId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentHistoryTableAnnotationComposer(
            $db: $db,
            $table: $db.paymentHistory,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BankTransactionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BankTransactionsTable,
          BankTransactionEntry,
          $$BankTransactionsTableFilterComposer,
          $$BankTransactionsTableOrderingComposer,
          $$BankTransactionsTableAnnotationComposer,
          $$BankTransactionsTableCreateCompanionBuilder,
          $$BankTransactionsTableUpdateCompanionBuilder,
          (BankTransactionEntry, $$BankTransactionsTableReferences),
          BankTransactionEntry,
          PrefetchHooks Function({bool accountId, bool paymentHistoryRefs})
        > {
  $$BankTransactionsTableTableManager(
    _$AppDatabase db,
    $BankTransactionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BankTransactionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BankTransactionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BankTransactionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> accountId = const Value.absent(),
                Value<DateTime> txDate = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<String> direction = const Value.absent(),
                Value<String> counterparty = const Value.absent(),
                Value<String> paymentMode = const Value.absent(),
                Value<String?> referenceId = const Value.absent(),
                Value<double?> balanceAfter = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> transferTag = const Value.absent(),
                Value<String> dedupeKey = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => BankTransactionsCompanion(
                id: id,
                accountId: accountId,
                txDate: txDate,
                amount: amount,
                direction: direction,
                counterparty: counterparty,
                paymentMode: paymentMode,
                referenceId: referenceId,
                balanceAfter: balanceAfter,
                source: source,
                transferTag: transferTag,
                dedupeKey: dedupeKey,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int accountId,
                required DateTime txDate,
                required double amount,
                required String direction,
                Value<String> counterparty = const Value.absent(),
                Value<String> paymentMode = const Value.absent(),
                Value<String?> referenceId = const Value.absent(),
                Value<double?> balanceAfter = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> transferTag = const Value.absent(),
                required String dedupeKey,
                Value<DateTime> createdAt = const Value.absent(),
              }) => BankTransactionsCompanion.insert(
                id: id,
                accountId: accountId,
                txDate: txDate,
                amount: amount,
                direction: direction,
                counterparty: counterparty,
                paymentMode: paymentMode,
                referenceId: referenceId,
                balanceAfter: balanceAfter,
                source: source,
                transferTag: transferTag,
                dedupeKey: dedupeKey,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BankTransactionsTable, BankTransactionEntry>(
                    table,
                  ),
                  $$BankTransactionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({accountId = false, paymentHistoryRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (paymentHistoryRefs) db.paymentHistory,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (accountId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.accountId,
                            referencedTable: $$BankTransactionsTableReferences
                                ._accountIdTable(db),
                            referencedColumn: $$BankTransactionsTableReferences
                                ._accountIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (paymentHistoryRefs)
                        await $_getPrefetchedDataByColumns<
                          BankTransactionEntry,
                          $BankTransactionsTable,
                          PaymentHistoryEntry,
                          $PaymentHistoryTable
                        >(
                          currentTable: table,
                          referencedTable: $$BankTransactionsTableReferences
                              ._paymentHistoryRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BankTransactionsTableReferences(
                                db,
                                table,
                                p0,
                              ).paymentHistoryRefs,
                          currentColumn: 'id',
                          referencedColumn: 'bank_tx_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$BankTransactionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BankTransactionsTable,
      BankTransactionEntry,
      $$BankTransactionsTableFilterComposer,
      $$BankTransactionsTableOrderingComposer,
      $$BankTransactionsTableAnnotationComposer,
      $$BankTransactionsTableCreateCompanionBuilder,
      $$BankTransactionsTableUpdateCompanionBuilder,
      (BankTransactionEntry, $$BankTransactionsTableReferences),
      BankTransactionEntry,
      PrefetchHooks Function({bool accountId, bool paymentHistoryRefs})
    >;
typedef $$LoansTableCreateCompanionBuilder = LoansCompanion Function({
  Value<DateTime?> firstTrackedMonth,
  Value<int> id,
  required String lenderName,
  required String loanName,
  Value<String> loanType,
  Value<double> emiAmount,
  required int emiDay,
  required int totalEmis,
  Value<int> paidEmis,
  Value<int?> linkedBankAccountId,
  Value<int?> paidMonth,
  Value<bool> isPaidThisMonth,
  Value<String> skinId,
  Value<DateTime> createdAt,
});
typedef $$LoansTableUpdateCompanionBuilder = LoansCompanion Function({
  Value<DateTime?> firstTrackedMonth,
  Value<int> id,
  Value<String> lenderName,
  Value<String> loanName,
  Value<String> loanType,
  Value<double> emiAmount,
  Value<int> emiDay,
  Value<int> totalEmis,
  Value<int> paidEmis,
  Value<int?> linkedBankAccountId,
  Value<int?> paidMonth,
  Value<bool> isPaidThisMonth,
  Value<String> skinId,
  Value<DateTime> createdAt,
});

final class $$LoansTableReferences
    extends BaseReferences<_$AppDatabase, $LoansTable, LoanEntry> {
  $$LoansTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BankAccountsTable _linkedBankAccountIdTable(_$AppDatabase db) => db
      .bankAccounts
      .createAlias('loans__linked_bank_account_id__bank_accounts__id');

  $$BankAccountsTableProcessedTableManager? get linkedBankAccountId {
    final $_column = $_itemColumn<int>('linked_bank_account_id');
    if ($_column == null) return null;
    final manager = $$BankAccountsTableTableManager(
      $_db,
      $_db.bankAccounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_linkedBankAccountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LoansTableFilterComposer extends Composer<_$AppDatabase, $LoansTable> {
  $$LoansTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get firstTrackedMonth => $composableBuilder(
    column: $table.firstTrackedMonth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lenderName => $composableBuilder(
    column: $table.lenderName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get loanName => $composableBuilder(
    column: $table.loanName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get loanType => $composableBuilder(
    column: $table.loanType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<double, double, int> get emiAmount =>
      $composableBuilder(
        column: $table.emiAmount,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get emiDay => $composableBuilder(
    column: $table.emiDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalEmis => $composableBuilder(
    column: $table.totalEmis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get paidEmis => $composableBuilder(
    column: $table.paidEmis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get paidMonth => $composableBuilder(
    column: $table.paidMonth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPaidThisMonth => $composableBuilder(
    column: $table.isPaidThisMonth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get skinId => $composableBuilder(
    column: $table.skinId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$BankAccountsTableFilterComposer get linkedBankAccountId {
    final $$BankAccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.linkedBankAccountId,
      referencedTable: $db.bankAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BankAccountsTableFilterComposer(
            $db: $db,
            $table: $db.bankAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LoansTableOrderingComposer
    extends Composer<_$AppDatabase, $LoansTable> {
  $$LoansTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get firstTrackedMonth => $composableBuilder(
    column: $table.firstTrackedMonth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lenderName => $composableBuilder(
    column: $table.lenderName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get loanName => $composableBuilder(
    column: $table.loanName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get loanType => $composableBuilder(
    column: $table.loanType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get emiAmount => $composableBuilder(
    column: $table.emiAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get emiDay => $composableBuilder(
    column: $table.emiDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalEmis => $composableBuilder(
    column: $table.totalEmis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get paidEmis => $composableBuilder(
    column: $table.paidEmis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get paidMonth => $composableBuilder(
    column: $table.paidMonth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPaidThisMonth => $composableBuilder(
    column: $table.isPaidThisMonth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get skinId => $composableBuilder(
    column: $table.skinId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$BankAccountsTableOrderingComposer get linkedBankAccountId {
    final $$BankAccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.linkedBankAccountId,
      referencedTable: $db.bankAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BankAccountsTableOrderingComposer(
            $db: $db,
            $table: $db.bankAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LoansTableAnnotationComposer
    extends Composer<_$AppDatabase, $LoansTable> {
  $$LoansTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get firstTrackedMonth => $composableBuilder(
    column: $table.firstTrackedMonth,
    builder: (column) => column,
  );

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get lenderName => $composableBuilder(
    column: $table.lenderName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get loanName =>
      $composableBuilder(column: $table.loanName, builder: (column) => column);

  GeneratedColumn<String> get loanType =>
      $composableBuilder(column: $table.loanType, builder: (column) => column);

  GeneratedColumnWithTypeConverter<double, int> get emiAmount =>
      $composableBuilder(column: $table.emiAmount, builder: (column) => column);

  GeneratedColumn<int> get emiDay =>
      $composableBuilder(column: $table.emiDay, builder: (column) => column);

  GeneratedColumn<int> get totalEmis =>
      $composableBuilder(column: $table.totalEmis, builder: (column) => column);

  GeneratedColumn<int> get paidEmis =>
      $composableBuilder(column: $table.paidEmis, builder: (column) => column);

  GeneratedColumn<int> get paidMonth =>
      $composableBuilder(column: $table.paidMonth, builder: (column) => column);

  GeneratedColumn<bool> get isPaidThisMonth => $composableBuilder(
    column: $table.isPaidThisMonth,
    builder: (column) => column,
  );

  GeneratedColumn<String> get skinId =>
      $composableBuilder(column: $table.skinId, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$BankAccountsTableAnnotationComposer get linkedBankAccountId {
    final $$BankAccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.linkedBankAccountId,
      referencedTable: $db.bankAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BankAccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.bankAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LoansTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LoansTable,
          LoanEntry,
          $$LoansTableFilterComposer,
          $$LoansTableOrderingComposer,
          $$LoansTableAnnotationComposer,
          $$LoansTableCreateCompanionBuilder,
          $$LoansTableUpdateCompanionBuilder,
          (LoanEntry, $$LoansTableReferences),
          LoanEntry,
          PrefetchHooks Function({bool linkedBankAccountId})
        > {
  $$LoansTableTableManager(_$AppDatabase db, $LoansTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LoansTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LoansTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LoansTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime?> firstTrackedMonth = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<String> lenderName = const Value.absent(),
                Value<String> loanName = const Value.absent(),
                Value<String> loanType = const Value.absent(),
                Value<double> emiAmount = const Value.absent(),
                Value<int> emiDay = const Value.absent(),
                Value<int> totalEmis = const Value.absent(),
                Value<int> paidEmis = const Value.absent(),
                Value<int?> linkedBankAccountId = const Value.absent(),
                Value<int?> paidMonth = const Value.absent(),
                Value<bool> isPaidThisMonth = const Value.absent(),
                Value<String> skinId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => LoansCompanion(
                firstTrackedMonth: firstTrackedMonth,
                id: id,
                lenderName: lenderName,
                loanName: loanName,
                loanType: loanType,
                emiAmount: emiAmount,
                emiDay: emiDay,
                totalEmis: totalEmis,
                paidEmis: paidEmis,
                linkedBankAccountId: linkedBankAccountId,
                paidMonth: paidMonth,
                isPaidThisMonth: isPaidThisMonth,
                skinId: skinId,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<DateTime?> firstTrackedMonth = const Value.absent(),
                Value<int> id = const Value.absent(),
                required String lenderName,
                required String loanName,
                Value<String> loanType = const Value.absent(),
                Value<double> emiAmount = const Value.absent(),
                required int emiDay,
                required int totalEmis,
                Value<int> paidEmis = const Value.absent(),
                Value<int?> linkedBankAccountId = const Value.absent(),
                Value<int?> paidMonth = const Value.absent(),
                Value<bool> isPaidThisMonth = const Value.absent(),
                Value<String> skinId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => LoansCompanion.insert(
                firstTrackedMonth: firstTrackedMonth,
                id: id,
                lenderName: lenderName,
                loanName: loanName,
                loanType: loanType,
                emiAmount: emiAmount,
                emiDay: emiDay,
                totalEmis: totalEmis,
                paidEmis: paidEmis,
                linkedBankAccountId: linkedBankAccountId,
                paidMonth: paidMonth,
                isPaidThisMonth: isPaidThisMonth,
                skinId: skinId,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LoansTable, LoanEntry>(table),
                  $$LoansTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({linkedBankAccountId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (linkedBankAccountId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.linkedBankAccountId,
                        referencedTable: $$LoansTableReferences
                            ._linkedBankAccountIdTable(db),
                        referencedColumn: $$LoansTableReferences
                            ._linkedBankAccountIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$LoansTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LoansTable,
      LoanEntry,
      $$LoansTableFilterComposer,
      $$LoansTableOrderingComposer,
      $$LoansTableAnnotationComposer,
      $$LoansTableCreateCompanionBuilder,
      $$LoansTableUpdateCompanionBuilder,
      (LoanEntry, $$LoansTableReferences),
      LoanEntry,
      PrefetchHooks Function({bool linkedBankAccountId})
    >;
typedef $$PaymentHistoryTableCreateCompanionBuilder =
    PaymentHistoryCompanion Function({
      Value<String?> referenceHash,
      Value<bool?> ownsDebit,
      Value<int> id,
      required String entityType,
      required int entityId,
      required double amount,
      Value<DateTime> paidAt,
      Value<String> note,
      Value<String?> sourceSmsKey,
      Value<DateTime?> cycleAt,
      Value<int?> bankTxId,
      Value<bool> isReverted,
    });
typedef $$PaymentHistoryTableUpdateCompanionBuilder =
    PaymentHistoryCompanion Function({
      Value<String?> referenceHash,
      Value<bool?> ownsDebit,
      Value<int> id,
      Value<String> entityType,
      Value<int> entityId,
      Value<double> amount,
      Value<DateTime> paidAt,
      Value<String> note,
      Value<String?> sourceSmsKey,
      Value<DateTime?> cycleAt,
      Value<int?> bankTxId,
      Value<bool> isReverted,
    });

final class $$PaymentHistoryTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $PaymentHistoryTable,
          PaymentHistoryEntry
        > {
  $$PaymentHistoryTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $BankTransactionsTable _bankTxIdTable(_$AppDatabase db) => db
      .bankTransactions
      .createAlias('payment_history__bank_tx_id__bank_transactions__id');

  $$BankTransactionsTableProcessedTableManager? get bankTxId {
    final $_column = $_itemColumn<int>('bank_tx_id');
    if ($_column == null) return null;
    final manager = $$BankTransactionsTableTableManager(
      $_db,
      $_db.bankTransactions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bankTxIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PaymentHistoryTableFilterComposer
    extends Composer<_$AppDatabase, $PaymentHistoryTable> {
  $$PaymentHistoryTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get referenceHash => $composableBuilder(
    column: $table.referenceHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get ownsDebit => $composableBuilder(
    column: $table.ownsDebit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<double, double, int> get amount =>
      $composableBuilder(
        column: $table.amount,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get paidAt => $composableBuilder(
    column: $table.paidAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceSmsKey => $composableBuilder(
    column: $table.sourceSmsKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get cycleAt => $composableBuilder(
    column: $table.cycleAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isReverted => $composableBuilder(
    column: $table.isReverted,
    builder: (column) => ColumnFilters(column),
  );

  $$BankTransactionsTableFilterComposer get bankTxId {
    final $$BankTransactionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bankTxId,
      referencedTable: $db.bankTransactions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BankTransactionsTableFilterComposer(
            $db: $db,
            $table: $db.bankTransactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PaymentHistoryTableOrderingComposer
    extends Composer<_$AppDatabase, $PaymentHistoryTable> {
  $$PaymentHistoryTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get referenceHash => $composableBuilder(
    column: $table.referenceHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get ownsDebit => $composableBuilder(
    column: $table.ownsDebit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get paidAt => $composableBuilder(
    column: $table.paidAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceSmsKey => $composableBuilder(
    column: $table.sourceSmsKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get cycleAt => $composableBuilder(
    column: $table.cycleAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isReverted => $composableBuilder(
    column: $table.isReverted,
    builder: (column) => ColumnOrderings(column),
  );

  $$BankTransactionsTableOrderingComposer get bankTxId {
    final $$BankTransactionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bankTxId,
      referencedTable: $db.bankTransactions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BankTransactionsTableOrderingComposer(
            $db: $db,
            $table: $db.bankTransactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PaymentHistoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $PaymentHistoryTable> {
  $$PaymentHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get referenceHash => $composableBuilder(
    column: $table.referenceHash,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get ownsDebit =>
      $composableBuilder(column: $table.ownsDebit, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<double, int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<DateTime> get paidAt =>
      $composableBuilder(column: $table.paidAt, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get sourceSmsKey => $composableBuilder(
    column: $table.sourceSmsKey,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get cycleAt =>
      $composableBuilder(column: $table.cycleAt, builder: (column) => column);

  GeneratedColumn<bool> get isReverted => $composableBuilder(
    column: $table.isReverted,
    builder: (column) => column,
  );

  $$BankTransactionsTableAnnotationComposer get bankTxId {
    final $$BankTransactionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bankTxId,
      referencedTable: $db.bankTransactions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BankTransactionsTableAnnotationComposer(
            $db: $db,
            $table: $db.bankTransactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PaymentHistoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PaymentHistoryTable,
          PaymentHistoryEntry,
          $$PaymentHistoryTableFilterComposer,
          $$PaymentHistoryTableOrderingComposer,
          $$PaymentHistoryTableAnnotationComposer,
          $$PaymentHistoryTableCreateCompanionBuilder,
          $$PaymentHistoryTableUpdateCompanionBuilder,
          (PaymentHistoryEntry, $$PaymentHistoryTableReferences),
          PaymentHistoryEntry,
          PrefetchHooks Function({bool bankTxId})
        > {
  $$PaymentHistoryTableTableManager(
    _$AppDatabase db,
    $PaymentHistoryTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PaymentHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PaymentHistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PaymentHistoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String?> referenceHash = const Value.absent(),
                Value<bool?> ownsDebit = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<String> entityType = const Value.absent(),
                Value<int> entityId = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<DateTime> paidAt = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String?> sourceSmsKey = const Value.absent(),
                Value<DateTime?> cycleAt = const Value.absent(),
                Value<int?> bankTxId = const Value.absent(),
                Value<bool> isReverted = const Value.absent(),
              }) => PaymentHistoryCompanion(
                referenceHash: referenceHash,
                ownsDebit: ownsDebit,
                id: id,
                entityType: entityType,
                entityId: entityId,
                amount: amount,
                paidAt: paidAt,
                note: note,
                sourceSmsKey: sourceSmsKey,
                cycleAt: cycleAt,
                bankTxId: bankTxId,
                isReverted: isReverted,
              ),
          createCompanionCallback:
              ({
                Value<String?> referenceHash = const Value.absent(),
                Value<bool?> ownsDebit = const Value.absent(),
                Value<int> id = const Value.absent(),
                required String entityType,
                required int entityId,
                required double amount,
                Value<DateTime> paidAt = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String?> sourceSmsKey = const Value.absent(),
                Value<DateTime?> cycleAt = const Value.absent(),
                Value<int?> bankTxId = const Value.absent(),
                Value<bool> isReverted = const Value.absent(),
              }) => PaymentHistoryCompanion.insert(
                referenceHash: referenceHash,
                ownsDebit: ownsDebit,
                id: id,
                entityType: entityType,
                entityId: entityId,
                amount: amount,
                paidAt: paidAt,
                note: note,
                sourceSmsKey: sourceSmsKey,
                cycleAt: cycleAt,
                bankTxId: bankTxId,
                isReverted: isReverted,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PaymentHistoryTable, PaymentHistoryEntry>(table),
                  $$PaymentHistoryTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({bankTxId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (bankTxId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.bankTxId,
                        referencedTable: $$PaymentHistoryTableReferences
                            ._bankTxIdTable(db),
                        referencedColumn: $$PaymentHistoryTableReferences
                            ._bankTxIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PaymentHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PaymentHistoryTable,
      PaymentHistoryEntry,
      $$PaymentHistoryTableFilterComposer,
      $$PaymentHistoryTableOrderingComposer,
      $$PaymentHistoryTableAnnotationComposer,
      $$PaymentHistoryTableCreateCompanionBuilder,
      $$PaymentHistoryTableUpdateCompanionBuilder,
      (PaymentHistoryEntry, $$PaymentHistoryTableReferences),
      PaymentHistoryEntry,
      PrefetchHooks Function({bool bankTxId})
    >;
typedef $$StatementsTableCreateCompanionBuilder = StatementsCompanion Function({
  Value<int> id,
  required int cardId,
  Value<String?> fingerprint,
  Value<bool> archived,
  required String billingMonth,
  required DateTime statementDate,
  required DateTime dueDate,
  Value<DateTime?> billingPeriodStart,
  Value<DateTime?> billingPeriodEnd,
  Value<double> totalDue,
  Value<double> minDue,
  Value<double> totalSpend,
  Value<double> totalCredits,
  Value<double> totalFees,
  Value<double?> previousDues,
  Value<double?> paymentsCredits,
  Value<double?> purchasesDebit,
  Value<double?> financeCharges,
  Value<double?> availableCreditLimit,
  Value<double?> availableCashLimit,
  Value<int?> rewardPoints,
  Value<DateTime> parsedAt,
});
typedef $$StatementsTableUpdateCompanionBuilder = StatementsCompanion Function({
  Value<int> id,
  Value<int> cardId,
  Value<String?> fingerprint,
  Value<bool> archived,
  Value<String> billingMonth,
  Value<DateTime> statementDate,
  Value<DateTime> dueDate,
  Value<DateTime?> billingPeriodStart,
  Value<DateTime?> billingPeriodEnd,
  Value<double> totalDue,
  Value<double> minDue,
  Value<double> totalSpend,
  Value<double> totalCredits,
  Value<double> totalFees,
  Value<double?> previousDues,
  Value<double?> paymentsCredits,
  Value<double?> purchasesDebit,
  Value<double?> financeCharges,
  Value<double?> availableCreditLimit,
  Value<double?> availableCashLimit,
  Value<int?> rewardPoints,
  Value<DateTime> parsedAt,
});

final class $$StatementsTableReferences
    extends BaseReferences<_$AppDatabase, $StatementsTable, StatementEntry> {
  $$StatementsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CreditCardsTable _cardIdTable(_$AppDatabase db) =>
      db.creditCards.createAlias('statements__card_id__credit_cards__id');

  $$CreditCardsTableProcessedTableManager get cardId {
    final $_column = $_itemColumn<int>('card_id')!;

    final manager = $$CreditCardsTableTableManager(
      $_db,
      $_db.creditCards,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cardIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $StatementTransactionsTable,
    List<StatementTransactionEntry>
  >
  _statementTransactionsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.statementTransactions,
        aliasName: 'statements__id__statement_transactions__statement_id',
      );

  $$StatementTransactionsTableProcessedTableManager
  get statementTransactionsRefs {
    final manager = $$StatementTransactionsTableTableManager(
      $_db,
      $_db.statementTransactions,
    ).filter((f) => f.statementId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _statementTransactionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CardTransactionsTable, List<CardTransactionEntry>>
  _cardTransactionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.cardTransactions,
    aliasName: 'statements__id__card_transactions__statement_id',
  );

  $$CardTransactionsTableProcessedTableManager get cardTransactionsRefs {
    final manager = $$CardTransactionsTableTableManager(
      $_db,
      $_db.cardTransactions,
    ).filter((f) => f.statementId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _cardTransactionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$StatementsTableFilterComposer
    extends Composer<_$AppDatabase, $StatementsTable> {
  $$StatementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get billingMonth => $composableBuilder(
    column: $table.billingMonth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get statementDate => $composableBuilder(
    column: $table.statementDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get billingPeriodStart => $composableBuilder(
    column: $table.billingPeriodStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get billingPeriodEnd => $composableBuilder(
    column: $table.billingPeriodEnd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<double, double, int> get totalDue =>
      $composableBuilder(
        column: $table.totalDue,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<double, double, int> get minDue =>
      $composableBuilder(
        column: $table.minDue,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<double, double, int> get totalSpend =>
      $composableBuilder(
        column: $table.totalSpend,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<double, double, int> get totalCredits =>
      $composableBuilder(
        column: $table.totalCredits,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<double, double, int> get totalFees =>
      $composableBuilder(
        column: $table.totalFees,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<double?, double, int> get previousDues =>
      $composableBuilder(
        column: $table.previousDues,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<double?, double, int> get paymentsCredits =>
      $composableBuilder(
        column: $table.paymentsCredits,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<double?, double, int> get purchasesDebit =>
      $composableBuilder(
        column: $table.purchasesDebit,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<double?, double, int> get financeCharges =>
      $composableBuilder(
        column: $table.financeCharges,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<double?, double, int>
  get availableCreditLimit => $composableBuilder(
    column: $table.availableCreditLimit,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<double?, double, int> get availableCashLimit =>
      $composableBuilder(
        column: $table.availableCashLimit,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get rewardPoints => $composableBuilder(
    column: $table.rewardPoints,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get parsedAt => $composableBuilder(
    column: $table.parsedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CreditCardsTableFilterComposer get cardId {
    final $$CreditCardsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableFilterComposer(
            $db: $db,
            $table: $db.creditCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> statementTransactionsRefs(
    Expression<bool> Function($$StatementTransactionsTableFilterComposer f) f,
  ) {
    final $$StatementTransactionsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.statementTransactions,
          getReferencedColumn: (t) => t.statementId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$StatementTransactionsTableFilterComposer(
                $db: $db,
                $table: $db.statementTransactions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> cardTransactionsRefs(
    Expression<bool> Function($$CardTransactionsTableFilterComposer f) f,
  ) {
    final $$CardTransactionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cardTransactions,
      getReferencedColumn: (t) => t.statementId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardTransactionsTableFilterComposer(
            $db: $db,
            $table: $db.cardTransactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$StatementsTableOrderingComposer
    extends Composer<_$AppDatabase, $StatementsTable> {
  $$StatementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get billingMonth => $composableBuilder(
    column: $table.billingMonth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get statementDate => $composableBuilder(
    column: $table.statementDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get billingPeriodStart => $composableBuilder(
    column: $table.billingPeriodStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get billingPeriodEnd => $composableBuilder(
    column: $table.billingPeriodEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalDue => $composableBuilder(
    column: $table.totalDue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minDue => $composableBuilder(
    column: $table.minDue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalSpend => $composableBuilder(
    column: $table.totalSpend,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalCredits => $composableBuilder(
    column: $table.totalCredits,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalFees => $composableBuilder(
    column: $table.totalFees,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get previousDues => $composableBuilder(
    column: $table.previousDues,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get paymentsCredits => $composableBuilder(
    column: $table.paymentsCredits,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get purchasesDebit => $composableBuilder(
    column: $table.purchasesDebit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get financeCharges => $composableBuilder(
    column: $table.financeCharges,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get availableCreditLimit => $composableBuilder(
    column: $table.availableCreditLimit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get availableCashLimit => $composableBuilder(
    column: $table.availableCashLimit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rewardPoints => $composableBuilder(
    column: $table.rewardPoints,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get parsedAt => $composableBuilder(
    column: $table.parsedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CreditCardsTableOrderingComposer get cardId {
    final $$CreditCardsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableOrderingComposer(
            $db: $db,
            $table: $db.creditCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StatementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StatementsTable> {
  $$StatementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);

  GeneratedColumn<String> get billingMonth => $composableBuilder(
    column: $table.billingMonth,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get statementDate => $composableBuilder(
    column: $table.statementDate,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => column);

  GeneratedColumn<DateTime> get billingPeriodStart => $composableBuilder(
    column: $table.billingPeriodStart,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get billingPeriodEnd => $composableBuilder(
    column: $table.billingPeriodEnd,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<double, int> get totalDue =>
      $composableBuilder(column: $table.totalDue, builder: (column) => column);

  GeneratedColumnWithTypeConverter<double, int> get minDue =>
      $composableBuilder(column: $table.minDue, builder: (column) => column);

  GeneratedColumnWithTypeConverter<double, int> get totalSpend =>
      $composableBuilder(
        column: $table.totalSpend,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<double, int> get totalCredits =>
      $composableBuilder(
        column: $table.totalCredits,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<double, int> get totalFees =>
      $composableBuilder(column: $table.totalFees, builder: (column) => column);

  GeneratedColumnWithTypeConverter<double?, int> get previousDues =>
      $composableBuilder(
        column: $table.previousDues,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<double?, int> get paymentsCredits =>
      $composableBuilder(
        column: $table.paymentsCredits,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<double?, int> get purchasesDebit =>
      $composableBuilder(
        column: $table.purchasesDebit,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<double?, int> get financeCharges =>
      $composableBuilder(
        column: $table.financeCharges,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<double?, int> get availableCreditLimit =>
      $composableBuilder(
        column: $table.availableCreditLimit,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<double?, int> get availableCashLimit =>
      $composableBuilder(
        column: $table.availableCashLimit,
        builder: (column) => column,
      );

  GeneratedColumn<int> get rewardPoints => $composableBuilder(
    column: $table.rewardPoints,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get parsedAt =>
      $composableBuilder(column: $table.parsedAt, builder: (column) => column);

  $$CreditCardsTableAnnotationComposer get cardId {
    final $$CreditCardsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableAnnotationComposer(
            $db: $db,
            $table: $db.creditCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> statementTransactionsRefs<T extends Object>(
    Expression<T> Function($$StatementTransactionsTableAnnotationComposer a) f,
  ) {
    final $$StatementTransactionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.statementTransactions,
          getReferencedColumn: (t) => t.statementId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$StatementTransactionsTableAnnotationComposer(
                $db: $db,
                $table: $db.statementTransactions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> cardTransactionsRefs<T extends Object>(
    Expression<T> Function($$CardTransactionsTableAnnotationComposer a) f,
  ) {
    final $$CardTransactionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cardTransactions,
      getReferencedColumn: (t) => t.statementId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardTransactionsTableAnnotationComposer(
            $db: $db,
            $table: $db.cardTransactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$StatementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StatementsTable,
          StatementEntry,
          $$StatementsTableFilterComposer,
          $$StatementsTableOrderingComposer,
          $$StatementsTableAnnotationComposer,
          $$StatementsTableCreateCompanionBuilder,
          $$StatementsTableUpdateCompanionBuilder,
          (StatementEntry, $$StatementsTableReferences),
          StatementEntry,
          PrefetchHooks Function({
            bool cardId,
            bool statementTransactionsRefs,
            bool cardTransactionsRefs,
          })
        > {
  $$StatementsTableTableManager(_$AppDatabase db, $StatementsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StatementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StatementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StatementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> cardId = const Value.absent(),
                Value<String?> fingerprint = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<String> billingMonth = const Value.absent(),
                Value<DateTime> statementDate = const Value.absent(),
                Value<DateTime> dueDate = const Value.absent(),
                Value<DateTime?> billingPeriodStart = const Value.absent(),
                Value<DateTime?> billingPeriodEnd = const Value.absent(),
                Value<double> totalDue = const Value.absent(),
                Value<double> minDue = const Value.absent(),
                Value<double> totalSpend = const Value.absent(),
                Value<double> totalCredits = const Value.absent(),
                Value<double> totalFees = const Value.absent(),
                Value<double?> previousDues = const Value.absent(),
                Value<double?> paymentsCredits = const Value.absent(),
                Value<double?> purchasesDebit = const Value.absent(),
                Value<double?> financeCharges = const Value.absent(),
                Value<double?> availableCreditLimit = const Value.absent(),
                Value<double?> availableCashLimit = const Value.absent(),
                Value<int?> rewardPoints = const Value.absent(),
                Value<DateTime> parsedAt = const Value.absent(),
              }) => StatementsCompanion(
                id: id,
                cardId: cardId,
                fingerprint: fingerprint,
                archived: archived,
                billingMonth: billingMonth,
                statementDate: statementDate,
                dueDate: dueDate,
                billingPeriodStart: billingPeriodStart,
                billingPeriodEnd: billingPeriodEnd,
                totalDue: totalDue,
                minDue: minDue,
                totalSpend: totalSpend,
                totalCredits: totalCredits,
                totalFees: totalFees,
                previousDues: previousDues,
                paymentsCredits: paymentsCredits,
                purchasesDebit: purchasesDebit,
                financeCharges: financeCharges,
                availableCreditLimit: availableCreditLimit,
                availableCashLimit: availableCashLimit,
                rewardPoints: rewardPoints,
                parsedAt: parsedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int cardId,
                Value<String?> fingerprint = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                required String billingMonth,
                required DateTime statementDate,
                required DateTime dueDate,
                Value<DateTime?> billingPeriodStart = const Value.absent(),
                Value<DateTime?> billingPeriodEnd = const Value.absent(),
                Value<double> totalDue = const Value.absent(),
                Value<double> minDue = const Value.absent(),
                Value<double> totalSpend = const Value.absent(),
                Value<double> totalCredits = const Value.absent(),
                Value<double> totalFees = const Value.absent(),
                Value<double?> previousDues = const Value.absent(),
                Value<double?> paymentsCredits = const Value.absent(),
                Value<double?> purchasesDebit = const Value.absent(),
                Value<double?> financeCharges = const Value.absent(),
                Value<double?> availableCreditLimit = const Value.absent(),
                Value<double?> availableCashLimit = const Value.absent(),
                Value<int?> rewardPoints = const Value.absent(),
                Value<DateTime> parsedAt = const Value.absent(),
              }) => StatementsCompanion.insert(
                id: id,
                cardId: cardId,
                fingerprint: fingerprint,
                archived: archived,
                billingMonth: billingMonth,
                statementDate: statementDate,
                dueDate: dueDate,
                billingPeriodStart: billingPeriodStart,
                billingPeriodEnd: billingPeriodEnd,
                totalDue: totalDue,
                minDue: minDue,
                totalSpend: totalSpend,
                totalCredits: totalCredits,
                totalFees: totalFees,
                previousDues: previousDues,
                paymentsCredits: paymentsCredits,
                purchasesDebit: purchasesDebit,
                financeCharges: financeCharges,
                availableCreditLimit: availableCreditLimit,
                availableCashLimit: availableCashLimit,
                rewardPoints: rewardPoints,
                parsedAt: parsedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StatementsTable, StatementEntry>(table),
                  $$StatementsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                cardId = false,
                statementTransactionsRefs = false,
                cardTransactionsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (statementTransactionsRefs) db.statementTransactions,
                    if (cardTransactionsRefs) db.cardTransactions,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (cardId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.cardId,
                            referencedTable: $$StatementsTableReferences
                                ._cardIdTable(db),
                            referencedColumn: $$StatementsTableReferences
                                ._cardIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (statementTransactionsRefs)
                        await $_getPrefetchedDataByColumns<
                          StatementEntry,
                          $StatementsTable,
                          StatementTransactionEntry,
                          $StatementTransactionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$StatementsTableReferences
                              ._statementTransactionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StatementsTableReferences(
                                db,
                                table,
                                p0,
                              ).statementTransactionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'statement_id',
                          typedResults: items,
                        ),
                      if (cardTransactionsRefs)
                        await $_getPrefetchedDataByColumns<
                          StatementEntry,
                          $StatementsTable,
                          CardTransactionEntry,
                          $CardTransactionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$StatementsTableReferences
                              ._cardTransactionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StatementsTableReferences(
                                db,
                                table,
                                p0,
                              ).cardTransactionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'statement_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$StatementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StatementsTable,
      StatementEntry,
      $$StatementsTableFilterComposer,
      $$StatementsTableOrderingComposer,
      $$StatementsTableAnnotationComposer,
      $$StatementsTableCreateCompanionBuilder,
      $$StatementsTableUpdateCompanionBuilder,
      (StatementEntry, $$StatementsTableReferences),
      StatementEntry,
      PrefetchHooks Function({
        bool cardId,
        bool statementTransactionsRefs,
        bool cardTransactionsRefs,
      })
    >;
typedef $$StatementTransactionsTableCreateCompanionBuilder =
    StatementTransactionsCompanion Function({
      Value<int?> ledgerId,
      Value<int> id,
      required int statementId,
      required int cardId,
      required DateTime txDate,
      required String merchant,
      required double amount,
      Value<bool> isCredit,
      Value<String> category,
      Value<bool> isFlaggedFee,
      Value<String> flagReason,
    });
typedef $$StatementTransactionsTableUpdateCompanionBuilder =
    StatementTransactionsCompanion Function({
      Value<int?> ledgerId,
      Value<int> id,
      Value<int> statementId,
      Value<int> cardId,
      Value<DateTime> txDate,
      Value<String> merchant,
      Value<double> amount,
      Value<bool> isCredit,
      Value<String> category,
      Value<bool> isFlaggedFee,
      Value<String> flagReason,
    });

final class $$StatementTransactionsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $StatementTransactionsTable,
          StatementTransactionEntry
        > {
  $$StatementTransactionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $StatementsTable _statementIdTable(_$AppDatabase db) => db.statements
      .createAlias('statement_transactions__statement_id__statements__id');

  $$StatementsTableProcessedTableManager get statementId {
    final $_column = $_itemColumn<int>('statement_id')!;

    final manager = $$StatementsTableTableManager(
      $_db,
      $_db.statements,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_statementIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CreditCardsTable _cardIdTable(_$AppDatabase db) => db.creditCards
      .createAlias('statement_transactions__card_id__credit_cards__id');

  $$CreditCardsTableProcessedTableManager get cardId {
    final $_column = $_itemColumn<int>('card_id')!;

    final manager = $$CreditCardsTableTableManager(
      $_db,
      $_db.creditCards,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cardIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$StatementTransactionsTableFilterComposer
    extends Composer<_$AppDatabase, $StatementTransactionsTable> {
  $$StatementTransactionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get ledgerId => $composableBuilder(
    column: $table.ledgerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get txDate => $composableBuilder(
    column: $table.txDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get merchant => $composableBuilder(
    column: $table.merchant,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<double, double, int> get amount =>
      $composableBuilder(
        column: $table.amount,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<bool> get isCredit => $composableBuilder(
    column: $table.isCredit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFlaggedFee => $composableBuilder(
    column: $table.isFlaggedFee,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get flagReason => $composableBuilder(
    column: $table.flagReason,
    builder: (column) => ColumnFilters(column),
  );

  $$StatementsTableFilterComposer get statementId {
    final $$StatementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.statementId,
      referencedTable: $db.statements,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StatementsTableFilterComposer(
            $db: $db,
            $table: $db.statements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CreditCardsTableFilterComposer get cardId {
    final $$CreditCardsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableFilterComposer(
            $db: $db,
            $table: $db.creditCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StatementTransactionsTableOrderingComposer
    extends Composer<_$AppDatabase, $StatementTransactionsTable> {
  $$StatementTransactionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get ledgerId => $composableBuilder(
    column: $table.ledgerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get txDate => $composableBuilder(
    column: $table.txDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get merchant => $composableBuilder(
    column: $table.merchant,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCredit => $composableBuilder(
    column: $table.isCredit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFlaggedFee => $composableBuilder(
    column: $table.isFlaggedFee,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get flagReason => $composableBuilder(
    column: $table.flagReason,
    builder: (column) => ColumnOrderings(column),
  );

  $$StatementsTableOrderingComposer get statementId {
    final $$StatementsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.statementId,
      referencedTable: $db.statements,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StatementsTableOrderingComposer(
            $db: $db,
            $table: $db.statements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CreditCardsTableOrderingComposer get cardId {
    final $$CreditCardsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableOrderingComposer(
            $db: $db,
            $table: $db.creditCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StatementTransactionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StatementTransactionsTable> {
  $$StatementTransactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get ledgerId =>
      $composableBuilder(column: $table.ledgerId, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get txDate =>
      $composableBuilder(column: $table.txDate, builder: (column) => column);

  GeneratedColumn<String> get merchant =>
      $composableBuilder(column: $table.merchant, builder: (column) => column);

  GeneratedColumnWithTypeConverter<double, int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<bool> get isCredit =>
      $composableBuilder(column: $table.isCredit, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<bool> get isFlaggedFee => $composableBuilder(
    column: $table.isFlaggedFee,
    builder: (column) => column,
  );

  GeneratedColumn<String> get flagReason => $composableBuilder(
    column: $table.flagReason,
    builder: (column) => column,
  );

  $$StatementsTableAnnotationComposer get statementId {
    final $$StatementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.statementId,
      referencedTable: $db.statements,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StatementsTableAnnotationComposer(
            $db: $db,
            $table: $db.statements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CreditCardsTableAnnotationComposer get cardId {
    final $$CreditCardsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableAnnotationComposer(
            $db: $db,
            $table: $db.creditCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StatementTransactionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StatementTransactionsTable,
          StatementTransactionEntry,
          $$StatementTransactionsTableFilterComposer,
          $$StatementTransactionsTableOrderingComposer,
          $$StatementTransactionsTableAnnotationComposer,
          $$StatementTransactionsTableCreateCompanionBuilder,
          $$StatementTransactionsTableUpdateCompanionBuilder,
          (StatementTransactionEntry, $$StatementTransactionsTableReferences),
          StatementTransactionEntry,
          PrefetchHooks Function({bool statementId, bool cardId})
        > {
  $$StatementTransactionsTableTableManager(
    _$AppDatabase db,
    $StatementTransactionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StatementTransactionsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$StatementTransactionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$StatementTransactionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int?> ledgerId = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<int> statementId = const Value.absent(),
                Value<int> cardId = const Value.absent(),
                Value<DateTime> txDate = const Value.absent(),
                Value<String> merchant = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<bool> isCredit = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<bool> isFlaggedFee = const Value.absent(),
                Value<String> flagReason = const Value.absent(),
              }) => StatementTransactionsCompanion(
                ledgerId: ledgerId,
                id: id,
                statementId: statementId,
                cardId: cardId,
                txDate: txDate,
                merchant: merchant,
                amount: amount,
                isCredit: isCredit,
                category: category,
                isFlaggedFee: isFlaggedFee,
                flagReason: flagReason,
              ),
          createCompanionCallback:
              ({
                Value<int?> ledgerId = const Value.absent(),
                Value<int> id = const Value.absent(),
                required int statementId,
                required int cardId,
                required DateTime txDate,
                required String merchant,
                required double amount,
                Value<bool> isCredit = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<bool> isFlaggedFee = const Value.absent(),
                Value<String> flagReason = const Value.absent(),
              }) => StatementTransactionsCompanion.insert(
                ledgerId: ledgerId,
                id: id,
                statementId: statementId,
                cardId: cardId,
                txDate: txDate,
                merchant: merchant,
                amount: amount,
                isCredit: isCredit,
                category: category,
                isFlaggedFee: isFlaggedFee,
                flagReason: flagReason,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $StatementTransactionsTable,
                    StatementTransactionEntry
                  >(table),
                  $$StatementTransactionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({statementId = false, cardId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (statementId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.statementId,
                        referencedTable: $$StatementTransactionsTableReferences
                            ._statementIdTable(db),
                        referencedColumn: $$StatementTransactionsTableReferences
                            ._statementIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (cardId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.cardId,
                        referencedTable: $$StatementTransactionsTableReferences
                            ._cardIdTable(db),
                        referencedColumn: $$StatementTransactionsTableReferences
                            ._cardIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$StatementTransactionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StatementTransactionsTable,
      StatementTransactionEntry,
      $$StatementTransactionsTableFilterComposer,
      $$StatementTransactionsTableOrderingComposer,
      $$StatementTransactionsTableAnnotationComposer,
      $$StatementTransactionsTableCreateCompanionBuilder,
      $$StatementTransactionsTableUpdateCompanionBuilder,
      (StatementTransactionEntry, $$StatementTransactionsTableReferences),
      StatementTransactionEntry,
      PrefetchHooks Function({bool statementId, bool cardId})
    >;
typedef $$CardTransactionsTableCreateCompanionBuilder =
    CardTransactionsCompanion Function({
      Value<int> id,
      required int cardId,
      Value<int?> statementId,
      required DateTime txDate,
      required String merchant,
      required double amount,
      Value<bool> isCredit,
      Value<String> category,
      Value<String> source,
      Value<bool> isFlaggedFee,
      Value<String> flagReason,
      Value<String?> eventKey,
      Value<bool> isEmiInstallment,
      Value<DateTime> createdAt,
    });
typedef $$CardTransactionsTableUpdateCompanionBuilder =
    CardTransactionsCompanion Function({
      Value<int> id,
      Value<int> cardId,
      Value<int?> statementId,
      Value<DateTime> txDate,
      Value<String> merchant,
      Value<double> amount,
      Value<bool> isCredit,
      Value<String> category,
      Value<String> source,
      Value<bool> isFlaggedFee,
      Value<String> flagReason,
      Value<String?> eventKey,
      Value<bool> isEmiInstallment,
      Value<DateTime> createdAt,
    });

final class $$CardTransactionsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $CardTransactionsTable,
          CardTransactionEntry
        > {
  $$CardTransactionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CreditCardsTable _cardIdTable(_$AppDatabase db) => db.creditCards
      .createAlias('card_transactions__card_id__credit_cards__id');

  $$CreditCardsTableProcessedTableManager get cardId {
    final $_column = $_itemColumn<int>('card_id')!;

    final manager = $$CreditCardsTableTableManager(
      $_db,
      $_db.creditCards,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cardIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $StatementsTable _statementIdTable(_$AppDatabase db) => db.statements
      .createAlias('card_transactions__statement_id__statements__id');

  $$StatementsTableProcessedTableManager? get statementId {
    final $_column = $_itemColumn<int>('statement_id');
    if ($_column == null) return null;
    final manager = $$StatementsTableTableManager(
      $_db,
      $_db.statements,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_statementIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CardTransactionsTableFilterComposer
    extends Composer<_$AppDatabase, $CardTransactionsTable> {
  $$CardTransactionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get txDate => $composableBuilder(
    column: $table.txDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get merchant => $composableBuilder(
    column: $table.merchant,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<double, double, int> get amount =>
      $composableBuilder(
        column: $table.amount,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<bool> get isCredit => $composableBuilder(
    column: $table.isCredit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFlaggedFee => $composableBuilder(
    column: $table.isFlaggedFee,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get flagReason => $composableBuilder(
    column: $table.flagReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eventKey => $composableBuilder(
    column: $table.eventKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isEmiInstallment => $composableBuilder(
    column: $table.isEmiInstallment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CreditCardsTableFilterComposer get cardId {
    final $$CreditCardsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableFilterComposer(
            $db: $db,
            $table: $db.creditCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StatementsTableFilterComposer get statementId {
    final $$StatementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.statementId,
      referencedTable: $db.statements,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StatementsTableFilterComposer(
            $db: $db,
            $table: $db.statements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CardTransactionsTableOrderingComposer
    extends Composer<_$AppDatabase, $CardTransactionsTable> {
  $$CardTransactionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get txDate => $composableBuilder(
    column: $table.txDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get merchant => $composableBuilder(
    column: $table.merchant,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCredit => $composableBuilder(
    column: $table.isCredit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFlaggedFee => $composableBuilder(
    column: $table.isFlaggedFee,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get flagReason => $composableBuilder(
    column: $table.flagReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventKey => $composableBuilder(
    column: $table.eventKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isEmiInstallment => $composableBuilder(
    column: $table.isEmiInstallment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CreditCardsTableOrderingComposer get cardId {
    final $$CreditCardsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableOrderingComposer(
            $db: $db,
            $table: $db.creditCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StatementsTableOrderingComposer get statementId {
    final $$StatementsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.statementId,
      referencedTable: $db.statements,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StatementsTableOrderingComposer(
            $db: $db,
            $table: $db.statements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CardTransactionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CardTransactionsTable> {
  $$CardTransactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get txDate =>
      $composableBuilder(column: $table.txDate, builder: (column) => column);

  GeneratedColumn<String> get merchant =>
      $composableBuilder(column: $table.merchant, builder: (column) => column);

  GeneratedColumnWithTypeConverter<double, int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<bool> get isCredit =>
      $composableBuilder(column: $table.isCredit, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<bool> get isFlaggedFee => $composableBuilder(
    column: $table.isFlaggedFee,
    builder: (column) => column,
  );

  GeneratedColumn<String> get flagReason => $composableBuilder(
    column: $table.flagReason,
    builder: (column) => column,
  );

  GeneratedColumn<String> get eventKey =>
      $composableBuilder(column: $table.eventKey, builder: (column) => column);

  GeneratedColumn<bool> get isEmiInstallment => $composableBuilder(
    column: $table.isEmiInstallment,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$CreditCardsTableAnnotationComposer get cardId {
    final $$CreditCardsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableAnnotationComposer(
            $db: $db,
            $table: $db.creditCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StatementsTableAnnotationComposer get statementId {
    final $$StatementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.statementId,
      referencedTable: $db.statements,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StatementsTableAnnotationComposer(
            $db: $db,
            $table: $db.statements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CardTransactionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CardTransactionsTable,
          CardTransactionEntry,
          $$CardTransactionsTableFilterComposer,
          $$CardTransactionsTableOrderingComposer,
          $$CardTransactionsTableAnnotationComposer,
          $$CardTransactionsTableCreateCompanionBuilder,
          $$CardTransactionsTableUpdateCompanionBuilder,
          (CardTransactionEntry, $$CardTransactionsTableReferences),
          CardTransactionEntry,
          PrefetchHooks Function({bool cardId, bool statementId})
        > {
  $$CardTransactionsTableTableManager(
    _$AppDatabase db,
    $CardTransactionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CardTransactionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CardTransactionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CardTransactionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> cardId = const Value.absent(),
                Value<int?> statementId = const Value.absent(),
                Value<DateTime> txDate = const Value.absent(),
                Value<String> merchant = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<bool> isCredit = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<bool> isFlaggedFee = const Value.absent(),
                Value<String> flagReason = const Value.absent(),
                Value<String?> eventKey = const Value.absent(),
                Value<bool> isEmiInstallment = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => CardTransactionsCompanion(
                id: id,
                cardId: cardId,
                statementId: statementId,
                txDate: txDate,
                merchant: merchant,
                amount: amount,
                isCredit: isCredit,
                category: category,
                source: source,
                isFlaggedFee: isFlaggedFee,
                flagReason: flagReason,
                eventKey: eventKey,
                isEmiInstallment: isEmiInstallment,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int cardId,
                Value<int?> statementId = const Value.absent(),
                required DateTime txDate,
                required String merchant,
                required double amount,
                Value<bool> isCredit = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<bool> isFlaggedFee = const Value.absent(),
                Value<String> flagReason = const Value.absent(),
                Value<String?> eventKey = const Value.absent(),
                Value<bool> isEmiInstallment = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => CardTransactionsCompanion.insert(
                id: id,
                cardId: cardId,
                statementId: statementId,
                txDate: txDate,
                merchant: merchant,
                amount: amount,
                isCredit: isCredit,
                category: category,
                source: source,
                isFlaggedFee: isFlaggedFee,
                flagReason: flagReason,
                eventKey: eventKey,
                isEmiInstallment: isEmiInstallment,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CardTransactionsTable, CardTransactionEntry>(
                    table,
                  ),
                  $$CardTransactionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({cardId = false, statementId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (cardId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.cardId,
                        referencedTable: $$CardTransactionsTableReferences
                            ._cardIdTable(db),
                        referencedColumn: $$CardTransactionsTableReferences
                            ._cardIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (statementId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.statementId,
                        referencedTable: $$CardTransactionsTableReferences
                            ._statementIdTable(db),
                        referencedColumn: $$CardTransactionsTableReferences
                            ._statementIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$CardTransactionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CardTransactionsTable,
      CardTransactionEntry,
      $$CardTransactionsTableFilterComposer,
      $$CardTransactionsTableOrderingComposer,
      $$CardTransactionsTableAnnotationComposer,
      $$CardTransactionsTableCreateCompanionBuilder,
      $$CardTransactionsTableUpdateCompanionBuilder,
      (CardTransactionEntry, $$CardTransactionsTableReferences),
      CardTransactionEntry,
      PrefetchHooks Function({bool cardId, bool statementId})
    >;
typedef $$SmsSyncCheckpointsTableCreateCompanionBuilder =
    SmsSyncCheckpointsCompanion Function({
      Value<int> id,
      Value<int> lastSmsDateMs,
      Value<int> lastSmsId,
      Value<DateTime> updatedAt,
    });
typedef $$SmsSyncCheckpointsTableUpdateCompanionBuilder =
    SmsSyncCheckpointsCompanion Function({
      Value<int> id,
      Value<int> lastSmsDateMs,
      Value<int> lastSmsId,
      Value<DateTime> updatedAt,
    });

class $$SmsSyncCheckpointsTableFilterComposer
    extends Composer<_$AppDatabase, $SmsSyncCheckpointsTable> {
  $$SmsSyncCheckpointsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastSmsDateMs => $composableBuilder(
    column: $table.lastSmsDateMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastSmsId => $composableBuilder(
    column: $table.lastSmsId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SmsSyncCheckpointsTableOrderingComposer
    extends Composer<_$AppDatabase, $SmsSyncCheckpointsTable> {
  $$SmsSyncCheckpointsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastSmsDateMs => $composableBuilder(
    column: $table.lastSmsDateMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastSmsId => $composableBuilder(
    column: $table.lastSmsId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SmsSyncCheckpointsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SmsSyncCheckpointsTable> {
  $$SmsSyncCheckpointsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get lastSmsDateMs => $composableBuilder(
    column: $table.lastSmsDateMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastSmsId =>
      $composableBuilder(column: $table.lastSmsId, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SmsSyncCheckpointsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SmsSyncCheckpointsTable,
          SmsSyncCheckpointEntry,
          $$SmsSyncCheckpointsTableFilterComposer,
          $$SmsSyncCheckpointsTableOrderingComposer,
          $$SmsSyncCheckpointsTableAnnotationComposer,
          $$SmsSyncCheckpointsTableCreateCompanionBuilder,
          $$SmsSyncCheckpointsTableUpdateCompanionBuilder,
          (
            SmsSyncCheckpointEntry,
            BaseReferences<
              _$AppDatabase,
              $SmsSyncCheckpointsTable,
              SmsSyncCheckpointEntry
            >,
          ),
          SmsSyncCheckpointEntry,
          PrefetchHooks Function()
        > {
  $$SmsSyncCheckpointsTableTableManager(
    _$AppDatabase db,
    $SmsSyncCheckpointsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SmsSyncCheckpointsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SmsSyncCheckpointsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SmsSyncCheckpointsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> lastSmsDateMs = const Value.absent(),
                Value<int> lastSmsId = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => SmsSyncCheckpointsCompanion(
                id: id,
                lastSmsDateMs: lastSmsDateMs,
                lastSmsId: lastSmsId,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> lastSmsDateMs = const Value.absent(),
                Value<int> lastSmsId = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => SmsSyncCheckpointsCompanion.insert(
                id: id,
                lastSmsDateMs: lastSmsDateMs,
                lastSmsId: lastSmsId,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SmsSyncCheckpointsTable, SmsSyncCheckpointEntry>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $SmsSyncCheckpointsTable,
                    SmsSyncCheckpointEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SmsSyncCheckpointsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SmsSyncCheckpointsTable,
      SmsSyncCheckpointEntry,
      $$SmsSyncCheckpointsTableFilterComposer,
      $$SmsSyncCheckpointsTableOrderingComposer,
      $$SmsSyncCheckpointsTableAnnotationComposer,
      $$SmsSyncCheckpointsTableCreateCompanionBuilder,
      $$SmsSyncCheckpointsTableUpdateCompanionBuilder,
      (
        SmsSyncCheckpointEntry,
        BaseReferences<
          _$AppDatabase,
          $SmsSyncCheckpointsTable,
          SmsSyncCheckpointEntry
        >,
      ),
      SmsSyncCheckpointEntry,
      PrefetchHooks Function()
    >;
typedef $$ProcessedSmsKeysTableCreateCompanionBuilder =
    ProcessedSmsKeysCompanion Function({
      Value<int> id,
      required String dedupeKey,
      Value<int?> cardId,
      Value<DateTime?> cycleDate,
      required String status,
      Value<int> smsDateMs,
      Value<DateTime> updatedAt,
    });
typedef $$ProcessedSmsKeysTableUpdateCompanionBuilder =
    ProcessedSmsKeysCompanion Function({
      Value<int> id,
      Value<String> dedupeKey,
      Value<int?> cardId,
      Value<DateTime?> cycleDate,
      Value<String> status,
      Value<int> smsDateMs,
      Value<DateTime> updatedAt,
    });

final class $$ProcessedSmsKeysTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ProcessedSmsKeysTable,
          ProcessedSmsKeyEntry
        > {
  $$ProcessedSmsKeysTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CreditCardsTable _cardIdTable(_$AppDatabase db) => db.creditCards
      .createAlias('processed_sms_keys__card_id__credit_cards__id');

  $$CreditCardsTableProcessedTableManager? get cardId {
    final $_column = $_itemColumn<int>('card_id');
    if ($_column == null) return null;
    final manager = $$CreditCardsTableTableManager(
      $_db,
      $_db.creditCards,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cardIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ProcessedSmsKeysTableFilterComposer
    extends Composer<_$AppDatabase, $ProcessedSmsKeysTable> {
  $$ProcessedSmsKeysTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dedupeKey => $composableBuilder(
    column: $table.dedupeKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get cycleDate => $composableBuilder(
    column: $table.cycleDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get smsDateMs => $composableBuilder(
    column: $table.smsDateMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CreditCardsTableFilterComposer get cardId {
    final $$CreditCardsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableFilterComposer(
            $db: $db,
            $table: $db.creditCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProcessedSmsKeysTableOrderingComposer
    extends Composer<_$AppDatabase, $ProcessedSmsKeysTable> {
  $$ProcessedSmsKeysTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dedupeKey => $composableBuilder(
    column: $table.dedupeKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get cycleDate => $composableBuilder(
    column: $table.cycleDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get smsDateMs => $composableBuilder(
    column: $table.smsDateMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CreditCardsTableOrderingComposer get cardId {
    final $$CreditCardsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableOrderingComposer(
            $db: $db,
            $table: $db.creditCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProcessedSmsKeysTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProcessedSmsKeysTable> {
  $$ProcessedSmsKeysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get dedupeKey =>
      $composableBuilder(column: $table.dedupeKey, builder: (column) => column);

  GeneratedColumn<DateTime> get cycleDate =>
      $composableBuilder(column: $table.cycleDate, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get smsDateMs =>
      $composableBuilder(column: $table.smsDateMs, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$CreditCardsTableAnnotationComposer get cardId {
    final $$CreditCardsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableAnnotationComposer(
            $db: $db,
            $table: $db.creditCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProcessedSmsKeysTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProcessedSmsKeysTable,
          ProcessedSmsKeyEntry,
          $$ProcessedSmsKeysTableFilterComposer,
          $$ProcessedSmsKeysTableOrderingComposer,
          $$ProcessedSmsKeysTableAnnotationComposer,
          $$ProcessedSmsKeysTableCreateCompanionBuilder,
          $$ProcessedSmsKeysTableUpdateCompanionBuilder,
          (ProcessedSmsKeyEntry, $$ProcessedSmsKeysTableReferences),
          ProcessedSmsKeyEntry,
          PrefetchHooks Function({bool cardId})
        > {
  $$ProcessedSmsKeysTableTableManager(
    _$AppDatabase db,
    $ProcessedSmsKeysTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProcessedSmsKeysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProcessedSmsKeysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProcessedSmsKeysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> dedupeKey = const Value.absent(),
                Value<int?> cardId = const Value.absent(),
                Value<DateTime?> cycleDate = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> smsDateMs = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ProcessedSmsKeysCompanion(
                id: id,
                dedupeKey: dedupeKey,
                cardId: cardId,
                cycleDate: cycleDate,
                status: status,
                smsDateMs: smsDateMs,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String dedupeKey,
                Value<int?> cardId = const Value.absent(),
                Value<DateTime?> cycleDate = const Value.absent(),
                required String status,
                Value<int> smsDateMs = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ProcessedSmsKeysCompanion.insert(
                id: id,
                dedupeKey: dedupeKey,
                cardId: cardId,
                cycleDate: cycleDate,
                status: status,
                smsDateMs: smsDateMs,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProcessedSmsKeysTable, ProcessedSmsKeyEntry>(
                    table,
                  ),
                  $$ProcessedSmsKeysTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({cardId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (cardId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.cardId,
                        referencedTable: $$ProcessedSmsKeysTableReferences
                            ._cardIdTable(db),
                        referencedColumn: $$ProcessedSmsKeysTableReferences
                            ._cardIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ProcessedSmsKeysTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProcessedSmsKeysTable,
      ProcessedSmsKeyEntry,
      $$ProcessedSmsKeysTableFilterComposer,
      $$ProcessedSmsKeysTableOrderingComposer,
      $$ProcessedSmsKeysTableAnnotationComposer,
      $$ProcessedSmsKeysTableCreateCompanionBuilder,
      $$ProcessedSmsKeysTableUpdateCompanionBuilder,
      (ProcessedSmsKeyEntry, $$ProcessedSmsKeysTableReferences),
      ProcessedSmsKeyEntry,
      PrefetchHooks Function({bool cardId})
    >;
typedef $$ProcessedImapUidsTableCreateCompanionBuilder =
    ProcessedImapUidsCompanion Function({
      Value<int> id,
      required String scopeHash,
      required int uid,
      required String status,
      Value<DateTime> processedAt,
    });
typedef $$ProcessedImapUidsTableUpdateCompanionBuilder =
    ProcessedImapUidsCompanion Function({
      Value<int> id,
      Value<String> scopeHash,
      Value<int> uid,
      Value<String> status,
      Value<DateTime> processedAt,
    });

class $$ProcessedImapUidsTableFilterComposer
    extends Composer<_$AppDatabase, $ProcessedImapUidsTable> {
  $$ProcessedImapUidsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scopeHash => $composableBuilder(
    column: $table.scopeHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get processedAt => $composableBuilder(
    column: $table.processedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProcessedImapUidsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProcessedImapUidsTable> {
  $$ProcessedImapUidsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scopeHash => $composableBuilder(
    column: $table.scopeHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get processedAt => $composableBuilder(
    column: $table.processedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProcessedImapUidsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProcessedImapUidsTable> {
  $$ProcessedImapUidsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get scopeHash =>
      $composableBuilder(column: $table.scopeHash, builder: (column) => column);

  GeneratedColumn<int> get uid =>
      $composableBuilder(column: $table.uid, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get processedAt => $composableBuilder(
    column: $table.processedAt,
    builder: (column) => column,
  );
}

class $$ProcessedImapUidsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProcessedImapUidsTable,
          ProcessedImapUidEntry,
          $$ProcessedImapUidsTableFilterComposer,
          $$ProcessedImapUidsTableOrderingComposer,
          $$ProcessedImapUidsTableAnnotationComposer,
          $$ProcessedImapUidsTableCreateCompanionBuilder,
          $$ProcessedImapUidsTableUpdateCompanionBuilder,
          (
            ProcessedImapUidEntry,
            BaseReferences<
              _$AppDatabase,
              $ProcessedImapUidsTable,
              ProcessedImapUidEntry
            >,
          ),
          ProcessedImapUidEntry,
          PrefetchHooks Function()
        > {
  $$ProcessedImapUidsTableTableManager(
    _$AppDatabase db,
    $ProcessedImapUidsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProcessedImapUidsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProcessedImapUidsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProcessedImapUidsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> scopeHash = const Value.absent(),
                Value<int> uid = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime> processedAt = const Value.absent(),
              }) => ProcessedImapUidsCompanion(
                id: id,
                scopeHash: scopeHash,
                uid: uid,
                status: status,
                processedAt: processedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String scopeHash,
                required int uid,
                required String status,
                Value<DateTime> processedAt = const Value.absent(),
              }) => ProcessedImapUidsCompanion.insert(
                id: id,
                scopeHash: scopeHash,
                uid: uid,
                status: status,
                processedAt: processedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProcessedImapUidsTable, ProcessedImapUidEntry>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $ProcessedImapUidsTable,
                    ProcessedImapUidEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProcessedImapUidsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProcessedImapUidsTable,
      ProcessedImapUidEntry,
      $$ProcessedImapUidsTableFilterComposer,
      $$ProcessedImapUidsTableOrderingComposer,
      $$ProcessedImapUidsTableAnnotationComposer,
      $$ProcessedImapUidsTableCreateCompanionBuilder,
      $$ProcessedImapUidsTableUpdateCompanionBuilder,
      (
        ProcessedImapUidEntry,
        BaseReferences<
          _$AppDatabase,
          $ProcessedImapUidsTable,
          ProcessedImapUidEntry
        >,
      ),
      ProcessedImapUidEntry,
      PrefetchHooks Function()
    >;
typedef $$CardBillingCyclesTableCreateCompanionBuilder =
    CardBillingCyclesCompanion Function({
      required int cardId,
      required DateTime statementDate,
      required DateTime dueDate,
      required int billedPaise,
      required int minimumPaise,
      required String source,
      Value<bool> needsReview,
      Value<int> rowid,
    });
typedef $$CardBillingCyclesTableUpdateCompanionBuilder =
    CardBillingCyclesCompanion Function({
      Value<int> cardId,
      Value<DateTime> statementDate,
      Value<DateTime> dueDate,
      Value<int> billedPaise,
      Value<int> minimumPaise,
      Value<String> source,
      Value<bool> needsReview,
      Value<int> rowid,
    });

final class $$CardBillingCyclesTableReferences
    extends
        BaseReferences<_$AppDatabase, $CardBillingCyclesTable, BillingEntry> {
  $$CardBillingCyclesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CreditCardsTable _cardIdTable(_$AppDatabase db) => db.creditCards
      .createAlias('card_billing_cycles__card_id__credit_cards__id');

  $$CreditCardsTableProcessedTableManager get cardId {
    final $_column = $_itemColumn<int>('card_id')!;

    final manager = $$CreditCardsTableTableManager(
      $_db,
      $_db.creditCards,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cardIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CardBillingCyclesTableFilterComposer
    extends Composer<_$AppDatabase, $CardBillingCyclesTable> {
  $$CardBillingCyclesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get statementDate => $composableBuilder(
    column: $table.statementDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get billedPaise => $composableBuilder(
    column: $table.billedPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minimumPaise => $composableBuilder(
    column: $table.minimumPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get needsReview => $composableBuilder(
    column: $table.needsReview,
    builder: (column) => ColumnFilters(column),
  );

  $$CreditCardsTableFilterComposer get cardId {
    final $$CreditCardsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableFilterComposer(
            $db: $db,
            $table: $db.creditCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CardBillingCyclesTableOrderingComposer
    extends Composer<_$AppDatabase, $CardBillingCyclesTable> {
  $$CardBillingCyclesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get statementDate => $composableBuilder(
    column: $table.statementDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get billedPaise => $composableBuilder(
    column: $table.billedPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minimumPaise => $composableBuilder(
    column: $table.minimumPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get needsReview => $composableBuilder(
    column: $table.needsReview,
    builder: (column) => ColumnOrderings(column),
  );

  $$CreditCardsTableOrderingComposer get cardId {
    final $$CreditCardsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableOrderingComposer(
            $db: $db,
            $table: $db.creditCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CardBillingCyclesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CardBillingCyclesTable> {
  $$CardBillingCyclesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get statementDate => $composableBuilder(
    column: $table.statementDate,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => column);

  GeneratedColumn<int> get billedPaise => $composableBuilder(
    column: $table.billedPaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get minimumPaise => $composableBuilder(
    column: $table.minimumPaise,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<bool> get needsReview => $composableBuilder(
    column: $table.needsReview,
    builder: (column) => column,
  );

  $$CreditCardsTableAnnotationComposer get cardId {
    final $$CreditCardsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableAnnotationComposer(
            $db: $db,
            $table: $db.creditCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CardBillingCyclesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CardBillingCyclesTable,
          BillingEntry,
          $$CardBillingCyclesTableFilterComposer,
          $$CardBillingCyclesTableOrderingComposer,
          $$CardBillingCyclesTableAnnotationComposer,
          $$CardBillingCyclesTableCreateCompanionBuilder,
          $$CardBillingCyclesTableUpdateCompanionBuilder,
          (BillingEntry, $$CardBillingCyclesTableReferences),
          BillingEntry,
          PrefetchHooks Function({bool cardId})
        > {
  $$CardBillingCyclesTableTableManager(
    _$AppDatabase db,
    $CardBillingCyclesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CardBillingCyclesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CardBillingCyclesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CardBillingCyclesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> cardId = const Value.absent(),
                Value<DateTime> statementDate = const Value.absent(),
                Value<DateTime> dueDate = const Value.absent(),
                Value<int> billedPaise = const Value.absent(),
                Value<int> minimumPaise = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<bool> needsReview = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CardBillingCyclesCompanion(
                cardId: cardId,
                statementDate: statementDate,
                dueDate: dueDate,
                billedPaise: billedPaise,
                minimumPaise: minimumPaise,
                source: source,
                needsReview: needsReview,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int cardId,
                required DateTime statementDate,
                required DateTime dueDate,
                required int billedPaise,
                required int minimumPaise,
                required String source,
                Value<bool> needsReview = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CardBillingCyclesCompanion.insert(
                cardId: cardId,
                statementDate: statementDate,
                dueDate: dueDate,
                billedPaise: billedPaise,
                minimumPaise: minimumPaise,
                source: source,
                needsReview: needsReview,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CardBillingCyclesTable, BillingEntry>(table),
                  $$CardBillingCyclesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({cardId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (cardId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.cardId,
                        referencedTable: $$CardBillingCyclesTableReferences
                            ._cardIdTable(db),
                        referencedColumn: $$CardBillingCyclesTableReferences
                            ._cardIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$CardBillingCyclesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CardBillingCyclesTable,
      BillingEntry,
      $$CardBillingCyclesTableFilterComposer,
      $$CardBillingCyclesTableOrderingComposer,
      $$CardBillingCyclesTableAnnotationComposer,
      $$CardBillingCyclesTableCreateCompanionBuilder,
      $$CardBillingCyclesTableUpdateCompanionBuilder,
      (BillingEntry, $$CardBillingCyclesTableReferences),
      BillingEntry,
      PrefetchHooks Function({bool cardId})
    >;
typedef $$SyncReviewItemsTableCreateCompanionBuilder =
    SyncReviewItemsCompanion Function({
      required String digest,
      required String payload,
      Value<int> rowid,
    });
typedef $$SyncReviewItemsTableUpdateCompanionBuilder =
    SyncReviewItemsCompanion Function({
      Value<String> digest,
      Value<String> payload,
      Value<int> rowid,
    });

class $$SyncReviewItemsTableFilterComposer
    extends Composer<_$AppDatabase, $SyncReviewItemsTable> {
  $$SyncReviewItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get digest => $composableBuilder(
    column: $table.digest,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncReviewItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncReviewItemsTable> {
  $$SyncReviewItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get digest => $composableBuilder(
    column: $table.digest,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncReviewItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncReviewItemsTable> {
  $$SyncReviewItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get digest =>
      $composableBuilder(column: $table.digest, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);
}

class $$SyncReviewItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncReviewItemsTable,
          ReviewEntry,
          $$SyncReviewItemsTableFilterComposer,
          $$SyncReviewItemsTableOrderingComposer,
          $$SyncReviewItemsTableAnnotationComposer,
          $$SyncReviewItemsTableCreateCompanionBuilder,
          $$SyncReviewItemsTableUpdateCompanionBuilder,
          (
            ReviewEntry,
            BaseReferences<_$AppDatabase, $SyncReviewItemsTable, ReviewEntry>,
          ),
          ReviewEntry,
          PrefetchHooks Function()
        > {
  $$SyncReviewItemsTableTableManager(
    _$AppDatabase db,
    $SyncReviewItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncReviewItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncReviewItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncReviewItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> digest = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncReviewItemsCompanion(
                digest: digest,
                payload: payload,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String digest,
                required String payload,
                Value<int> rowid = const Value.absent(),
              }) => SyncReviewItemsCompanion.insert(
                digest: digest,
                payload: payload,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncReviewItemsTable, ReviewEntry>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SyncReviewItemsTable,
                    ReviewEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncReviewItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncReviewItemsTable,
      ReviewEntry,
      $$SyncReviewItemsTableFilterComposer,
      $$SyncReviewItemsTableOrderingComposer,
      $$SyncReviewItemsTableAnnotationComposer,
      $$SyncReviewItemsTableCreateCompanionBuilder,
      $$SyncReviewItemsTableUpdateCompanionBuilder,
      (
        ReviewEntry,
        BaseReferences<_$AppDatabase, $SyncReviewItemsTable, ReviewEntry>,
      ),
      ReviewEntry,
      PrefetchHooks Function()
    >;
typedef $$StandardRecordsTableCreateCompanionBuilder =
    StandardRecordsCompanion Function({
      required String kind,
      required String token,
      Value<String> owner,
      required DateTime at,
      Value<int?> paise,
      Value<String> status,
      Value<String> payload,
      Value<int> rowid,
    });
typedef $$StandardRecordsTableUpdateCompanionBuilder =
    StandardRecordsCompanion Function({
      Value<String> kind,
      Value<String> token,
      Value<String> owner,
      Value<DateTime> at,
      Value<int?> paise,
      Value<String> status,
      Value<String> payload,
      Value<int> rowid,
    });

class $$StandardRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $StandardRecordsTable> {
  $$StandardRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get token => $composableBuilder(
    column: $table.token,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get paise => $composableBuilder(
    column: $table.paise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StandardRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $StandardRecordsTable> {
  $$StandardRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get token => $composableBuilder(
    column: $table.token,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get paise => $composableBuilder(
    column: $table.paise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StandardRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StandardRecordsTable> {
  $$StandardRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get token =>
      $composableBuilder(column: $table.token, builder: (column) => column);

  GeneratedColumn<String> get owner =>
      $composableBuilder(column: $table.owner, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<int> get paise =>
      $composableBuilder(column: $table.paise, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);
}

class $$StandardRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StandardRecordsTable,
          StandardRow,
          $$StandardRecordsTableFilterComposer,
          $$StandardRecordsTableOrderingComposer,
          $$StandardRecordsTableAnnotationComposer,
          $$StandardRecordsTableCreateCompanionBuilder,
          $$StandardRecordsTableUpdateCompanionBuilder,
          (
            StandardRow,
            BaseReferences<_$AppDatabase, $StandardRecordsTable, StandardRow>,
          ),
          StandardRow,
          PrefetchHooks Function()
        > {
  $$StandardRecordsTableTableManager(
    _$AppDatabase db,
    $StandardRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StandardRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StandardRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StandardRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> kind = const Value.absent(),
                Value<String> token = const Value.absent(),
                Value<String> owner = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<int?> paise = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StandardRecordsCompanion(
                kind: kind,
                token: token,
                owner: owner,
                at: at,
                paise: paise,
                status: status,
                payload: payload,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String kind,
                required String token,
                Value<String> owner = const Value.absent(),
                required DateTime at,
                Value<int?> paise = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StandardRecordsCompanion.insert(
                kind: kind,
                token: token,
                owner: owner,
                at: at,
                paise: paise,
                status: status,
                payload: payload,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StandardRecordsTable, StandardRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $StandardRecordsTable,
                    StandardRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StandardRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StandardRecordsTable,
      StandardRow,
      $$StandardRecordsTableFilterComposer,
      $$StandardRecordsTableOrderingComposer,
      $$StandardRecordsTableAnnotationComposer,
      $$StandardRecordsTableCreateCompanionBuilder,
      $$StandardRecordsTableUpdateCompanionBuilder,
      (
        StandardRow,
        BaseReferences<_$AppDatabase, $StandardRecordsTable, StandardRow>,
      ),
      StandardRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$BankAccountsTableTableManager get bankAccounts =>
      $$BankAccountsTableTableManager(_db, _db.bankAccounts);
  $$CreditCardsTableTableManager get creditCards =>
      $$CreditCardsTableTableManager(_db, _db.creditCards);
  $$BankTransactionsTableTableManager get bankTransactions =>
      $$BankTransactionsTableTableManager(_db, _db.bankTransactions);
  $$LoansTableTableManager get loans =>
      $$LoansTableTableManager(_db, _db.loans);
  $$PaymentHistoryTableTableManager get paymentHistory =>
      $$PaymentHistoryTableTableManager(_db, _db.paymentHistory);
  $$StatementsTableTableManager get statements =>
      $$StatementsTableTableManager(_db, _db.statements);
  $$StatementTransactionsTableTableManager get statementTransactions =>
      $$StatementTransactionsTableTableManager(_db, _db.statementTransactions);
  $$CardTransactionsTableTableManager get cardTransactions =>
      $$CardTransactionsTableTableManager(_db, _db.cardTransactions);
  $$SmsSyncCheckpointsTableTableManager get smsSyncCheckpoints =>
      $$SmsSyncCheckpointsTableTableManager(_db, _db.smsSyncCheckpoints);
  $$ProcessedSmsKeysTableTableManager get processedSmsKeys =>
      $$ProcessedSmsKeysTableTableManager(_db, _db.processedSmsKeys);
  $$ProcessedImapUidsTableTableManager get processedImapUids =>
      $$ProcessedImapUidsTableTableManager(_db, _db.processedImapUids);
  $$CardBillingCyclesTableTableManager get cardBillingCycles =>
      $$CardBillingCyclesTableTableManager(_db, _db.cardBillingCycles);
  $$SyncReviewItemsTableTableManager get syncReviewItems =>
      $$SyncReviewItemsTableTableManager(_db, _db.syncReviewItems);
  $$StandardRecordsTableTableManager get standardRecords =>
      $$StandardRecordsTableTableManager(_db, _db.standardRecords);
}

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CreditCardsTable extends CreditCards
    with TableInfo<$CreditCardsTable, CreditCardEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CreditCardsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _creditLimitMeta = const VerificationMeta(
    'creditLimit',
  );
  @override
  late final GeneratedColumn<double> creditLimit = GeneratedColumn<double>(
    'credit_limit',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _availableLimitMeta = const VerificationMeta(
    'availableLimit',
  );
  @override
  late final GeneratedColumn<double> availableLimit = GeneratedColumn<double>(
    'available_limit',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cashLimitMeta = const VerificationMeta(
    'cashLimit',
  );
  @override
  late final GeneratedColumn<double> cashLimit = GeneratedColumn<double>(
    'cash_limit',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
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
  static const VerificationMeta _totalDueMeta = const VerificationMeta(
    'totalDue',
  );
  @override
  late final GeneratedColumn<double> totalDue = GeneratedColumn<double>(
    'total_due',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _minDueMeta = const VerificationMeta('minDue');
  @override
  late final GeneratedColumn<double> minDue = GeneratedColumn<double>(
    'min_due',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _paidAmountMeta = const VerificationMeta(
    'paidAmount',
  );
  @override
  late final GeneratedColumn<double> paidAmount = GeneratedColumn<double>(
    'paid_amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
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
    if (data.containsKey('credit_limit')) {
      context.handle(
        _creditLimitMeta,
        creditLimit.isAcceptableOrUnknown(
          data['credit_limit']!,
          _creditLimitMeta,
        ),
      );
    }
    if (data.containsKey('available_limit')) {
      context.handle(
        _availableLimitMeta,
        availableLimit.isAcceptableOrUnknown(
          data['available_limit']!,
          _availableLimitMeta,
        ),
      );
    }
    if (data.containsKey('cash_limit')) {
      context.handle(
        _cashLimitMeta,
        cashLimit.isAcceptableOrUnknown(data['cash_limit']!, _cashLimitMeta),
      );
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
    if (data.containsKey('total_due')) {
      context.handle(
        _totalDueMeta,
        totalDue.isAcceptableOrUnknown(data['total_due']!, _totalDueMeta),
      );
    }
    if (data.containsKey('min_due')) {
      context.handle(
        _minDueMeta,
        minDue.isAcceptableOrUnknown(data['min_due']!, _minDueMeta),
      );
    }
    if (data.containsKey('paid_amount')) {
      context.handle(
        _paidAmountMeta,
        paidAmount.isAcceptableOrUnknown(data['paid_amount']!, _paidAmountMeta),
      );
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
      creditLimit: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}credit_limit'],
      )!,
      availableLimit: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}available_limit'],
      ),
      cashLimit: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cash_limit'],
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
      totalDue: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_due'],
      )!,
      minDue: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}min_due'],
      )!,
      paidAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}paid_amount'],
      )!,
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
}

class CreditCardEntry extends DataClass implements Insertable<CreditCardEntry> {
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
  final DateTime createdAt;
  const CreditCardEntry({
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
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['bank_name'] = Variable<String>(bankName);
    map['card_name'] = Variable<String>(cardName);
    map['network'] = Variable<String>(network);
    map['last4'] = Variable<String>(last4);
    map['credit_limit'] = Variable<double>(creditLimit);
    if (!nullToAbsent || availableLimit != null) {
      map['available_limit'] = Variable<double>(availableLimit);
    }
    if (!nullToAbsent || cashLimit != null) {
      map['cash_limit'] = Variable<double>(cashLimit);
    }
    if (!nullToAbsent || limitUpdatedAt != null) {
      map['limit_updated_at'] = Variable<DateTime>(limitUpdatedAt);
    }
    map['statement_day'] = Variable<int>(statementDay);
    map['due_day'] = Variable<int>(dueDay);
    map['total_due'] = Variable<double>(totalDue);
    map['min_due'] = Variable<double>(minDue);
    map['paid_amount'] = Variable<double>(paidAmount);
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
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  CreditCardsCompanion toCompanion(bool nullToAbsent) {
    return CreditCardsCompanion(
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
      createdAt: Value(createdAt),
    );
  }

  factory CreditCardEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CreditCardEntry(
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
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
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
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  CreditCardEntry copyWith({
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
    DateTime? createdAt,
  }) => CreditCardEntry(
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
    createdAt: createdAt ?? this.createdAt,
  );
  CreditCardEntry copyWithCompanion(CreditCardsCompanion data) {
    return CreditCardEntry(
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
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CreditCardEntry(')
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
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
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
    createdAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CreditCardEntry &&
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
          other.createdAt == this.createdAt);
}

class CreditCardsCompanion extends UpdateCompanion<CreditCardEntry> {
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
  final Value<DateTime> createdAt;
  const CreditCardsCompanion({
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
    this.createdAt = const Value.absent(),
  });
  CreditCardsCompanion.insert({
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
    this.createdAt = const Value.absent(),
  }) : bankName = Value(bankName),
       cardName = Value(cardName),
       last4 = Value(last4),
       statementDay = Value(statementDay),
       dueDay = Value(dueDay);
  static Insertable<CreditCardEntry> custom({
    Expression<int>? id,
    Expression<String>? bankName,
    Expression<String>? cardName,
    Expression<String>? network,
    Expression<String>? last4,
    Expression<double>? creditLimit,
    Expression<double>? availableLimit,
    Expression<double>? cashLimit,
    Expression<DateTime>? limitUpdatedAt,
    Expression<int>? statementDay,
    Expression<int>? dueDay,
    Expression<double>? totalDue,
    Expression<double>? minDue,
    Expression<double>? paidAmount,
    Expression<bool>? isPaidThisCycle,
    Expression<String>? skinId,
    Expression<int>? sortOrder,
    Expression<String>? pdfPassword,
    Expression<String>? billPayVpa,
    Expression<String>? preferredUpiPackage,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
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
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  CreditCardsCompanion copyWith({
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
    Value<DateTime>? createdAt,
  }) {
    return CreditCardsCompanion(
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
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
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
      map['credit_limit'] = Variable<double>(creditLimit.value);
    }
    if (availableLimit.present) {
      map['available_limit'] = Variable<double>(availableLimit.value);
    }
    if (cashLimit.present) {
      map['cash_limit'] = Variable<double>(cashLimit.value);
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
      map['total_due'] = Variable<double>(totalDue.value);
    }
    if (minDue.present) {
      map['min_due'] = Variable<double>(minDue.value);
    }
    if (paidAmount.present) {
      map['paid_amount'] = Variable<double>(paidAmount.value);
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
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CreditCardsCompanion(')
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
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $BankAccountsTable extends BankAccounts
    with TableInfo<$BankAccountsTable, BankAccountEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BankAccountsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _currentBalanceMeta = const VerificationMeta(
    'currentBalance',
  );
  @override
  late final GeneratedColumn<double> currentBalance = GeneratedColumn<double>(
    'current_balance',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
    id,
    bankName,
    accountNickname,
    accountType,
    last4,
    currentBalance,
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
    if (data.containsKey('current_balance')) {
      context.handle(
        _currentBalanceMeta,
        currentBalance.isAcceptableOrUnknown(
          data['current_balance']!,
          _currentBalanceMeta,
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
      currentBalance: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}current_balance'],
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
}

class BankAccountEntry extends DataClass
    implements Insertable<BankAccountEntry> {
  final int id;
  final String bankName;
  final String accountNickname;
  final String accountType;
  final String last4;
  final double currentBalance;
  final String skinId;
  final DateTime updatedAt;
  const BankAccountEntry({
    required this.id,
    required this.bankName,
    required this.accountNickname,
    required this.accountType,
    required this.last4,
    required this.currentBalance,
    required this.skinId,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['bank_name'] = Variable<String>(bankName);
    map['account_nickname'] = Variable<String>(accountNickname);
    map['account_type'] = Variable<String>(accountType);
    map['last4'] = Variable<String>(last4);
    map['current_balance'] = Variable<double>(currentBalance);
    map['skin_id'] = Variable<String>(skinId);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  BankAccountsCompanion toCompanion(bool nullToAbsent) {
    return BankAccountsCompanion(
      id: Value(id),
      bankName: Value(bankName),
      accountNickname: Value(accountNickname),
      accountType: Value(accountType),
      last4: Value(last4),
      currentBalance: Value(currentBalance),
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
      id: serializer.fromJson<int>(json['id']),
      bankName: serializer.fromJson<String>(json['bankName']),
      accountNickname: serializer.fromJson<String>(json['accountNickname']),
      accountType: serializer.fromJson<String>(json['accountType']),
      last4: serializer.fromJson<String>(json['last4']),
      currentBalance: serializer.fromJson<double>(json['currentBalance']),
      skinId: serializer.fromJson<String>(json['skinId']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'bankName': serializer.toJson<String>(bankName),
      'accountNickname': serializer.toJson<String>(accountNickname),
      'accountType': serializer.toJson<String>(accountType),
      'last4': serializer.toJson<String>(last4),
      'currentBalance': serializer.toJson<double>(currentBalance),
      'skinId': serializer.toJson<String>(skinId),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  BankAccountEntry copyWith({
    int? id,
    String? bankName,
    String? accountNickname,
    String? accountType,
    String? last4,
    double? currentBalance,
    String? skinId,
    DateTime? updatedAt,
  }) => BankAccountEntry(
    id: id ?? this.id,
    bankName: bankName ?? this.bankName,
    accountNickname: accountNickname ?? this.accountNickname,
    accountType: accountType ?? this.accountType,
    last4: last4 ?? this.last4,
    currentBalance: currentBalance ?? this.currentBalance,
    skinId: skinId ?? this.skinId,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  BankAccountEntry copyWithCompanion(BankAccountsCompanion data) {
    return BankAccountEntry(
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
      skinId: data.skinId.present ? data.skinId.value : this.skinId,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BankAccountEntry(')
          ..write('id: $id, ')
          ..write('bankName: $bankName, ')
          ..write('accountNickname: $accountNickname, ')
          ..write('accountType: $accountType, ')
          ..write('last4: $last4, ')
          ..write('currentBalance: $currentBalance, ')
          ..write('skinId: $skinId, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    bankName,
    accountNickname,
    accountType,
    last4,
    currentBalance,
    skinId,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BankAccountEntry &&
          other.id == this.id &&
          other.bankName == this.bankName &&
          other.accountNickname == this.accountNickname &&
          other.accountType == this.accountType &&
          other.last4 == this.last4 &&
          other.currentBalance == this.currentBalance &&
          other.skinId == this.skinId &&
          other.updatedAt == this.updatedAt);
}

class BankAccountsCompanion extends UpdateCompanion<BankAccountEntry> {
  final Value<int> id;
  final Value<String> bankName;
  final Value<String> accountNickname;
  final Value<String> accountType;
  final Value<String> last4;
  final Value<double> currentBalance;
  final Value<String> skinId;
  final Value<DateTime> updatedAt;
  const BankAccountsCompanion({
    this.id = const Value.absent(),
    this.bankName = const Value.absent(),
    this.accountNickname = const Value.absent(),
    this.accountType = const Value.absent(),
    this.last4 = const Value.absent(),
    this.currentBalance = const Value.absent(),
    this.skinId = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  BankAccountsCompanion.insert({
    this.id = const Value.absent(),
    required String bankName,
    required String accountNickname,
    this.accountType = const Value.absent(),
    required String last4,
    this.currentBalance = const Value.absent(),
    this.skinId = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : bankName = Value(bankName),
       accountNickname = Value(accountNickname),
       last4 = Value(last4);
  static Insertable<BankAccountEntry> custom({
    Expression<int>? id,
    Expression<String>? bankName,
    Expression<String>? accountNickname,
    Expression<String>? accountType,
    Expression<String>? last4,
    Expression<double>? currentBalance,
    Expression<String>? skinId,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bankName != null) 'bank_name': bankName,
      if (accountNickname != null) 'account_nickname': accountNickname,
      if (accountType != null) 'account_type': accountType,
      if (last4 != null) 'last4': last4,
      if (currentBalance != null) 'current_balance': currentBalance,
      if (skinId != null) 'skin_id': skinId,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  BankAccountsCompanion copyWith({
    Value<int>? id,
    Value<String>? bankName,
    Value<String>? accountNickname,
    Value<String>? accountType,
    Value<String>? last4,
    Value<double>? currentBalance,
    Value<String>? skinId,
    Value<DateTime>? updatedAt,
  }) {
    return BankAccountsCompanion(
      id: id ?? this.id,
      bankName: bankName ?? this.bankName,
      accountNickname: accountNickname ?? this.accountNickname,
      accountType: accountType ?? this.accountType,
      last4: last4 ?? this.last4,
      currentBalance: currentBalance ?? this.currentBalance,
      skinId: skinId ?? this.skinId,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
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
      map['current_balance'] = Variable<double>(currentBalance.value);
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
          ..write('id: $id, ')
          ..write('bankName: $bankName, ')
          ..write('accountNickname: $accountNickname, ')
          ..write('accountType: $accountType, ')
          ..write('last4: $last4, ')
          ..write('currentBalance: $currentBalance, ')
          ..write('skinId: $skinId, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $LoansTable extends Loans with TableInfo<$LoansTable, LoanEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LoansTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _emiAmountMeta = const VerificationMeta(
    'emiAmount',
  );
  @override
  late final GeneratedColumn<double> emiAmount = GeneratedColumn<double>(
    'emi_amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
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
    id,
    lenderName,
    loanName,
    loanType,
    emiAmount,
    emiDay,
    totalEmis,
    paidEmis,
    linkedBankAccountId,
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
    if (data.containsKey('emi_amount')) {
      context.handle(
        _emiAmountMeta,
        emiAmount.isAcceptableOrUnknown(data['emi_amount']!, _emiAmountMeta),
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
      emiAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}emi_amount'],
      )!,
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
}

class LoanEntry extends DataClass implements Insertable<LoanEntry> {
  final int id;
  final String lenderName;
  final String loanName;
  final String loanType;
  final double emiAmount;
  final int emiDay;
  final int totalEmis;
  final int paidEmis;
  final int? linkedBankAccountId;
  final bool isPaidThisMonth;
  final String skinId;
  final DateTime createdAt;
  const LoanEntry({
    required this.id,
    required this.lenderName,
    required this.loanName,
    required this.loanType,
    required this.emiAmount,
    required this.emiDay,
    required this.totalEmis,
    required this.paidEmis,
    this.linkedBankAccountId,
    required this.isPaidThisMonth,
    required this.skinId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['lender_name'] = Variable<String>(lenderName);
    map['loan_name'] = Variable<String>(loanName);
    map['loan_type'] = Variable<String>(loanType);
    map['emi_amount'] = Variable<double>(emiAmount);
    map['emi_day'] = Variable<int>(emiDay);
    map['total_emis'] = Variable<int>(totalEmis);
    map['paid_emis'] = Variable<int>(paidEmis);
    if (!nullToAbsent || linkedBankAccountId != null) {
      map['linked_bank_account_id'] = Variable<int>(linkedBankAccountId);
    }
    map['is_paid_this_month'] = Variable<bool>(isPaidThisMonth);
    map['skin_id'] = Variable<String>(skinId);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  LoansCompanion toCompanion(bool nullToAbsent) {
    return LoansCompanion(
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
      isPaidThisMonth: serializer.fromJson<bool>(json['isPaidThisMonth']),
      skinId: serializer.fromJson<String>(json['skinId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'lenderName': serializer.toJson<String>(lenderName),
      'loanName': serializer.toJson<String>(loanName),
      'loanType': serializer.toJson<String>(loanType),
      'emiAmount': serializer.toJson<double>(emiAmount),
      'emiDay': serializer.toJson<int>(emiDay),
      'totalEmis': serializer.toJson<int>(totalEmis),
      'paidEmis': serializer.toJson<int>(paidEmis),
      'linkedBankAccountId': serializer.toJson<int?>(linkedBankAccountId),
      'isPaidThisMonth': serializer.toJson<bool>(isPaidThisMonth),
      'skinId': serializer.toJson<String>(skinId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  LoanEntry copyWith({
    int? id,
    String? lenderName,
    String? loanName,
    String? loanType,
    double? emiAmount,
    int? emiDay,
    int? totalEmis,
    int? paidEmis,
    Value<int?> linkedBankAccountId = const Value.absent(),
    bool? isPaidThisMonth,
    String? skinId,
    DateTime? createdAt,
  }) => LoanEntry(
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
    isPaidThisMonth: isPaidThisMonth ?? this.isPaidThisMonth,
    skinId: skinId ?? this.skinId,
    createdAt: createdAt ?? this.createdAt,
  );
  LoanEntry copyWithCompanion(LoansCompanion data) {
    return LoanEntry(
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
          ..write('id: $id, ')
          ..write('lenderName: $lenderName, ')
          ..write('loanName: $loanName, ')
          ..write('loanType: $loanType, ')
          ..write('emiAmount: $emiAmount, ')
          ..write('emiDay: $emiDay, ')
          ..write('totalEmis: $totalEmis, ')
          ..write('paidEmis: $paidEmis, ')
          ..write('linkedBankAccountId: $linkedBankAccountId, ')
          ..write('isPaidThisMonth: $isPaidThisMonth, ')
          ..write('skinId: $skinId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    lenderName,
    loanName,
    loanType,
    emiAmount,
    emiDay,
    totalEmis,
    paidEmis,
    linkedBankAccountId,
    isPaidThisMonth,
    skinId,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LoanEntry &&
          other.id == this.id &&
          other.lenderName == this.lenderName &&
          other.loanName == this.loanName &&
          other.loanType == this.loanType &&
          other.emiAmount == this.emiAmount &&
          other.emiDay == this.emiDay &&
          other.totalEmis == this.totalEmis &&
          other.paidEmis == this.paidEmis &&
          other.linkedBankAccountId == this.linkedBankAccountId &&
          other.isPaidThisMonth == this.isPaidThisMonth &&
          other.skinId == this.skinId &&
          other.createdAt == this.createdAt);
}

class LoansCompanion extends UpdateCompanion<LoanEntry> {
  final Value<int> id;
  final Value<String> lenderName;
  final Value<String> loanName;
  final Value<String> loanType;
  final Value<double> emiAmount;
  final Value<int> emiDay;
  final Value<int> totalEmis;
  final Value<int> paidEmis;
  final Value<int?> linkedBankAccountId;
  final Value<bool> isPaidThisMonth;
  final Value<String> skinId;
  final Value<DateTime> createdAt;
  const LoansCompanion({
    this.id = const Value.absent(),
    this.lenderName = const Value.absent(),
    this.loanName = const Value.absent(),
    this.loanType = const Value.absent(),
    this.emiAmount = const Value.absent(),
    this.emiDay = const Value.absent(),
    this.totalEmis = const Value.absent(),
    this.paidEmis = const Value.absent(),
    this.linkedBankAccountId = const Value.absent(),
    this.isPaidThisMonth = const Value.absent(),
    this.skinId = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  LoansCompanion.insert({
    this.id = const Value.absent(),
    required String lenderName,
    required String loanName,
    this.loanType = const Value.absent(),
    this.emiAmount = const Value.absent(),
    required int emiDay,
    required int totalEmis,
    this.paidEmis = const Value.absent(),
    this.linkedBankAccountId = const Value.absent(),
    this.isPaidThisMonth = const Value.absent(),
    this.skinId = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : lenderName = Value(lenderName),
       loanName = Value(loanName),
       emiDay = Value(emiDay),
       totalEmis = Value(totalEmis);
  static Insertable<LoanEntry> custom({
    Expression<int>? id,
    Expression<String>? lenderName,
    Expression<String>? loanName,
    Expression<String>? loanType,
    Expression<double>? emiAmount,
    Expression<int>? emiDay,
    Expression<int>? totalEmis,
    Expression<int>? paidEmis,
    Expression<int>? linkedBankAccountId,
    Expression<bool>? isPaidThisMonth,
    Expression<String>? skinId,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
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
      if (isPaidThisMonth != null) 'is_paid_this_month': isPaidThisMonth,
      if (skinId != null) 'skin_id': skinId,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  LoansCompanion copyWith({
    Value<int>? id,
    Value<String>? lenderName,
    Value<String>? loanName,
    Value<String>? loanType,
    Value<double>? emiAmount,
    Value<int>? emiDay,
    Value<int>? totalEmis,
    Value<int>? paidEmis,
    Value<int?>? linkedBankAccountId,
    Value<bool>? isPaidThisMonth,
    Value<String>? skinId,
    Value<DateTime>? createdAt,
  }) {
    return LoansCompanion(
      id: id ?? this.id,
      lenderName: lenderName ?? this.lenderName,
      loanName: loanName ?? this.loanName,
      loanType: loanType ?? this.loanType,
      emiAmount: emiAmount ?? this.emiAmount,
      emiDay: emiDay ?? this.emiDay,
      totalEmis: totalEmis ?? this.totalEmis,
      paidEmis: paidEmis ?? this.paidEmis,
      linkedBankAccountId: linkedBankAccountId ?? this.linkedBankAccountId,
      isPaidThisMonth: isPaidThisMonth ?? this.isPaidThisMonth,
      skinId: skinId ?? this.skinId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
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
      map['emi_amount'] = Variable<double>(emiAmount.value);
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
          ..write('id: $id, ')
          ..write('lenderName: $lenderName, ')
          ..write('loanName: $loanName, ')
          ..write('loanType: $loanType, ')
          ..write('emiAmount: $emiAmount, ')
          ..write('emiDay: $emiDay, ')
          ..write('totalEmis: $totalEmis, ')
          ..write('paidEmis: $paidEmis, ')
          ..write('linkedBankAccountId: $linkedBankAccountId, ')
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
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    entityType,
    entityId,
    amount,
    paidAt,
    note,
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
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PaymentHistoryEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PaymentHistoryEntry(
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
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
      paidAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}paid_at'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
    );
  }

  @override
  $PaymentHistoryTable createAlias(String alias) {
    return $PaymentHistoryTable(attachedDatabase, alias);
  }
}

class PaymentHistoryEntry extends DataClass
    implements Insertable<PaymentHistoryEntry> {
  final int id;
  final String entityType;
  final int entityId;
  final double amount;
  final DateTime paidAt;
  final String note;
  const PaymentHistoryEntry({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.amount,
    required this.paidAt,
    required this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<int>(entityId);
    map['amount'] = Variable<double>(amount);
    map['paid_at'] = Variable<DateTime>(paidAt);
    map['note'] = Variable<String>(note);
    return map;
  }

  PaymentHistoryCompanion toCompanion(bool nullToAbsent) {
    return PaymentHistoryCompanion(
      id: Value(id),
      entityType: Value(entityType),
      entityId: Value(entityId),
      amount: Value(amount),
      paidAt: Value(paidAt),
      note: Value(note),
    );
  }

  factory PaymentHistoryEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PaymentHistoryEntry(
      id: serializer.fromJson<int>(json['id']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<int>(json['entityId']),
      amount: serializer.fromJson<double>(json['amount']),
      paidAt: serializer.fromJson<DateTime>(json['paidAt']),
      note: serializer.fromJson<String>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<int>(entityId),
      'amount': serializer.toJson<double>(amount),
      'paidAt': serializer.toJson<DateTime>(paidAt),
      'note': serializer.toJson<String>(note),
    };
  }

  PaymentHistoryEntry copyWith({
    int? id,
    String? entityType,
    int? entityId,
    double? amount,
    DateTime? paidAt,
    String? note,
  }) => PaymentHistoryEntry(
    id: id ?? this.id,
    entityType: entityType ?? this.entityType,
    entityId: entityId ?? this.entityId,
    amount: amount ?? this.amount,
    paidAt: paidAt ?? this.paidAt,
    note: note ?? this.note,
  );
  PaymentHistoryEntry copyWithCompanion(PaymentHistoryCompanion data) {
    return PaymentHistoryEntry(
      id: data.id.present ? data.id.value : this.id,
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      amount: data.amount.present ? data.amount.value : this.amount,
      paidAt: data.paidAt.present ? data.paidAt.value : this.paidAt,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PaymentHistoryEntry(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('amount: $amount, ')
          ..write('paidAt: $paidAt, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, entityType, entityId, amount, paidAt, note);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PaymentHistoryEntry &&
          other.id == this.id &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.amount == this.amount &&
          other.paidAt == this.paidAt &&
          other.note == this.note);
}

class PaymentHistoryCompanion extends UpdateCompanion<PaymentHistoryEntry> {
  final Value<int> id;
  final Value<String> entityType;
  final Value<int> entityId;
  final Value<double> amount;
  final Value<DateTime> paidAt;
  final Value<String> note;
  const PaymentHistoryCompanion({
    this.id = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.amount = const Value.absent(),
    this.paidAt = const Value.absent(),
    this.note = const Value.absent(),
  });
  PaymentHistoryCompanion.insert({
    this.id = const Value.absent(),
    required String entityType,
    required int entityId,
    required double amount,
    this.paidAt = const Value.absent(),
    this.note = const Value.absent(),
  }) : entityType = Value(entityType),
       entityId = Value(entityId),
       amount = Value(amount);
  static Insertable<PaymentHistoryEntry> custom({
    Expression<int>? id,
    Expression<String>? entityType,
    Expression<int>? entityId,
    Expression<double>? amount,
    Expression<DateTime>? paidAt,
    Expression<String>? note,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (amount != null) 'amount': amount,
      if (paidAt != null) 'paid_at': paidAt,
      if (note != null) 'note': note,
    });
  }

  PaymentHistoryCompanion copyWith({
    Value<int>? id,
    Value<String>? entityType,
    Value<int>? entityId,
    Value<double>? amount,
    Value<DateTime>? paidAt,
    Value<String>? note,
  }) {
    return PaymentHistoryCompanion(
      id: id ?? this.id,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      amount: amount ?? this.amount,
      paidAt: paidAt ?? this.paidAt,
      note: note ?? this.note,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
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
      map['amount'] = Variable<double>(amount.value);
    }
    if (paidAt.present) {
      map['paid_at'] = Variable<DateTime>(paidAt.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PaymentHistoryCompanion(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('amount: $amount, ')
          ..write('paidAt: $paidAt, ')
          ..write('note: $note')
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
  static const VerificationMeta _totalDueMeta = const VerificationMeta(
    'totalDue',
  );
  @override
  late final GeneratedColumn<double> totalDue = GeneratedColumn<double>(
    'total_due',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _minDueMeta = const VerificationMeta('minDue');
  @override
  late final GeneratedColumn<double> minDue = GeneratedColumn<double>(
    'min_due',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalSpendMeta = const VerificationMeta(
    'totalSpend',
  );
  @override
  late final GeneratedColumn<double> totalSpend = GeneratedColumn<double>(
    'total_spend',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalCreditsMeta = const VerificationMeta(
    'totalCredits',
  );
  @override
  late final GeneratedColumn<double> totalCredits = GeneratedColumn<double>(
    'total_credits',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalFeesMeta = const VerificationMeta(
    'totalFees',
  );
  @override
  late final GeneratedColumn<double> totalFees = GeneratedColumn<double>(
    'total_fees',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _previousDuesMeta = const VerificationMeta(
    'previousDues',
  );
  @override
  late final GeneratedColumn<double> previousDues = GeneratedColumn<double>(
    'previous_dues',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _paymentsCreditsMeta = const VerificationMeta(
    'paymentsCredits',
  );
  @override
  late final GeneratedColumn<double> paymentsCredits = GeneratedColumn<double>(
    'payments_credits',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _purchasesDebitMeta = const VerificationMeta(
    'purchasesDebit',
  );
  @override
  late final GeneratedColumn<double> purchasesDebit = GeneratedColumn<double>(
    'purchases_debit',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _financeChargesMeta = const VerificationMeta(
    'financeCharges',
  );
  @override
  late final GeneratedColumn<double> financeCharges = GeneratedColumn<double>(
    'finance_charges',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _availableCreditLimitMeta =
      const VerificationMeta('availableCreditLimit');
  @override
  late final GeneratedColumn<double> availableCreditLimit =
      GeneratedColumn<double>(
        'available_credit_limit',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _availableCashLimitMeta =
      const VerificationMeta('availableCashLimit');
  @override
  late final GeneratedColumn<double> availableCashLimit =
      GeneratedColumn<double>(
        'available_cash_limit',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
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
    if (data.containsKey('total_due')) {
      context.handle(
        _totalDueMeta,
        totalDue.isAcceptableOrUnknown(data['total_due']!, _totalDueMeta),
      );
    }
    if (data.containsKey('min_due')) {
      context.handle(
        _minDueMeta,
        minDue.isAcceptableOrUnknown(data['min_due']!, _minDueMeta),
      );
    }
    if (data.containsKey('total_spend')) {
      context.handle(
        _totalSpendMeta,
        totalSpend.isAcceptableOrUnknown(data['total_spend']!, _totalSpendMeta),
      );
    }
    if (data.containsKey('total_credits')) {
      context.handle(
        _totalCreditsMeta,
        totalCredits.isAcceptableOrUnknown(
          data['total_credits']!,
          _totalCreditsMeta,
        ),
      );
    }
    if (data.containsKey('total_fees')) {
      context.handle(
        _totalFeesMeta,
        totalFees.isAcceptableOrUnknown(data['total_fees']!, _totalFeesMeta),
      );
    }
    if (data.containsKey('previous_dues')) {
      context.handle(
        _previousDuesMeta,
        previousDues.isAcceptableOrUnknown(
          data['previous_dues']!,
          _previousDuesMeta,
        ),
      );
    }
    if (data.containsKey('payments_credits')) {
      context.handle(
        _paymentsCreditsMeta,
        paymentsCredits.isAcceptableOrUnknown(
          data['payments_credits']!,
          _paymentsCreditsMeta,
        ),
      );
    }
    if (data.containsKey('purchases_debit')) {
      context.handle(
        _purchasesDebitMeta,
        purchasesDebit.isAcceptableOrUnknown(
          data['purchases_debit']!,
          _purchasesDebitMeta,
        ),
      );
    }
    if (data.containsKey('finance_charges')) {
      context.handle(
        _financeChargesMeta,
        financeCharges.isAcceptableOrUnknown(
          data['finance_charges']!,
          _financeChargesMeta,
        ),
      );
    }
    if (data.containsKey('available_credit_limit')) {
      context.handle(
        _availableCreditLimitMeta,
        availableCreditLimit.isAcceptableOrUnknown(
          data['available_credit_limit']!,
          _availableCreditLimitMeta,
        ),
      );
    }
    if (data.containsKey('available_cash_limit')) {
      context.handle(
        _availableCashLimitMeta,
        availableCashLimit.isAcceptableOrUnknown(
          data['available_cash_limit']!,
          _availableCashLimitMeta,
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
      totalDue: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_due'],
      )!,
      minDue: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}min_due'],
      )!,
      totalSpend: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_spend'],
      )!,
      totalCredits: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_credits'],
      )!,
      totalFees: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_fees'],
      )!,
      previousDues: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}previous_dues'],
      ),
      paymentsCredits: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}payments_credits'],
      ),
      purchasesDebit: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}purchases_debit'],
      ),
      financeCharges: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}finance_charges'],
      ),
      availableCreditLimit: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}available_credit_limit'],
      ),
      availableCashLimit: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}available_cash_limit'],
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
}

class StatementEntry extends DataClass implements Insertable<StatementEntry> {
  final int id;
  final int cardId;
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
    map['billing_month'] = Variable<String>(billingMonth);
    map['statement_date'] = Variable<DateTime>(statementDate);
    map['due_date'] = Variable<DateTime>(dueDate);
    if (!nullToAbsent || billingPeriodStart != null) {
      map['billing_period_start'] = Variable<DateTime>(billingPeriodStart);
    }
    if (!nullToAbsent || billingPeriodEnd != null) {
      map['billing_period_end'] = Variable<DateTime>(billingPeriodEnd);
    }
    map['total_due'] = Variable<double>(totalDue);
    map['min_due'] = Variable<double>(minDue);
    map['total_spend'] = Variable<double>(totalSpend);
    map['total_credits'] = Variable<double>(totalCredits);
    map['total_fees'] = Variable<double>(totalFees);
    if (!nullToAbsent || previousDues != null) {
      map['previous_dues'] = Variable<double>(previousDues);
    }
    if (!nullToAbsent || paymentsCredits != null) {
      map['payments_credits'] = Variable<double>(paymentsCredits);
    }
    if (!nullToAbsent || purchasesDebit != null) {
      map['purchases_debit'] = Variable<double>(purchasesDebit);
    }
    if (!nullToAbsent || financeCharges != null) {
      map['finance_charges'] = Variable<double>(financeCharges);
    }
    if (!nullToAbsent || availableCreditLimit != null) {
      map['available_credit_limit'] = Variable<double>(availableCreditLimit);
    }
    if (!nullToAbsent || availableCashLimit != null) {
      map['available_cash_limit'] = Variable<double>(availableCashLimit);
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
  int get hashCode => Object.hash(
    id,
    cardId,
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
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StatementEntry &&
          other.id == this.id &&
          other.cardId == this.cardId &&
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
    Expression<String>? billingMonth,
    Expression<DateTime>? statementDate,
    Expression<DateTime>? dueDate,
    Expression<DateTime>? billingPeriodStart,
    Expression<DateTime>? billingPeriodEnd,
    Expression<double>? totalDue,
    Expression<double>? minDue,
    Expression<double>? totalSpend,
    Expression<double>? totalCredits,
    Expression<double>? totalFees,
    Expression<double>? previousDues,
    Expression<double>? paymentsCredits,
    Expression<double>? purchasesDebit,
    Expression<double>? financeCharges,
    Expression<double>? availableCreditLimit,
    Expression<double>? availableCashLimit,
    Expression<int>? rewardPoints,
    Expression<DateTime>? parsedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (cardId != null) 'card_id': cardId,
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
      map['total_due'] = Variable<double>(totalDue.value);
    }
    if (minDue.present) {
      map['min_due'] = Variable<double>(minDue.value);
    }
    if (totalSpend.present) {
      map['total_spend'] = Variable<double>(totalSpend.value);
    }
    if (totalCredits.present) {
      map['total_credits'] = Variable<double>(totalCredits.value);
    }
    if (totalFees.present) {
      map['total_fees'] = Variable<double>(totalFees.value);
    }
    if (previousDues.present) {
      map['previous_dues'] = Variable<double>(previousDues.value);
    }
    if (paymentsCredits.present) {
      map['payments_credits'] = Variable<double>(paymentsCredits.value);
    }
    if (purchasesDebit.present) {
      map['purchases_debit'] = Variable<double>(purchasesDebit.value);
    }
    if (financeCharges.present) {
      map['finance_charges'] = Variable<double>(financeCharges.value);
    }
    if (availableCreditLimit.present) {
      map['available_credit_limit'] = Variable<double>(
        availableCreditLimit.value,
      );
    }
    if (availableCashLimit.present) {
      map['available_cash_limit'] = Variable<double>(availableCashLimit.value);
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
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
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
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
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
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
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
}

class StatementTransactionEntry extends DataClass
    implements Insertable<StatementTransactionEntry> {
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
    map['id'] = Variable<int>(id);
    map['statement_id'] = Variable<int>(statementId);
    map['card_id'] = Variable<int>(cardId);
    map['tx_date'] = Variable<DateTime>(txDate);
    map['merchant'] = Variable<String>(merchant);
    map['amount'] = Variable<double>(amount);
    map['is_credit'] = Variable<bool>(isCredit);
    map['category'] = Variable<String>(category);
    map['is_flagged_fee'] = Variable<bool>(isFlaggedFee);
    map['flag_reason'] = Variable<String>(flagReason);
    return map;
  }

  StatementTransactionsCompanion toCompanion(bool nullToAbsent) {
    return StatementTransactionsCompanion(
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
    Expression<int>? id,
    Expression<int>? statementId,
    Expression<int>? cardId,
    Expression<DateTime>? txDate,
    Expression<String>? merchant,
    Expression<double>? amount,
    Expression<bool>? isCredit,
    Expression<String>? category,
    Expression<bool>? isFlaggedFee,
    Expression<String>? flagReason,
  }) {
    return RawValuesInsertable({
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
      map['amount'] = Variable<double>(amount.value);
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
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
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
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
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
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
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
    map['amount'] = Variable<double>(amount);
    map['is_credit'] = Variable<bool>(isCredit);
    map['category'] = Variable<String>(category);
    map['source'] = Variable<String>(source);
    map['is_flagged_fee'] = Variable<bool>(isFlaggedFee);
    map['flag_reason'] = Variable<String>(flagReason);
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
    Expression<double>? amount,
    Expression<bool>? isCredit,
    Expression<String>? category,
    Expression<String>? source,
    Expression<bool>? isFlaggedFee,
    Expression<String>? flagReason,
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
      map['amount'] = Variable<double>(amount.value);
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
          ..write('isEmiInstallment: $isEmiInstallment, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $AiMessagesTable extends AiMessages
    with TableInfo<$AiMessagesTable, AiMessageEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AiMessagesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  List<GeneratedColumn> get $columns => [id, role, content, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ai_messages';
  @override
  VerificationContext validateIntegrity(
    Insertable<AiMessageEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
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
  AiMessageEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AiMessageEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $AiMessagesTable createAlias(String alias) {
    return $AiMessagesTable(attachedDatabase, alias);
  }
}

class AiMessageEntry extends DataClass implements Insertable<AiMessageEntry> {
  final int id;
  final String role;
  final String content;
  final DateTime createdAt;
  const AiMessageEntry({
    required this.id,
    required this.role,
    required this.content,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['role'] = Variable<String>(role);
    map['content'] = Variable<String>(content);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  AiMessagesCompanion toCompanion(bool nullToAbsent) {
    return AiMessagesCompanion(
      id: Value(id),
      role: Value(role),
      content: Value(content),
      createdAt: Value(createdAt),
    );
  }

  factory AiMessageEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AiMessageEntry(
      id: serializer.fromJson<int>(json['id']),
      role: serializer.fromJson<String>(json['role']),
      content: serializer.fromJson<String>(json['content']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'role': serializer.toJson<String>(role),
      'content': serializer.toJson<String>(content),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  AiMessageEntry copyWith({
    int? id,
    String? role,
    String? content,
    DateTime? createdAt,
  }) => AiMessageEntry(
    id: id ?? this.id,
    role: role ?? this.role,
    content: content ?? this.content,
    createdAt: createdAt ?? this.createdAt,
  );
  AiMessageEntry copyWithCompanion(AiMessagesCompanion data) {
    return AiMessageEntry(
      id: data.id.present ? data.id.value : this.id,
      role: data.role.present ? data.role.value : this.role,
      content: data.content.present ? data.content.value : this.content,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AiMessageEntry(')
          ..write('id: $id, ')
          ..write('role: $role, ')
          ..write('content: $content, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, role, content, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AiMessageEntry &&
          other.id == this.id &&
          other.role == this.role &&
          other.content == this.content &&
          other.createdAt == this.createdAt);
}

class AiMessagesCompanion extends UpdateCompanion<AiMessageEntry> {
  final Value<int> id;
  final Value<String> role;
  final Value<String> content;
  final Value<DateTime> createdAt;
  const AiMessagesCompanion({
    this.id = const Value.absent(),
    this.role = const Value.absent(),
    this.content = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  AiMessagesCompanion.insert({
    this.id = const Value.absent(),
    required String role,
    required String content,
    this.createdAt = const Value.absent(),
  }) : role = Value(role),
       content = Value(content);
  static Insertable<AiMessageEntry> custom({
    Expression<int>? id,
    Expression<String>? role,
    Expression<String>? content,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (role != null) 'role': role,
      if (content != null) 'content': content,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  AiMessagesCompanion copyWith({
    Value<int>? id,
    Value<String>? role,
    Value<String>? content,
    Value<DateTime>? createdAt,
  }) {
    return AiMessagesCompanion(
      id: id ?? this.id,
      role: role ?? this.role,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AiMessagesCompanion(')
          ..write('id: $id, ')
          ..write('role: $role, ')
          ..write('content: $content, ')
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

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CreditCardsTable creditCards = $CreditCardsTable(this);
  late final $BankAccountsTable bankAccounts = $BankAccountsTable(this);
  late final $LoansTable loans = $LoansTable(this);
  late final $PaymentHistoryTable paymentHistory = $PaymentHistoryTable(this);
  late final $StatementsTable statements = $StatementsTable(this);
  late final $StatementTransactionsTable statementTransactions =
      $StatementTransactionsTable(this);
  late final $CardTransactionsTable cardTransactions = $CardTransactionsTable(
    this,
  );
  late final $AiMessagesTable aiMessages = $AiMessagesTable(this);
  late final $SmsSyncCheckpointsTable smsSyncCheckpoints =
      $SmsSyncCheckpointsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    creditCards,
    bankAccounts,
    loans,
    paymentHistory,
    statements,
    statementTransactions,
    cardTransactions,
    aiMessages,
    smsSyncCheckpoints,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'bank_accounts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('loans', kind: UpdateKind.update)],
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
  ]);
}

typedef $$CreditCardsTableCreateCompanionBuilder =
    CreditCardsCompanion Function({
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
      Value<DateTime> createdAt,
    });
typedef $$CreditCardsTableUpdateCompanionBuilder =
    CreditCardsCompanion Function({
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
      Value<DateTime> createdAt,
    });

final class $$CreditCardsTableReferences
    extends BaseReferences<_$AppDatabase, $CreditCardsTable, CreditCardEntry> {
  $$CreditCardsTableReferences(super.$_db, super.$_table, super.$_typedResult);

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

  ColumnFilters<double> get creditLimit => $composableBuilder(
    column: $table.creditLimit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get availableLimit => $composableBuilder(
    column: $table.availableLimit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get cashLimit => $composableBuilder(
    column: $table.cashLimit,
    builder: (column) => ColumnFilters(column),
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

  ColumnFilters<double> get totalDue => $composableBuilder(
    column: $table.totalDue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get minDue => $composableBuilder(
    column: $table.minDue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get paidAmount => $composableBuilder(
    column: $table.paidAmount,
    builder: (column) => ColumnFilters(column),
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

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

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

  ColumnOrderings<double> get creditLimit => $composableBuilder(
    column: $table.creditLimit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get availableLimit => $composableBuilder(
    column: $table.availableLimit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get cashLimit => $composableBuilder(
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

  ColumnOrderings<double> get totalDue => $composableBuilder(
    column: $table.totalDue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get minDue => $composableBuilder(
    column: $table.minDue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get paidAmount => $composableBuilder(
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

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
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

  GeneratedColumn<double> get creditLimit => $composableBuilder(
    column: $table.creditLimit,
    builder: (column) => column,
  );

  GeneratedColumn<double> get availableLimit => $composableBuilder(
    column: $table.availableLimit,
    builder: (column) => column,
  );

  GeneratedColumn<double> get cashLimit =>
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

  GeneratedColumn<double> get totalDue =>
      $composableBuilder(column: $table.totalDue, builder: (column) => column);

  GeneratedColumn<double> get minDue =>
      $composableBuilder(column: $table.minDue, builder: (column) => column);

  GeneratedColumn<double> get paidAmount => $composableBuilder(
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

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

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
            bool statementsRefs,
            bool statementTransactionsRefs,
            bool cardTransactionsRefs,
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
                Value<DateTime> createdAt = const Value.absent(),
              }) => CreditCardsCompanion(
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
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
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
                Value<DateTime> createdAt = const Value.absent(),
              }) => CreditCardsCompanion.insert(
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
                statementsRefs = false,
                statementTransactionsRefs = false,
                cardTransactionsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (statementsRefs) db.statements,
                    if (statementTransactionsRefs) db.statementTransactions,
                    if (cardTransactionsRefs) db.cardTransactions,
                  ],
                  addJoins: null,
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
        bool statementsRefs,
        bool statementTransactionsRefs,
        bool cardTransactionsRefs,
      })
    >;
typedef $$BankAccountsTableCreateCompanionBuilder =
    BankAccountsCompanion Function({
      Value<int> id,
      required String bankName,
      required String accountNickname,
      Value<String> accountType,
      required String last4,
      Value<double> currentBalance,
      Value<String> skinId,
      Value<DateTime> updatedAt,
    });
typedef $$BankAccountsTableUpdateCompanionBuilder =
    BankAccountsCompanion Function({
      Value<int> id,
      Value<String> bankName,
      Value<String> accountNickname,
      Value<String> accountType,
      Value<String> last4,
      Value<double> currentBalance,
      Value<String> skinId,
      Value<DateTime> updatedAt,
    });

final class $$BankAccountsTableReferences
    extends
        BaseReferences<_$AppDatabase, $BankAccountsTable, BankAccountEntry> {
  $$BankAccountsTableReferences(super.$_db, super.$_table, super.$_typedResult);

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

  ColumnFilters<double> get currentBalance => $composableBuilder(
    column: $table.currentBalance,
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

  ColumnOrderings<double> get currentBalance => $composableBuilder(
    column: $table.currentBalance,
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

  GeneratedColumn<double> get currentBalance => $composableBuilder(
    column: $table.currentBalance,
    builder: (column) => column,
  );

  GeneratedColumn<String> get skinId =>
      $composableBuilder(column: $table.skinId, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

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
          PrefetchHooks Function({bool loansRefs})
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
                Value<int> id = const Value.absent(),
                Value<String> bankName = const Value.absent(),
                Value<String> accountNickname = const Value.absent(),
                Value<String> accountType = const Value.absent(),
                Value<String> last4 = const Value.absent(),
                Value<double> currentBalance = const Value.absent(),
                Value<String> skinId = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => BankAccountsCompanion(
                id: id,
                bankName: bankName,
                accountNickname: accountNickname,
                accountType: accountType,
                last4: last4,
                currentBalance: currentBalance,
                skinId: skinId,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String bankName,
                required String accountNickname,
                Value<String> accountType = const Value.absent(),
                required String last4,
                Value<double> currentBalance = const Value.absent(),
                Value<String> skinId = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => BankAccountsCompanion.insert(
                id: id,
                bankName: bankName,
                accountNickname: accountNickname,
                accountType: accountType,
                last4: last4,
                currentBalance: currentBalance,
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
          prefetchHooksCallback: ({loansRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (loansRefs) db.loans],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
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
      PrefetchHooks Function({bool loansRefs})
    >;
typedef $$LoansTableCreateCompanionBuilder = LoansCompanion Function({
  Value<int> id,
  required String lenderName,
  required String loanName,
  Value<String> loanType,
  Value<double> emiAmount,
  required int emiDay,
  required int totalEmis,
  Value<int> paidEmis,
  Value<int?> linkedBankAccountId,
  Value<bool> isPaidThisMonth,
  Value<String> skinId,
  Value<DateTime> createdAt,
});
typedef $$LoansTableUpdateCompanionBuilder = LoansCompanion Function({
  Value<int> id,
  Value<String> lenderName,
  Value<String> loanName,
  Value<String> loanType,
  Value<double> emiAmount,
  Value<int> emiDay,
  Value<int> totalEmis,
  Value<int> paidEmis,
  Value<int?> linkedBankAccountId,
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

  ColumnFilters<double> get emiAmount => $composableBuilder(
    column: $table.emiAmount,
    builder: (column) => ColumnFilters(column),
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

  ColumnOrderings<double> get emiAmount => $composableBuilder(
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

  GeneratedColumn<double> get emiAmount =>
      $composableBuilder(column: $table.emiAmount, builder: (column) => column);

  GeneratedColumn<int> get emiDay =>
      $composableBuilder(column: $table.emiDay, builder: (column) => column);

  GeneratedColumn<int> get totalEmis =>
      $composableBuilder(column: $table.totalEmis, builder: (column) => column);

  GeneratedColumn<int> get paidEmis =>
      $composableBuilder(column: $table.paidEmis, builder: (column) => column);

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
                Value<int> id = const Value.absent(),
                Value<String> lenderName = const Value.absent(),
                Value<String> loanName = const Value.absent(),
                Value<String> loanType = const Value.absent(),
                Value<double> emiAmount = const Value.absent(),
                Value<int> emiDay = const Value.absent(),
                Value<int> totalEmis = const Value.absent(),
                Value<int> paidEmis = const Value.absent(),
                Value<int?> linkedBankAccountId = const Value.absent(),
                Value<bool> isPaidThisMonth = const Value.absent(),
                Value<String> skinId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => LoansCompanion(
                id: id,
                lenderName: lenderName,
                loanName: loanName,
                loanType: loanType,
                emiAmount: emiAmount,
                emiDay: emiDay,
                totalEmis: totalEmis,
                paidEmis: paidEmis,
                linkedBankAccountId: linkedBankAccountId,
                isPaidThisMonth: isPaidThisMonth,
                skinId: skinId,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String lenderName,
                required String loanName,
                Value<String> loanType = const Value.absent(),
                Value<double> emiAmount = const Value.absent(),
                required int emiDay,
                required int totalEmis,
                Value<int> paidEmis = const Value.absent(),
                Value<int?> linkedBankAccountId = const Value.absent(),
                Value<bool> isPaidThisMonth = const Value.absent(),
                Value<String> skinId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => LoansCompanion.insert(
                id: id,
                lenderName: lenderName,
                loanName: loanName,
                loanType: loanType,
                emiAmount: emiAmount,
                emiDay: emiDay,
                totalEmis: totalEmis,
                paidEmis: paidEmis,
                linkedBankAccountId: linkedBankAccountId,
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
      Value<int> id,
      required String entityType,
      required int entityId,
      required double amount,
      Value<DateTime> paidAt,
      Value<String> note,
    });
typedef $$PaymentHistoryTableUpdateCompanionBuilder =
    PaymentHistoryCompanion Function({
      Value<int> id,
      Value<String> entityType,
      Value<int> entityId,
      Value<double> amount,
      Value<DateTime> paidAt,
      Value<String> note,
    });

class $$PaymentHistoryTableFilterComposer
    extends Composer<_$AppDatabase, $PaymentHistoryTable> {
  $$PaymentHistoryTableFilterComposer({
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

  ColumnFilters<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get paidAt => $composableBuilder(
    column: $table.paidAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );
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

  ColumnOrderings<double> get amount => $composableBuilder(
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
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<DateTime> get paidAt =>
      $composableBuilder(column: $table.paidAt, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);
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
          (
            PaymentHistoryEntry,
            BaseReferences<
              _$AppDatabase,
              $PaymentHistoryTable,
              PaymentHistoryEntry
            >,
          ),
          PaymentHistoryEntry,
          PrefetchHooks Function()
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
                Value<int> id = const Value.absent(),
                Value<String> entityType = const Value.absent(),
                Value<int> entityId = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<DateTime> paidAt = const Value.absent(),
                Value<String> note = const Value.absent(),
              }) => PaymentHistoryCompanion(
                id: id,
                entityType: entityType,
                entityId: entityId,
                amount: amount,
                paidAt: paidAt,
                note: note,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String entityType,
                required int entityId,
                required double amount,
                Value<DateTime> paidAt = const Value.absent(),
                Value<String> note = const Value.absent(),
              }) => PaymentHistoryCompanion.insert(
                id: id,
                entityType: entityType,
                entityId: entityId,
                amount: amount,
                paidAt: paidAt,
                note: note,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PaymentHistoryTable, PaymentHistoryEntry>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PaymentHistoryTable,
                    PaymentHistoryEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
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
      (
        PaymentHistoryEntry,
        BaseReferences<
          _$AppDatabase,
          $PaymentHistoryTable,
          PaymentHistoryEntry
        >,
      ),
      PaymentHistoryEntry,
      PrefetchHooks Function()
    >;
typedef $$StatementsTableCreateCompanionBuilder = StatementsCompanion Function({
  Value<int> id,
  required int cardId,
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

  ColumnFilters<double> get totalDue => $composableBuilder(
    column: $table.totalDue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get minDue => $composableBuilder(
    column: $table.minDue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalSpend => $composableBuilder(
    column: $table.totalSpend,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalCredits => $composableBuilder(
    column: $table.totalCredits,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalFees => $composableBuilder(
    column: $table.totalFees,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get previousDues => $composableBuilder(
    column: $table.previousDues,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get paymentsCredits => $composableBuilder(
    column: $table.paymentsCredits,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get purchasesDebit => $composableBuilder(
    column: $table.purchasesDebit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get financeCharges => $composableBuilder(
    column: $table.financeCharges,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get availableCreditLimit => $composableBuilder(
    column: $table.availableCreditLimit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get availableCashLimit => $composableBuilder(
    column: $table.availableCashLimit,
    builder: (column) => ColumnFilters(column),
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

  ColumnOrderings<double> get totalDue => $composableBuilder(
    column: $table.totalDue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get minDue => $composableBuilder(
    column: $table.minDue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalSpend => $composableBuilder(
    column: $table.totalSpend,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalCredits => $composableBuilder(
    column: $table.totalCredits,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalFees => $composableBuilder(
    column: $table.totalFees,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get previousDues => $composableBuilder(
    column: $table.previousDues,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get paymentsCredits => $composableBuilder(
    column: $table.paymentsCredits,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get purchasesDebit => $composableBuilder(
    column: $table.purchasesDebit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get financeCharges => $composableBuilder(
    column: $table.financeCharges,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get availableCreditLimit => $composableBuilder(
    column: $table.availableCreditLimit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get availableCashLimit => $composableBuilder(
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

  GeneratedColumn<double> get totalDue =>
      $composableBuilder(column: $table.totalDue, builder: (column) => column);

  GeneratedColumn<double> get minDue =>
      $composableBuilder(column: $table.minDue, builder: (column) => column);

  GeneratedColumn<double> get totalSpend => $composableBuilder(
    column: $table.totalSpend,
    builder: (column) => column,
  );

  GeneratedColumn<double> get totalCredits => $composableBuilder(
    column: $table.totalCredits,
    builder: (column) => column,
  );

  GeneratedColumn<double> get totalFees =>
      $composableBuilder(column: $table.totalFees, builder: (column) => column);

  GeneratedColumn<double> get previousDues => $composableBuilder(
    column: $table.previousDues,
    builder: (column) => column,
  );

  GeneratedColumn<double> get paymentsCredits => $composableBuilder(
    column: $table.paymentsCredits,
    builder: (column) => column,
  );

  GeneratedColumn<double> get purchasesDebit => $composableBuilder(
    column: $table.purchasesDebit,
    builder: (column) => column,
  );

  GeneratedColumn<double> get financeCharges => $composableBuilder(
    column: $table.financeCharges,
    builder: (column) => column,
  );

  GeneratedColumn<double> get availableCreditLimit => $composableBuilder(
    column: $table.availableCreditLimit,
    builder: (column) => column,
  );

  GeneratedColumn<double> get availableCashLimit => $composableBuilder(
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

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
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

  ColumnOrderings<double> get amount => $composableBuilder(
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
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get txDate =>
      $composableBuilder(column: $table.txDate, builder: (column) => column);

  GeneratedColumn<String> get merchant =>
      $composableBuilder(column: $table.merchant, builder: (column) => column);

  GeneratedColumn<double> get amount =>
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

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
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

  ColumnOrderings<double> get amount => $composableBuilder(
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

  GeneratedColumn<double> get amount =>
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
typedef $$AiMessagesTableCreateCompanionBuilder = AiMessagesCompanion Function({
  Value<int> id,
  required String role,
  required String content,
  Value<DateTime> createdAt,
});
typedef $$AiMessagesTableUpdateCompanionBuilder = AiMessagesCompanion Function({
  Value<int> id,
  Value<String> role,
  Value<String> content,
  Value<DateTime> createdAt,
});

class $$AiMessagesTableFilterComposer
    extends Composer<_$AppDatabase, $AiMessagesTable> {
  $$AiMessagesTableFilterComposer({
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

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AiMessagesTableOrderingComposer
    extends Composer<_$AppDatabase, $AiMessagesTable> {
  $$AiMessagesTableOrderingComposer({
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

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AiMessagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AiMessagesTable> {
  $$AiMessagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$AiMessagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AiMessagesTable,
          AiMessageEntry,
          $$AiMessagesTableFilterComposer,
          $$AiMessagesTableOrderingComposer,
          $$AiMessagesTableAnnotationComposer,
          $$AiMessagesTableCreateCompanionBuilder,
          $$AiMessagesTableUpdateCompanionBuilder,
          (
            AiMessageEntry,
            BaseReferences<_$AppDatabase, $AiMessagesTable, AiMessageEntry>,
          ),
          AiMessageEntry,
          PrefetchHooks Function()
        > {
  $$AiMessagesTableTableManager(_$AppDatabase db, $AiMessagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AiMessagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AiMessagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AiMessagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => AiMessagesCompanion(
                id: id,
                role: role,
                content: content,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String role,
                required String content,
                Value<DateTime> createdAt = const Value.absent(),
              }) => AiMessagesCompanion.insert(
                id: id,
                role: role,
                content: content,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AiMessagesTable, AiMessageEntry>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AiMessagesTable,
                    AiMessageEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AiMessagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AiMessagesTable,
      AiMessageEntry,
      $$AiMessagesTableFilterComposer,
      $$AiMessagesTableOrderingComposer,
      $$AiMessagesTableAnnotationComposer,
      $$AiMessagesTableCreateCompanionBuilder,
      $$AiMessagesTableUpdateCompanionBuilder,
      (
        AiMessageEntry,
        BaseReferences<_$AppDatabase, $AiMessagesTable, AiMessageEntry>,
      ),
      AiMessageEntry,
      PrefetchHooks Function()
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

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CreditCardsTableTableManager get creditCards =>
      $$CreditCardsTableTableManager(_db, _db.creditCards);
  $$BankAccountsTableTableManager get bankAccounts =>
      $$BankAccountsTableTableManager(_db, _db.bankAccounts);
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
  $$AiMessagesTableTableManager get aiMessages =>
      $$AiMessagesTableTableManager(_db, _db.aiMessages);
  $$SmsSyncCheckpointsTableTableManager get smsSyncCheckpoints =>
      $$SmsSyncCheckpointsTableTableManager(_db, _db.smsSyncCheckpoints);
}

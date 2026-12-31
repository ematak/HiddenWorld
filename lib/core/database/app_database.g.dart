// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $LevelProgressTableTable extends LevelProgressTable
    with TableInfo<$LevelProgressTableTable, LevelProgressRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LevelProgressTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _levelIdMeta = const VerificationMeta(
    'levelId',
  );
  @override
  late final GeneratedColumn<String> levelId = GeneratedColumn<String>(
    'level_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _worldIdMeta = const VerificationMeta(
    'worldId',
  );
  @override
  late final GeneratedColumn<String> worldId = GeneratedColumn<String>(
    'world_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bestStarsMeta = const VerificationMeta(
    'bestStars',
  );
  @override
  late final GeneratedColumn<int> bestStars = GeneratedColumn<int>(
    'best_stars',
    aliasedName,
    false,
    check: () => ComparableExpr(bestStars).isBetweenValues(1, 3),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bestTimeMsMeta = const VerificationMeta(
    'bestTimeMs',
  );
  @override
  late final GeneratedColumn<int> bestTimeMs = GeneratedColumn<int>(
    'best_time_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bestScoreMeta = const VerificationMeta(
    'bestScore',
  );
  @override
  late final GeneratedColumn<int> bestScore = GeneratedColumn<int>(
    'best_score',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completionsMeta = const VerificationMeta(
    'completions',
  );
  @override
  late final GeneratedColumn<int> completions = GeneratedColumn<int>(
    'completions',
    aliasedName,
    false,
    check: () => ComparableExpr(completions).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _firstCompletedAtMeta = const VerificationMeta(
    'firstCompletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> firstCompletedAt =
      GeneratedColumn<DateTime>(
        'first_completed_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _lastCompletedAtMeta = const VerificationMeta(
    'lastCompletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastCompletedAt =
      GeneratedColumn<DateTime>(
        'last_completed_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  @override
  List<GeneratedColumn> get $columns => [
    levelId,
    worldId,
    bestStars,
    bestTimeMs,
    bestScore,
    completions,
    firstCompletedAt,
    lastCompletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'level_progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<LevelProgressRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('level_id')) {
      context.handle(
        _levelIdMeta,
        levelId.isAcceptableOrUnknown(data['level_id']!, _levelIdMeta),
      );
    } else if (isInserting) {
      context.missing(_levelIdMeta);
    }
    if (data.containsKey('world_id')) {
      context.handle(
        _worldIdMeta,
        worldId.isAcceptableOrUnknown(data['world_id']!, _worldIdMeta),
      );
    } else if (isInserting) {
      context.missing(_worldIdMeta);
    }
    if (data.containsKey('best_stars')) {
      context.handle(
        _bestStarsMeta,
        bestStars.isAcceptableOrUnknown(data['best_stars']!, _bestStarsMeta),
      );
    } else if (isInserting) {
      context.missing(_bestStarsMeta);
    }
    if (data.containsKey('best_time_ms')) {
      context.handle(
        _bestTimeMsMeta,
        bestTimeMs.isAcceptableOrUnknown(
          data['best_time_ms']!,
          _bestTimeMsMeta,
        ),
      );
    }
    if (data.containsKey('best_score')) {
      context.handle(
        _bestScoreMeta,
        bestScore.isAcceptableOrUnknown(data['best_score']!, _bestScoreMeta),
      );
    }
    if (data.containsKey('completions')) {
      context.handle(
        _completionsMeta,
        completions.isAcceptableOrUnknown(
          data['completions']!,
          _completionsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_completionsMeta);
    }
    if (data.containsKey('first_completed_at')) {
      context.handle(
        _firstCompletedAtMeta,
        firstCompletedAt.isAcceptableOrUnknown(
          data['first_completed_at']!,
          _firstCompletedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_firstCompletedAtMeta);
    }
    if (data.containsKey('last_completed_at')) {
      context.handle(
        _lastCompletedAtMeta,
        lastCompletedAt.isAcceptableOrUnknown(
          data['last_completed_at']!,
          _lastCompletedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastCompletedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {levelId};
  @override
  LevelProgressRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LevelProgressRow(
      levelId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}level_id'],
      )!,
      worldId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}world_id'],
      )!,
      bestStars: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}best_stars'],
      )!,
      bestTimeMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}best_time_ms'],
      ),
      bestScore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}best_score'],
      ),
      completions: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completions'],
      )!,
      firstCompletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}first_completed_at'],
      )!,
      lastCompletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_completed_at'],
      )!,
    );
  }

  @override
  $LevelProgressTableTable createAlias(String alias) {
    return $LevelProgressTableTable(attachedDatabase, alias);
  }
}

class LevelProgressRow extends DataClass
    implements Insertable<LevelProgressRow> {
  final String levelId;
  final String worldId;
  final int bestStars;
  final int? bestTimeMs;

  /// Points of the plays (added in schema v3). The game has none any more;
  /// the column stays so that saved games need no migration.
  final int? bestScore;
  final int completions;
  final DateTime firstCompletedAt;
  final DateTime lastCompletedAt;
  const LevelProgressRow({
    required this.levelId,
    required this.worldId,
    required this.bestStars,
    this.bestTimeMs,
    this.bestScore,
    required this.completions,
    required this.firstCompletedAt,
    required this.lastCompletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['level_id'] = Variable<String>(levelId);
    map['world_id'] = Variable<String>(worldId);
    map['best_stars'] = Variable<int>(bestStars);
    if (!nullToAbsent || bestTimeMs != null) {
      map['best_time_ms'] = Variable<int>(bestTimeMs);
    }
    if (!nullToAbsent || bestScore != null) {
      map['best_score'] = Variable<int>(bestScore);
    }
    map['completions'] = Variable<int>(completions);
    map['first_completed_at'] = Variable<DateTime>(firstCompletedAt);
    map['last_completed_at'] = Variable<DateTime>(lastCompletedAt);
    return map;
  }

  LevelProgressTableCompanion toCompanion(bool nullToAbsent) {
    return LevelProgressTableCompanion(
      levelId: Value(levelId),
      worldId: Value(worldId),
      bestStars: Value(bestStars),
      bestTimeMs: bestTimeMs == null && nullToAbsent
          ? const Value.absent()
          : Value(bestTimeMs),
      bestScore: bestScore == null && nullToAbsent
          ? const Value.absent()
          : Value(bestScore),
      completions: Value(completions),
      firstCompletedAt: Value(firstCompletedAt),
      lastCompletedAt: Value(lastCompletedAt),
    );
  }

  factory LevelProgressRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LevelProgressRow(
      levelId: serializer.fromJson<String>(json['levelId']),
      worldId: serializer.fromJson<String>(json['worldId']),
      bestStars: serializer.fromJson<int>(json['bestStars']),
      bestTimeMs: serializer.fromJson<int?>(json['bestTimeMs']),
      bestScore: serializer.fromJson<int?>(json['bestScore']),
      completions: serializer.fromJson<int>(json['completions']),
      firstCompletedAt: serializer.fromJson<DateTime>(json['firstCompletedAt']),
      lastCompletedAt: serializer.fromJson<DateTime>(json['lastCompletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'levelId': serializer.toJson<String>(levelId),
      'worldId': serializer.toJson<String>(worldId),
      'bestStars': serializer.toJson<int>(bestStars),
      'bestTimeMs': serializer.toJson<int?>(bestTimeMs),
      'bestScore': serializer.toJson<int?>(bestScore),
      'completions': serializer.toJson<int>(completions),
      'firstCompletedAt': serializer.toJson<DateTime>(firstCompletedAt),
      'lastCompletedAt': serializer.toJson<DateTime>(lastCompletedAt),
    };
  }

  LevelProgressRow copyWith({
    String? levelId,
    String? worldId,
    int? bestStars,
    Value<int?> bestTimeMs = const Value.absent(),
    Value<int?> bestScore = const Value.absent(),
    int? completions,
    DateTime? firstCompletedAt,
    DateTime? lastCompletedAt,
  }) => LevelProgressRow(
    levelId: levelId ?? this.levelId,
    worldId: worldId ?? this.worldId,
    bestStars: bestStars ?? this.bestStars,
    bestTimeMs: bestTimeMs.present ? bestTimeMs.value : this.bestTimeMs,
    bestScore: bestScore.present ? bestScore.value : this.bestScore,
    completions: completions ?? this.completions,
    firstCompletedAt: firstCompletedAt ?? this.firstCompletedAt,
    lastCompletedAt: lastCompletedAt ?? this.lastCompletedAt,
  );
  LevelProgressRow copyWithCompanion(LevelProgressTableCompanion data) {
    return LevelProgressRow(
      levelId: data.levelId.present ? data.levelId.value : this.levelId,
      worldId: data.worldId.present ? data.worldId.value : this.worldId,
      bestStars: data.bestStars.present ? data.bestStars.value : this.bestStars,
      bestTimeMs: data.bestTimeMs.present
          ? data.bestTimeMs.value
          : this.bestTimeMs,
      bestScore: data.bestScore.present ? data.bestScore.value : this.bestScore,
      completions: data.completions.present
          ? data.completions.value
          : this.completions,
      firstCompletedAt: data.firstCompletedAt.present
          ? data.firstCompletedAt.value
          : this.firstCompletedAt,
      lastCompletedAt: data.lastCompletedAt.present
          ? data.lastCompletedAt.value
          : this.lastCompletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LevelProgressRow(')
          ..write('levelId: $levelId, ')
          ..write('worldId: $worldId, ')
          ..write('bestStars: $bestStars, ')
          ..write('bestTimeMs: $bestTimeMs, ')
          ..write('bestScore: $bestScore, ')
          ..write('completions: $completions, ')
          ..write('firstCompletedAt: $firstCompletedAt, ')
          ..write('lastCompletedAt: $lastCompletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    levelId,
    worldId,
    bestStars,
    bestTimeMs,
    bestScore,
    completions,
    firstCompletedAt,
    lastCompletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LevelProgressRow &&
          other.levelId == this.levelId &&
          other.worldId == this.worldId &&
          other.bestStars == this.bestStars &&
          other.bestTimeMs == this.bestTimeMs &&
          other.bestScore == this.bestScore &&
          other.completions == this.completions &&
          other.firstCompletedAt == this.firstCompletedAt &&
          other.lastCompletedAt == this.lastCompletedAt);
}

class LevelProgressTableCompanion extends UpdateCompanion<LevelProgressRow> {
  final Value<String> levelId;
  final Value<String> worldId;
  final Value<int> bestStars;
  final Value<int?> bestTimeMs;
  final Value<int?> bestScore;
  final Value<int> completions;
  final Value<DateTime> firstCompletedAt;
  final Value<DateTime> lastCompletedAt;
  final Value<int> rowid;
  const LevelProgressTableCompanion({
    this.levelId = const Value.absent(),
    this.worldId = const Value.absent(),
    this.bestStars = const Value.absent(),
    this.bestTimeMs = const Value.absent(),
    this.bestScore = const Value.absent(),
    this.completions = const Value.absent(),
    this.firstCompletedAt = const Value.absent(),
    this.lastCompletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LevelProgressTableCompanion.insert({
    required String levelId,
    required String worldId,
    required int bestStars,
    this.bestTimeMs = const Value.absent(),
    this.bestScore = const Value.absent(),
    required int completions,
    required DateTime firstCompletedAt,
    required DateTime lastCompletedAt,
    this.rowid = const Value.absent(),
  }) : levelId = Value(levelId),
       worldId = Value(worldId),
       bestStars = Value(bestStars),
       completions = Value(completions),
       firstCompletedAt = Value(firstCompletedAt),
       lastCompletedAt = Value(lastCompletedAt);
  static Insertable<LevelProgressRow> custom({
    Expression<String>? levelId,
    Expression<String>? worldId,
    Expression<int>? bestStars,
    Expression<int>? bestTimeMs,
    Expression<int>? bestScore,
    Expression<int>? completions,
    Expression<DateTime>? firstCompletedAt,
    Expression<DateTime>? lastCompletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (levelId != null) 'level_id': levelId,
      if (worldId != null) 'world_id': worldId,
      if (bestStars != null) 'best_stars': bestStars,
      if (bestTimeMs != null) 'best_time_ms': bestTimeMs,
      if (bestScore != null) 'best_score': bestScore,
      if (completions != null) 'completions': completions,
      if (firstCompletedAt != null) 'first_completed_at': firstCompletedAt,
      if (lastCompletedAt != null) 'last_completed_at': lastCompletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LevelProgressTableCompanion copyWith({
    Value<String>? levelId,
    Value<String>? worldId,
    Value<int>? bestStars,
    Value<int?>? bestTimeMs,
    Value<int?>? bestScore,
    Value<int>? completions,
    Value<DateTime>? firstCompletedAt,
    Value<DateTime>? lastCompletedAt,
    Value<int>? rowid,
  }) {
    return LevelProgressTableCompanion(
      levelId: levelId ?? this.levelId,
      worldId: worldId ?? this.worldId,
      bestStars: bestStars ?? this.bestStars,
      bestTimeMs: bestTimeMs ?? this.bestTimeMs,
      bestScore: bestScore ?? this.bestScore,
      completions: completions ?? this.completions,
      firstCompletedAt: firstCompletedAt ?? this.firstCompletedAt,
      lastCompletedAt: lastCompletedAt ?? this.lastCompletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (levelId.present) {
      map['level_id'] = Variable<String>(levelId.value);
    }
    if (worldId.present) {
      map['world_id'] = Variable<String>(worldId.value);
    }
    if (bestStars.present) {
      map['best_stars'] = Variable<int>(bestStars.value);
    }
    if (bestTimeMs.present) {
      map['best_time_ms'] = Variable<int>(bestTimeMs.value);
    }
    if (bestScore.present) {
      map['best_score'] = Variable<int>(bestScore.value);
    }
    if (completions.present) {
      map['completions'] = Variable<int>(completions.value);
    }
    if (firstCompletedAt.present) {
      map['first_completed_at'] = Variable<DateTime>(firstCompletedAt.value);
    }
    if (lastCompletedAt.present) {
      map['last_completed_at'] = Variable<DateTime>(lastCompletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LevelProgressTableCompanion(')
          ..write('levelId: $levelId, ')
          ..write('worldId: $worldId, ')
          ..write('bestStars: $bestStars, ')
          ..write('bestTimeMs: $bestTimeMs, ')
          ..write('bestScore: $bestScore, ')
          ..write('completions: $completions, ')
          ..write('firstCompletedAt: $firstCompletedAt, ')
          ..write('lastCompletedAt: $lastCompletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CurrencyLedgerTableTable extends CurrencyLedgerTable
    with TableInfo<$CurrencyLedgerTableTable, CurrencyLedgerRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CurrencyLedgerTableTable(this.attachedDatabase, [this._alias]);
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
  @override
  late final GeneratedColumnWithTypeConverter<Currency, String> currency =
      GeneratedColumn<String>(
        'currency',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Currency>($CurrencyLedgerTableTable.$convertercurrency);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    currency,
    amount,
    reason,
    referenceId,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'currency_ledger';
  @override
  VerificationContext validateIntegrity(
    Insertable<CurrencyLedgerRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    } else if (isInserting) {
      context.missing(_reasonMeta);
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
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CurrencyLedgerRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CurrencyLedgerRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      currency: $CurrencyLedgerTableTable.$convertercurrency.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}currency'],
        )!,
      ),
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      )!,
      referenceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CurrencyLedgerTableTable createAlias(String alias) {
    return $CurrencyLedgerTableTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Currency, String, String> $convertercurrency =
      const EnumNameConverter<Currency>(Currency.values);
}

class CurrencyLedgerRow extends DataClass
    implements Insertable<CurrencyLedgerRow> {
  final int id;
  final Currency currency;

  /// Positive for income, negative for spending.
  final int amount;

  /// Why it changed, e.g. `level_reward`; see [LedgerReason].
  final String reason;

  /// What it relates to, e.g. the level id of a reward.
  final String? referenceId;
  final DateTime createdAt;
  const CurrencyLedgerRow({
    required this.id,
    required this.currency,
    required this.amount,
    required this.reason,
    this.referenceId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['currency'] = Variable<String>(
        $CurrencyLedgerTableTable.$convertercurrency.toSql(currency),
      );
    }
    map['amount'] = Variable<int>(amount);
    map['reason'] = Variable<String>(reason);
    if (!nullToAbsent || referenceId != null) {
      map['reference_id'] = Variable<String>(referenceId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  CurrencyLedgerTableCompanion toCompanion(bool nullToAbsent) {
    return CurrencyLedgerTableCompanion(
      id: Value(id),
      currency: Value(currency),
      amount: Value(amount),
      reason: Value(reason),
      referenceId: referenceId == null && nullToAbsent
          ? const Value.absent()
          : Value(referenceId),
      createdAt: Value(createdAt),
    );
  }

  factory CurrencyLedgerRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CurrencyLedgerRow(
      id: serializer.fromJson<int>(json['id']),
      currency: $CurrencyLedgerTableTable.$convertercurrency.fromJson(
        serializer.fromJson<String>(json['currency']),
      ),
      amount: serializer.fromJson<int>(json['amount']),
      reason: serializer.fromJson<String>(json['reason']),
      referenceId: serializer.fromJson<String?>(json['referenceId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'currency': serializer.toJson<String>(
        $CurrencyLedgerTableTable.$convertercurrency.toJson(currency),
      ),
      'amount': serializer.toJson<int>(amount),
      'reason': serializer.toJson<String>(reason),
      'referenceId': serializer.toJson<String?>(referenceId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  CurrencyLedgerRow copyWith({
    int? id,
    Currency? currency,
    int? amount,
    String? reason,
    Value<String?> referenceId = const Value.absent(),
    DateTime? createdAt,
  }) => CurrencyLedgerRow(
    id: id ?? this.id,
    currency: currency ?? this.currency,
    amount: amount ?? this.amount,
    reason: reason ?? this.reason,
    referenceId: referenceId.present ? referenceId.value : this.referenceId,
    createdAt: createdAt ?? this.createdAt,
  );
  CurrencyLedgerRow copyWithCompanion(CurrencyLedgerTableCompanion data) {
    return CurrencyLedgerRow(
      id: data.id.present ? data.id.value : this.id,
      currency: data.currency.present ? data.currency.value : this.currency,
      amount: data.amount.present ? data.amount.value : this.amount,
      reason: data.reason.present ? data.reason.value : this.reason,
      referenceId: data.referenceId.present
          ? data.referenceId.value
          : this.referenceId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CurrencyLedgerRow(')
          ..write('id: $id, ')
          ..write('currency: $currency, ')
          ..write('amount: $amount, ')
          ..write('reason: $reason, ')
          ..write('referenceId: $referenceId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, currency, amount, reason, referenceId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CurrencyLedgerRow &&
          other.id == this.id &&
          other.currency == this.currency &&
          other.amount == this.amount &&
          other.reason == this.reason &&
          other.referenceId == this.referenceId &&
          other.createdAt == this.createdAt);
}

class CurrencyLedgerTableCompanion extends UpdateCompanion<CurrencyLedgerRow> {
  final Value<int> id;
  final Value<Currency> currency;
  final Value<int> amount;
  final Value<String> reason;
  final Value<String?> referenceId;
  final Value<DateTime> createdAt;
  const CurrencyLedgerTableCompanion({
    this.id = const Value.absent(),
    this.currency = const Value.absent(),
    this.amount = const Value.absent(),
    this.reason = const Value.absent(),
    this.referenceId = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  CurrencyLedgerTableCompanion.insert({
    this.id = const Value.absent(),
    required Currency currency,
    required int amount,
    required String reason,
    this.referenceId = const Value.absent(),
    required DateTime createdAt,
  }) : currency = Value(currency),
       amount = Value(amount),
       reason = Value(reason),
       createdAt = Value(createdAt);
  static Insertable<CurrencyLedgerRow> custom({
    Expression<int>? id,
    Expression<String>? currency,
    Expression<int>? amount,
    Expression<String>? reason,
    Expression<String>? referenceId,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (currency != null) 'currency': currency,
      if (amount != null) 'amount': amount,
      if (reason != null) 'reason': reason,
      if (referenceId != null) 'reference_id': referenceId,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  CurrencyLedgerTableCompanion copyWith({
    Value<int>? id,
    Value<Currency>? currency,
    Value<int>? amount,
    Value<String>? reason,
    Value<String?>? referenceId,
    Value<DateTime>? createdAt,
  }) {
    return CurrencyLedgerTableCompanion(
      id: id ?? this.id,
      currency: currency ?? this.currency,
      amount: amount ?? this.amount,
      reason: reason ?? this.reason,
      referenceId: referenceId ?? this.referenceId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(
        $CurrencyLedgerTableTable.$convertercurrency.toSql(currency.value),
      );
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (referenceId.present) {
      map['reference_id'] = Variable<String>(referenceId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CurrencyLedgerTableCompanion(')
          ..write('id: $id, ')
          ..write('currency: $currency, ')
          ..write('amount: $amount, ')
          ..write('reason: $reason, ')
          ..write('referenceId: $referenceId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTableTable extends AppSettingsTable
    with TableInfo<$AppSettingsTableTable, AppSettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSettingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppSettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $AppSettingsTableTable createAlias(String alias) {
    return $AppSettingsTableTable(attachedDatabase, alias);
  }
}

class AppSettingRow extends DataClass implements Insertable<AppSettingRow> {
  final String key;
  final String value;
  const AppSettingRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppSettingsTableCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsTableCompanion(key: Value(key), value: Value(value));
  }

  factory AppSettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  AppSettingRow copyWith({String? key, String? value}) =>
      AppSettingRow(key: key ?? this.key, value: value ?? this.value);
  AppSettingRow copyWithCompanion(AppSettingsTableCompanion data) {
    return AppSettingRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingRow &&
          other.key == this.key &&
          other.value == this.value);
}

class AppSettingsTableCompanion extends UpdateCompanion<AppSettingRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppSettingsTableCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsTableCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppSettingRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsTableCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppSettingsTableCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsTableCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $LevelProgressTableTable levelProgressTable =
      $LevelProgressTableTable(this);
  late final $CurrencyLedgerTableTable currencyLedgerTable =
      $CurrencyLedgerTableTable(this);
  late final $AppSettingsTableTable appSettingsTable = $AppSettingsTableTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    levelProgressTable,
    currencyLedgerTable,
    appSettingsTable,
  ];
}

typedef $$LevelProgressTableTableCreateCompanionBuilder =
    LevelProgressTableCompanion Function({
      required String levelId,
      required String worldId,
      required int bestStars,
      Value<int?> bestTimeMs,
      Value<int?> bestScore,
      required int completions,
      required DateTime firstCompletedAt,
      required DateTime lastCompletedAt,
      Value<int> rowid,
    });
typedef $$LevelProgressTableTableUpdateCompanionBuilder =
    LevelProgressTableCompanion Function({
      Value<String> levelId,
      Value<String> worldId,
      Value<int> bestStars,
      Value<int?> bestTimeMs,
      Value<int?> bestScore,
      Value<int> completions,
      Value<DateTime> firstCompletedAt,
      Value<DateTime> lastCompletedAt,
      Value<int> rowid,
    });

class $$LevelProgressTableTableFilterComposer
    extends Composer<_$AppDatabase, $LevelProgressTableTable> {
  $$LevelProgressTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get levelId => $composableBuilder(
    column: $table.levelId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get worldId => $composableBuilder(
    column: $table.worldId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bestStars => $composableBuilder(
    column: $table.bestStars,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bestTimeMs => $composableBuilder(
    column: $table.bestTimeMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bestScore => $composableBuilder(
    column: $table.bestScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get completions => $composableBuilder(
    column: $table.completions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get firstCompletedAt => $composableBuilder(
    column: $table.firstCompletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastCompletedAt => $composableBuilder(
    column: $table.lastCompletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LevelProgressTableTableOrderingComposer
    extends Composer<_$AppDatabase, $LevelProgressTableTable> {
  $$LevelProgressTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get levelId => $composableBuilder(
    column: $table.levelId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get worldId => $composableBuilder(
    column: $table.worldId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bestStars => $composableBuilder(
    column: $table.bestStars,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bestTimeMs => $composableBuilder(
    column: $table.bestTimeMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bestScore => $composableBuilder(
    column: $table.bestScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completions => $composableBuilder(
    column: $table.completions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get firstCompletedAt => $composableBuilder(
    column: $table.firstCompletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastCompletedAt => $composableBuilder(
    column: $table.lastCompletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LevelProgressTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $LevelProgressTableTable> {
  $$LevelProgressTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get levelId =>
      $composableBuilder(column: $table.levelId, builder: (column) => column);

  GeneratedColumn<String> get worldId =>
      $composableBuilder(column: $table.worldId, builder: (column) => column);

  GeneratedColumn<int> get bestStars =>
      $composableBuilder(column: $table.bestStars, builder: (column) => column);

  GeneratedColumn<int> get bestTimeMs => $composableBuilder(
    column: $table.bestTimeMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bestScore =>
      $composableBuilder(column: $table.bestScore, builder: (column) => column);

  GeneratedColumn<int> get completions => $composableBuilder(
    column: $table.completions,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get firstCompletedAt => $composableBuilder(
    column: $table.firstCompletedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastCompletedAt => $composableBuilder(
    column: $table.lastCompletedAt,
    builder: (column) => column,
  );
}

class $$LevelProgressTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LevelProgressTableTable,
          LevelProgressRow,
          $$LevelProgressTableTableFilterComposer,
          $$LevelProgressTableTableOrderingComposer,
          $$LevelProgressTableTableAnnotationComposer,
          $$LevelProgressTableTableCreateCompanionBuilder,
          $$LevelProgressTableTableUpdateCompanionBuilder,
          (
            LevelProgressRow,
            BaseReferences<
              _$AppDatabase,
              $LevelProgressTableTable,
              LevelProgressRow
            >,
          ),
          LevelProgressRow,
          PrefetchHooks Function()
        > {
  $$LevelProgressTableTableTableManager(
    _$AppDatabase db,
    $LevelProgressTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LevelProgressTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LevelProgressTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LevelProgressTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> levelId = const Value.absent(),
                Value<String> worldId = const Value.absent(),
                Value<int> bestStars = const Value.absent(),
                Value<int?> bestTimeMs = const Value.absent(),
                Value<int?> bestScore = const Value.absent(),
                Value<int> completions = const Value.absent(),
                Value<DateTime> firstCompletedAt = const Value.absent(),
                Value<DateTime> lastCompletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LevelProgressTableCompanion(
                levelId: levelId,
                worldId: worldId,
                bestStars: bestStars,
                bestTimeMs: bestTimeMs,
                bestScore: bestScore,
                completions: completions,
                firstCompletedAt: firstCompletedAt,
                lastCompletedAt: lastCompletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String levelId,
                required String worldId,
                required int bestStars,
                Value<int?> bestTimeMs = const Value.absent(),
                Value<int?> bestScore = const Value.absent(),
                required int completions,
                required DateTime firstCompletedAt,
                required DateTime lastCompletedAt,
                Value<int> rowid = const Value.absent(),
              }) => LevelProgressTableCompanion.insert(
                levelId: levelId,
                worldId: worldId,
                bestStars: bestStars,
                bestTimeMs: bestTimeMs,
                bestScore: bestScore,
                completions: completions,
                firstCompletedAt: firstCompletedAt,
                lastCompletedAt: lastCompletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LevelProgressTableTable, LevelProgressRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $LevelProgressTableTable,
                    LevelProgressRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LevelProgressTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LevelProgressTableTable,
      LevelProgressRow,
      $$LevelProgressTableTableFilterComposer,
      $$LevelProgressTableTableOrderingComposer,
      $$LevelProgressTableTableAnnotationComposer,
      $$LevelProgressTableTableCreateCompanionBuilder,
      $$LevelProgressTableTableUpdateCompanionBuilder,
      (
        LevelProgressRow,
        BaseReferences<
          _$AppDatabase,
          $LevelProgressTableTable,
          LevelProgressRow
        >,
      ),
      LevelProgressRow,
      PrefetchHooks Function()
    >;
typedef $$CurrencyLedgerTableTableCreateCompanionBuilder =
    CurrencyLedgerTableCompanion Function({
      Value<int> id,
      required Currency currency,
      required int amount,
      required String reason,
      Value<String?> referenceId,
      required DateTime createdAt,
    });
typedef $$CurrencyLedgerTableTableUpdateCompanionBuilder =
    CurrencyLedgerTableCompanion Function({
      Value<int> id,
      Value<Currency> currency,
      Value<int> amount,
      Value<String> reason,
      Value<String?> referenceId,
      Value<DateTime> createdAt,
    });

class $$CurrencyLedgerTableTableFilterComposer
    extends Composer<_$AppDatabase, $CurrencyLedgerTableTable> {
  $$CurrencyLedgerTableTableFilterComposer({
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

  ColumnWithTypeConverterFilters<Currency, Currency, String> get currency =>
      $composableBuilder(
        column: $table.currency,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get referenceId => $composableBuilder(
    column: $table.referenceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CurrencyLedgerTableTableOrderingComposer
    extends Composer<_$AppDatabase, $CurrencyLedgerTableTable> {
  $$CurrencyLedgerTableTableOrderingComposer({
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

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referenceId => $composableBuilder(
    column: $table.referenceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CurrencyLedgerTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $CurrencyLedgerTableTable> {
  $$CurrencyLedgerTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Currency, String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get referenceId => $composableBuilder(
    column: $table.referenceId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$CurrencyLedgerTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CurrencyLedgerTableTable,
          CurrencyLedgerRow,
          $$CurrencyLedgerTableTableFilterComposer,
          $$CurrencyLedgerTableTableOrderingComposer,
          $$CurrencyLedgerTableTableAnnotationComposer,
          $$CurrencyLedgerTableTableCreateCompanionBuilder,
          $$CurrencyLedgerTableTableUpdateCompanionBuilder,
          (
            CurrencyLedgerRow,
            BaseReferences<
              _$AppDatabase,
              $CurrencyLedgerTableTable,
              CurrencyLedgerRow
            >,
          ),
          CurrencyLedgerRow,
          PrefetchHooks Function()
        > {
  $$CurrencyLedgerTableTableTableManager(
    _$AppDatabase db,
    $CurrencyLedgerTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CurrencyLedgerTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CurrencyLedgerTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CurrencyLedgerTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<Currency> currency = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String> reason = const Value.absent(),
                Value<String?> referenceId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => CurrencyLedgerTableCompanion(
                id: id,
                currency: currency,
                amount: amount,
                reason: reason,
                referenceId: referenceId,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required Currency currency,
                required int amount,
                required String reason,
                Value<String?> referenceId = const Value.absent(),
                required DateTime createdAt,
              }) => CurrencyLedgerTableCompanion.insert(
                id: id,
                currency: currency,
                amount: amount,
                reason: reason,
                referenceId: referenceId,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CurrencyLedgerTableTable, CurrencyLedgerRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $CurrencyLedgerTableTable,
                    CurrencyLedgerRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CurrencyLedgerTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CurrencyLedgerTableTable,
      CurrencyLedgerRow,
      $$CurrencyLedgerTableTableFilterComposer,
      $$CurrencyLedgerTableTableOrderingComposer,
      $$CurrencyLedgerTableTableAnnotationComposer,
      $$CurrencyLedgerTableTableCreateCompanionBuilder,
      $$CurrencyLedgerTableTableUpdateCompanionBuilder,
      (
        CurrencyLedgerRow,
        BaseReferences<
          _$AppDatabase,
          $CurrencyLedgerTableTable,
          CurrencyLedgerRow
        >,
      ),
      CurrencyLedgerRow,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsTableTableCreateCompanionBuilder =
    AppSettingsTableCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$AppSettingsTableTableUpdateCompanionBuilder =
    AppSettingsTableCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$AppSettingsTableTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppSettingsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTableTable,
          AppSettingRow,
          $$AppSettingsTableTableFilterComposer,
          $$AppSettingsTableTableOrderingComposer,
          $$AppSettingsTableTableAnnotationComposer,
          $$AppSettingsTableTableCreateCompanionBuilder,
          $$AppSettingsTableTableUpdateCompanionBuilder,
          (
            AppSettingRow,
            BaseReferences<
              _$AppDatabase,
              $AppSettingsTableTable,
              AppSettingRow
            >,
          ),
          AppSettingRow,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableTableManager(
    _$AppDatabase db,
    $AppSettingsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => AppSettingsTableCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsTableCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTableTable, AppSettingRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AppSettingsTableTable,
                    AppSettingRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTableTable,
      AppSettingRow,
      $$AppSettingsTableTableFilterComposer,
      $$AppSettingsTableTableOrderingComposer,
      $$AppSettingsTableTableAnnotationComposer,
      $$AppSettingsTableTableCreateCompanionBuilder,
      $$AppSettingsTableTableUpdateCompanionBuilder,
      (
        AppSettingRow,
        BaseReferences<_$AppDatabase, $AppSettingsTableTable, AppSettingRow>,
      ),
      AppSettingRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$LevelProgressTableTableTableManager get levelProgressTable =>
      $$LevelProgressTableTableTableManager(_db, _db.levelProgressTable);
  $$CurrencyLedgerTableTableTableManager get currencyLedgerTable =>
      $$CurrencyLedgerTableTableTableManager(_db, _db.currencyLedgerTable);
  $$AppSettingsTableTableTableManager get appSettingsTable =>
      $$AppSettingsTableTableTableManager(_db, _db.appSettingsTable);
}

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'telemetry_database.dart';

// ignore_for_file: type=lint
class $LogEntriesTable extends LogEntries with TableInfo<$LogEntriesTable, LogEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LogEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _timeMeta = const VerificationMeta('time');
  @override
  late final GeneratedColumn<int> time = GeneratedColumn<int>(
    'time',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<int> level = GeneratedColumn<int>(
    'level',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _messageMeta = const VerificationMeta('message');
  @override
  late final GeneratedColumn<String> message = GeneratedColumn<String>(
    'message',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stackMeta = const VerificationMeta('stack');
  @override
  late final GeneratedColumn<String> stack = GeneratedColumn<String>(
    'stack',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, time, level, message, stack];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'log_entries';
  @override
  VerificationContext validateIntegrity(Insertable<LogEntry> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('time')) {
      context.handle(_timeMeta, time.isAcceptableOrUnknown(data['time']!, _timeMeta));
    } else if (isInserting) {
      context.missing(_timeMeta);
    }
    if (data.containsKey('level')) {
      context.handle(_levelMeta, level.isAcceptableOrUnknown(data['level']!, _levelMeta));
    } else if (isInserting) {
      context.missing(_levelMeta);
    }
    if (data.containsKey('message')) {
      context.handle(_messageMeta, message.isAcceptableOrUnknown(data['message']!, _messageMeta));
    } else if (isInserting) {
      context.missing(_messageMeta);
    }
    if (data.containsKey('stack')) {
      context.handle(_stackMeta, stack.isAcceptableOrUnknown(data['stack']!, _stackMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LogEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LogEntry(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      time: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}time'])!,
      level: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}level'])!,
      message: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message'],
      )!,
      stack: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stack'],
      ),
    );
  }

  @override
  $LogEntriesTable createAlias(String alias) {
    return $LogEntriesTable(attachedDatabase, alias);
  }
}

class LogEntry extends DataClass implements Insertable<LogEntry> {
  final int id;

  /// Time, milliseconds since the epoch, UTC.
  final int time;

  /// `LogLevel.level` from the `l` package.
  final int level;
  final String message;
  final String? stack;
  const LogEntry({
    required this.id,
    required this.time,
    required this.level,
    required this.message,
    this.stack,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['time'] = Variable<int>(time);
    map['level'] = Variable<int>(level);
    map['message'] = Variable<String>(message);
    if (!nullToAbsent || stack != null) {
      map['stack'] = Variable<String>(stack);
    }
    return map;
  }

  LogEntriesCompanion toCompanion(bool nullToAbsent) {
    return LogEntriesCompanion(
      id: Value(id),
      time: Value(time),
      level: Value(level),
      message: Value(message),
      stack: stack == null && nullToAbsent ? const Value.absent() : Value(stack),
    );
  }

  factory LogEntry.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LogEntry(
      id: serializer.fromJson<int>(json['id']),
      time: serializer.fromJson<int>(json['time']),
      level: serializer.fromJson<int>(json['level']),
      message: serializer.fromJson<String>(json['message']),
      stack: serializer.fromJson<String?>(json['stack']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'time': serializer.toJson<int>(time),
      'level': serializer.toJson<int>(level),
      'message': serializer.toJson<String>(message),
      'stack': serializer.toJson<String?>(stack),
    };
  }

  LogEntry copyWith({
    int? id,
    int? time,
    int? level,
    String? message,
    Value<String?> stack = const Value.absent(),
  }) => LogEntry(
    id: id ?? this.id,
    time: time ?? this.time,
    level: level ?? this.level,
    message: message ?? this.message,
    stack: stack.present ? stack.value : this.stack,
  );
  LogEntry copyWithCompanion(LogEntriesCompanion data) {
    return LogEntry(
      id: data.id.present ? data.id.value : this.id,
      time: data.time.present ? data.time.value : this.time,
      level: data.level.present ? data.level.value : this.level,
      message: data.message.present ? data.message.value : this.message,
      stack: data.stack.present ? data.stack.value : this.stack,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LogEntry(')
          ..write('id: $id, ')
          ..write('time: $time, ')
          ..write('level: $level, ')
          ..write('message: $message, ')
          ..write('stack: $stack')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, time, level, message, stack);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LogEntry &&
          other.id == this.id &&
          other.time == this.time &&
          other.level == this.level &&
          other.message == this.message &&
          other.stack == this.stack);
}

class LogEntriesCompanion extends UpdateCompanion<LogEntry> {
  final Value<int> id;
  final Value<int> time;
  final Value<int> level;
  final Value<String> message;
  final Value<String?> stack;
  const LogEntriesCompanion({
    this.id = const Value.absent(),
    this.time = const Value.absent(),
    this.level = const Value.absent(),
    this.message = const Value.absent(),
    this.stack = const Value.absent(),
  });
  LogEntriesCompanion.insert({
    this.id = const Value.absent(),
    required int time,
    required int level,
    required String message,
    this.stack = const Value.absent(),
  }) : time = Value(time),
       level = Value(level),
       message = Value(message);
  static Insertable<LogEntry> custom({
    Expression<int>? id,
    Expression<int>? time,
    Expression<int>? level,
    Expression<String>? message,
    Expression<String>? stack,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (time != null) 'time': time,
      if (level != null) 'level': level,
      if (message != null) 'message': message,
      if (stack != null) 'stack': stack,
    });
  }

  LogEntriesCompanion copyWith({
    Value<int>? id,
    Value<int>? time,
    Value<int>? level,
    Value<String>? message,
    Value<String?>? stack,
  }) {
    return LogEntriesCompanion(
      id: id ?? this.id,
      time: time ?? this.time,
      level: level ?? this.level,
      message: message ?? this.message,
      stack: stack ?? this.stack,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (time.present) {
      map['time'] = Variable<int>(time.value);
    }
    if (level.present) {
      map['level'] = Variable<int>(level.value);
    }
    if (message.present) {
      map['message'] = Variable<String>(message.value);
    }
    if (stack.present) {
      map['stack'] = Variable<String>(stack.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LogEntriesCompanion(')
          ..write('id: $id, ')
          ..write('time: $time, ')
          ..write('level: $level, ')
          ..write('message: $message, ')
          ..write('stack: $stack')
          ..write(')'))
        .toString();
  }
}

class $ErrorOutboxEntriesTable extends ErrorOutboxEntries
    with TableInfo<$ErrorOutboxEntriesTable, ErrorOutboxEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ErrorOutboxEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _fingerprintMeta = const VerificationMeta('fingerprint');
  @override
  late final GeneratedColumn<String> fingerprint = GeneratedColumn<String>(
    'fingerprint',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _firstAtMeta = const VerificationMeta('firstAt');
  @override
  late final GeneratedColumn<int> firstAt = GeneratedColumn<int>(
    'first_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastAtMeta = const VerificationMeta('lastAt');
  @override
  late final GeneratedColumn<int> lastAt = GeneratedColumn<int>(
    'last_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _countMeta = const VerificationMeta('count');
  @override
  late final GeneratedColumn<int> count = GeneratedColumn<int>(
    'count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta('attempts');
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<String> level = GeneratedColumn<String>(
    'level',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _messageMeta = const VerificationMeta('message');
  @override
  late final GeneratedColumn<String> message = GeneratedColumn<String>(
    'message',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stackMeta = const VerificationMeta('stack');
  @override
  late final GeneratedColumn<String> stack = GeneratedColumn<String>(
    'stack',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hintMeta = const VerificationMeta('hint');
  @override
  late final GeneratedColumn<String> hint = GeneratedColumn<String>(
    'hint',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _breadcrumbsMeta = const VerificationMeta('breadcrumbs');
  @override
  late final GeneratedColumn<String> breadcrumbs = GeneratedColumn<String>(
    'breadcrumbs',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _appVersionMeta = const VerificationMeta('appVersion');
  @override
  late final GeneratedColumn<String> appVersion = GeneratedColumn<String>(
    'app_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _platformMeta = const VerificationMeta('platform');
  @override
  late final GeneratedColumn<String> platform = GeneratedColumn<String>(
    'platform',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    fingerprint,
    firstAt,
    lastAt,
    count,
    attempts,
    level,
    type,
    message,
    stack,
    hint,
    breadcrumbs,
    appVersion,
    platform,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'error_outbox_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<ErrorOutboxEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('fingerprint')) {
      context.handle(
        _fingerprintMeta,
        fingerprint.isAcceptableOrUnknown(data['fingerprint']!, _fingerprintMeta),
      );
    } else if (isInserting) {
      context.missing(_fingerprintMeta);
    }
    if (data.containsKey('first_at')) {
      context.handle(_firstAtMeta, firstAt.isAcceptableOrUnknown(data['first_at']!, _firstAtMeta));
    } else if (isInserting) {
      context.missing(_firstAtMeta);
    }
    if (data.containsKey('last_at')) {
      context.handle(_lastAtMeta, lastAt.isAcceptableOrUnknown(data['last_at']!, _lastAtMeta));
    } else if (isInserting) {
      context.missing(_lastAtMeta);
    }
    if (data.containsKey('count')) {
      context.handle(_countMeta, count.isAcceptableOrUnknown(data['count']!, _countMeta));
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('level')) {
      context.handle(_levelMeta, level.isAcceptableOrUnknown(data['level']!, _levelMeta));
    } else if (isInserting) {
      context.missing(_levelMeta);
    }
    if (data.containsKey('type')) {
      context.handle(_typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('message')) {
      context.handle(_messageMeta, message.isAcceptableOrUnknown(data['message']!, _messageMeta));
    } else if (isInserting) {
      context.missing(_messageMeta);
    }
    if (data.containsKey('stack')) {
      context.handle(_stackMeta, stack.isAcceptableOrUnknown(data['stack']!, _stackMeta));
    } else if (isInserting) {
      context.missing(_stackMeta);
    }
    if (data.containsKey('hint')) {
      context.handle(_hintMeta, hint.isAcceptableOrUnknown(data['hint']!, _hintMeta));
    }
    if (data.containsKey('breadcrumbs')) {
      context.handle(
        _breadcrumbsMeta,
        breadcrumbs.isAcceptableOrUnknown(data['breadcrumbs']!, _breadcrumbsMeta),
      );
    } else if (isInserting) {
      context.missing(_breadcrumbsMeta);
    }
    if (data.containsKey('app_version')) {
      context.handle(
        _appVersionMeta,
        appVersion.isAcceptableOrUnknown(data['app_version']!, _appVersionMeta),
      );
    } else if (isInserting) {
      context.missing(_appVersionMeta);
    }
    if (data.containsKey('platform')) {
      context.handle(
        _platformMeta,
        platform.isAcceptableOrUnknown(data['platform']!, _platformMeta),
      );
    } else if (isInserting) {
      context.missing(_platformMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ErrorOutboxEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ErrorOutboxEntry(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      fingerprint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fingerprint'],
      )!,
      firstAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}first_at'],
      )!,
      lastAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_at'],
      )!,
      count: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}count'])!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}level'],
      )!,
      type: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      message: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message'],
      )!,
      stack: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stack'],
      )!,
      hint: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}hint']),
      breadcrumbs: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}breadcrumbs'],
      )!,
      appVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}app_version'],
      )!,
      platform: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}platform'],
      )!,
    );
  }

  @override
  $ErrorOutboxEntriesTable createAlias(String alias) {
    return $ErrorOutboxEntriesTable(attachedDatabase, alias);
  }
}

class ErrorOutboxEntry extends DataClass implements Insertable<ErrorOutboxEntry> {
  final int id;
  final String fingerprint;

  /// Time of the first and the last occurrence, milliseconds since the epoch, UTC.
  final int firstAt;
  final int lastAt;
  final int count;

  /// How many times sending failed.
  final int attempts;

  /// The Sentry level: `error`, `fatal`, `warning`.
  final String level;
  final String type;
  final String message;
  final String stack;
  final String? hint;

  /// The last log lines before the error.
  final String breadcrumbs;
  final String appVersion;
  final String platform;
  const ErrorOutboxEntry({
    required this.id,
    required this.fingerprint,
    required this.firstAt,
    required this.lastAt,
    required this.count,
    required this.attempts,
    required this.level,
    required this.type,
    required this.message,
    required this.stack,
    this.hint,
    required this.breadcrumbs,
    required this.appVersion,
    required this.platform,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['fingerprint'] = Variable<String>(fingerprint);
    map['first_at'] = Variable<int>(firstAt);
    map['last_at'] = Variable<int>(lastAt);
    map['count'] = Variable<int>(count);
    map['attempts'] = Variable<int>(attempts);
    map['level'] = Variable<String>(level);
    map['type'] = Variable<String>(type);
    map['message'] = Variable<String>(message);
    map['stack'] = Variable<String>(stack);
    if (!nullToAbsent || hint != null) {
      map['hint'] = Variable<String>(hint);
    }
    map['breadcrumbs'] = Variable<String>(breadcrumbs);
    map['app_version'] = Variable<String>(appVersion);
    map['platform'] = Variable<String>(platform);
    return map;
  }

  ErrorOutboxEntriesCompanion toCompanion(bool nullToAbsent) {
    return ErrorOutboxEntriesCompanion(
      id: Value(id),
      fingerprint: Value(fingerprint),
      firstAt: Value(firstAt),
      lastAt: Value(lastAt),
      count: Value(count),
      attempts: Value(attempts),
      level: Value(level),
      type: Value(type),
      message: Value(message),
      stack: Value(stack),
      hint: hint == null && nullToAbsent ? const Value.absent() : Value(hint),
      breadcrumbs: Value(breadcrumbs),
      appVersion: Value(appVersion),
      platform: Value(platform),
    );
  }

  factory ErrorOutboxEntry.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ErrorOutboxEntry(
      id: serializer.fromJson<int>(json['id']),
      fingerprint: serializer.fromJson<String>(json['fingerprint']),
      firstAt: serializer.fromJson<int>(json['firstAt']),
      lastAt: serializer.fromJson<int>(json['lastAt']),
      count: serializer.fromJson<int>(json['count']),
      attempts: serializer.fromJson<int>(json['attempts']),
      level: serializer.fromJson<String>(json['level']),
      type: serializer.fromJson<String>(json['type']),
      message: serializer.fromJson<String>(json['message']),
      stack: serializer.fromJson<String>(json['stack']),
      hint: serializer.fromJson<String?>(json['hint']),
      breadcrumbs: serializer.fromJson<String>(json['breadcrumbs']),
      appVersion: serializer.fromJson<String>(json['appVersion']),
      platform: serializer.fromJson<String>(json['platform']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'fingerprint': serializer.toJson<String>(fingerprint),
      'firstAt': serializer.toJson<int>(firstAt),
      'lastAt': serializer.toJson<int>(lastAt),
      'count': serializer.toJson<int>(count),
      'attempts': serializer.toJson<int>(attempts),
      'level': serializer.toJson<String>(level),
      'type': serializer.toJson<String>(type),
      'message': serializer.toJson<String>(message),
      'stack': serializer.toJson<String>(stack),
      'hint': serializer.toJson<String?>(hint),
      'breadcrumbs': serializer.toJson<String>(breadcrumbs),
      'appVersion': serializer.toJson<String>(appVersion),
      'platform': serializer.toJson<String>(platform),
    };
  }

  ErrorOutboxEntry copyWith({
    int? id,
    String? fingerprint,
    int? firstAt,
    int? lastAt,
    int? count,
    int? attempts,
    String? level,
    String? type,
    String? message,
    String? stack,
    Value<String?> hint = const Value.absent(),
    String? breadcrumbs,
    String? appVersion,
    String? platform,
  }) => ErrorOutboxEntry(
    id: id ?? this.id,
    fingerprint: fingerprint ?? this.fingerprint,
    firstAt: firstAt ?? this.firstAt,
    lastAt: lastAt ?? this.lastAt,
    count: count ?? this.count,
    attempts: attempts ?? this.attempts,
    level: level ?? this.level,
    type: type ?? this.type,
    message: message ?? this.message,
    stack: stack ?? this.stack,
    hint: hint.present ? hint.value : this.hint,
    breadcrumbs: breadcrumbs ?? this.breadcrumbs,
    appVersion: appVersion ?? this.appVersion,
    platform: platform ?? this.platform,
  );
  ErrorOutboxEntry copyWithCompanion(ErrorOutboxEntriesCompanion data) {
    return ErrorOutboxEntry(
      id: data.id.present ? data.id.value : this.id,
      fingerprint: data.fingerprint.present ? data.fingerprint.value : this.fingerprint,
      firstAt: data.firstAt.present ? data.firstAt.value : this.firstAt,
      lastAt: data.lastAt.present ? data.lastAt.value : this.lastAt,
      count: data.count.present ? data.count.value : this.count,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      level: data.level.present ? data.level.value : this.level,
      type: data.type.present ? data.type.value : this.type,
      message: data.message.present ? data.message.value : this.message,
      stack: data.stack.present ? data.stack.value : this.stack,
      hint: data.hint.present ? data.hint.value : this.hint,
      breadcrumbs: data.breadcrumbs.present ? data.breadcrumbs.value : this.breadcrumbs,
      appVersion: data.appVersion.present ? data.appVersion.value : this.appVersion,
      platform: data.platform.present ? data.platform.value : this.platform,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ErrorOutboxEntry(')
          ..write('id: $id, ')
          ..write('fingerprint: $fingerprint, ')
          ..write('firstAt: $firstAt, ')
          ..write('lastAt: $lastAt, ')
          ..write('count: $count, ')
          ..write('attempts: $attempts, ')
          ..write('level: $level, ')
          ..write('type: $type, ')
          ..write('message: $message, ')
          ..write('stack: $stack, ')
          ..write('hint: $hint, ')
          ..write('breadcrumbs: $breadcrumbs, ')
          ..write('appVersion: $appVersion, ')
          ..write('platform: $platform')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    fingerprint,
    firstAt,
    lastAt,
    count,
    attempts,
    level,
    type,
    message,
    stack,
    hint,
    breadcrumbs,
    appVersion,
    platform,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ErrorOutboxEntry &&
          other.id == this.id &&
          other.fingerprint == this.fingerprint &&
          other.firstAt == this.firstAt &&
          other.lastAt == this.lastAt &&
          other.count == this.count &&
          other.attempts == this.attempts &&
          other.level == this.level &&
          other.type == this.type &&
          other.message == this.message &&
          other.stack == this.stack &&
          other.hint == this.hint &&
          other.breadcrumbs == this.breadcrumbs &&
          other.appVersion == this.appVersion &&
          other.platform == this.platform);
}

class ErrorOutboxEntriesCompanion extends UpdateCompanion<ErrorOutboxEntry> {
  final Value<int> id;
  final Value<String> fingerprint;
  final Value<int> firstAt;
  final Value<int> lastAt;
  final Value<int> count;
  final Value<int> attempts;
  final Value<String> level;
  final Value<String> type;
  final Value<String> message;
  final Value<String> stack;
  final Value<String?> hint;
  final Value<String> breadcrumbs;
  final Value<String> appVersion;
  final Value<String> platform;
  const ErrorOutboxEntriesCompanion({
    this.id = const Value.absent(),
    this.fingerprint = const Value.absent(),
    this.firstAt = const Value.absent(),
    this.lastAt = const Value.absent(),
    this.count = const Value.absent(),
    this.attempts = const Value.absent(),
    this.level = const Value.absent(),
    this.type = const Value.absent(),
    this.message = const Value.absent(),
    this.stack = const Value.absent(),
    this.hint = const Value.absent(),
    this.breadcrumbs = const Value.absent(),
    this.appVersion = const Value.absent(),
    this.platform = const Value.absent(),
  });
  ErrorOutboxEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String fingerprint,
    required int firstAt,
    required int lastAt,
    this.count = const Value.absent(),
    this.attempts = const Value.absent(),
    required String level,
    required String type,
    required String message,
    required String stack,
    this.hint = const Value.absent(),
    required String breadcrumbs,
    required String appVersion,
    required String platform,
  }) : fingerprint = Value(fingerprint),
       firstAt = Value(firstAt),
       lastAt = Value(lastAt),
       level = Value(level),
       type = Value(type),
       message = Value(message),
       stack = Value(stack),
       breadcrumbs = Value(breadcrumbs),
       appVersion = Value(appVersion),
       platform = Value(platform);
  static Insertable<ErrorOutboxEntry> custom({
    Expression<int>? id,
    Expression<String>? fingerprint,
    Expression<int>? firstAt,
    Expression<int>? lastAt,
    Expression<int>? count,
    Expression<int>? attempts,
    Expression<String>? level,
    Expression<String>? type,
    Expression<String>? message,
    Expression<String>? stack,
    Expression<String>? hint,
    Expression<String>? breadcrumbs,
    Expression<String>? appVersion,
    Expression<String>? platform,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (fingerprint != null) 'fingerprint': fingerprint,
      if (firstAt != null) 'first_at': firstAt,
      if (lastAt != null) 'last_at': lastAt,
      if (count != null) 'count': count,
      if (attempts != null) 'attempts': attempts,
      if (level != null) 'level': level,
      if (type != null) 'type': type,
      if (message != null) 'message': message,
      if (stack != null) 'stack': stack,
      if (hint != null) 'hint': hint,
      if (breadcrumbs != null) 'breadcrumbs': breadcrumbs,
      if (appVersion != null) 'app_version': appVersion,
      if (platform != null) 'platform': platform,
    });
  }

  ErrorOutboxEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? fingerprint,
    Value<int>? firstAt,
    Value<int>? lastAt,
    Value<int>? count,
    Value<int>? attempts,
    Value<String>? level,
    Value<String>? type,
    Value<String>? message,
    Value<String>? stack,
    Value<String?>? hint,
    Value<String>? breadcrumbs,
    Value<String>? appVersion,
    Value<String>? platform,
  }) {
    return ErrorOutboxEntriesCompanion(
      id: id ?? this.id,
      fingerprint: fingerprint ?? this.fingerprint,
      firstAt: firstAt ?? this.firstAt,
      lastAt: lastAt ?? this.lastAt,
      count: count ?? this.count,
      attempts: attempts ?? this.attempts,
      level: level ?? this.level,
      type: type ?? this.type,
      message: message ?? this.message,
      stack: stack ?? this.stack,
      hint: hint ?? this.hint,
      breadcrumbs: breadcrumbs ?? this.breadcrumbs,
      appVersion: appVersion ?? this.appVersion,
      platform: platform ?? this.platform,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (fingerprint.present) {
      map['fingerprint'] = Variable<String>(fingerprint.value);
    }
    if (firstAt.present) {
      map['first_at'] = Variable<int>(firstAt.value);
    }
    if (lastAt.present) {
      map['last_at'] = Variable<int>(lastAt.value);
    }
    if (count.present) {
      map['count'] = Variable<int>(count.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (level.present) {
      map['level'] = Variable<String>(level.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (message.present) {
      map['message'] = Variable<String>(message.value);
    }
    if (stack.present) {
      map['stack'] = Variable<String>(stack.value);
    }
    if (hint.present) {
      map['hint'] = Variable<String>(hint.value);
    }
    if (breadcrumbs.present) {
      map['breadcrumbs'] = Variable<String>(breadcrumbs.value);
    }
    if (appVersion.present) {
      map['app_version'] = Variable<String>(appVersion.value);
    }
    if (platform.present) {
      map['platform'] = Variable<String>(platform.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ErrorOutboxEntriesCompanion(')
          ..write('id: $id, ')
          ..write('fingerprint: $fingerprint, ')
          ..write('firstAt: $firstAt, ')
          ..write('lastAt: $lastAt, ')
          ..write('count: $count, ')
          ..write('attempts: $attempts, ')
          ..write('level: $level, ')
          ..write('type: $type, ')
          ..write('message: $message, ')
          ..write('stack: $stack, ')
          ..write('hint: $hint, ')
          ..write('breadcrumbs: $breadcrumbs, ')
          ..write('appVersion: $appVersion, ')
          ..write('platform: $platform')
          ..write(')'))
        .toString();
  }
}

abstract class _$TelemetryDatabase extends GeneratedDatabase {
  _$TelemetryDatabase(QueryExecutor e) : super(e);
  $TelemetryDatabaseManager get managers => $TelemetryDatabaseManager(this);
  late final $LogEntriesTable logEntries = $LogEntriesTable(this);
  late final $ErrorOutboxEntriesTable errorOutboxEntries = $ErrorOutboxEntriesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [logEntries, errorOutboxEntries];
}

typedef $$LogEntriesTableCreateCompanionBuilder = LogEntriesCompanion Function({
  Value<int> id,
  required int time,
  required int level,
  required String message,
  Value<String?> stack,
});
typedef $$LogEntriesTableUpdateCompanionBuilder = LogEntriesCompanion Function({
  Value<int> id,
  Value<int> time,
  Value<int> level,
  Value<String> message,
  Value<String?> stack,
});

class $$LogEntriesTableFilterComposer extends Composer<_$TelemetryDatabase, $LogEntriesTable> {
  $$LogEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get time =>
      $composableBuilder(column: $table.time, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get level =>
      $composableBuilder(column: $table.level, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get message =>
      $composableBuilder(column: $table.message, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get stack =>
      $composableBuilder(column: $table.stack, builder: (column) => ColumnFilters(column));
}

class $$LogEntriesTableOrderingComposer extends Composer<_$TelemetryDatabase, $LogEntriesTable> {
  $$LogEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get time =>
      $composableBuilder(column: $table.time, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get level =>
      $composableBuilder(column: $table.level, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get message =>
      $composableBuilder(column: $table.message, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get stack =>
      $composableBuilder(column: $table.stack, builder: (column) => ColumnOrderings(column));
}

class $$LogEntriesTableAnnotationComposer extends Composer<_$TelemetryDatabase, $LogEntriesTable> {
  $$LogEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get time =>
      $composableBuilder(column: $table.time, builder: (column) => column);

  GeneratedColumn<int> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<String> get message =>
      $composableBuilder(column: $table.message, builder: (column) => column);

  GeneratedColumn<String> get stack =>
      $composableBuilder(column: $table.stack, builder: (column) => column);
}

class $$LogEntriesTableTableManager
    extends
        RootTableManager<
          _$TelemetryDatabase,
          $LogEntriesTable,
          LogEntry,
          $$LogEntriesTableFilterComposer,
          $$LogEntriesTableOrderingComposer,
          $$LogEntriesTableAnnotationComposer,
          $$LogEntriesTableCreateCompanionBuilder,
          $$LogEntriesTableUpdateCompanionBuilder,
          (LogEntry, BaseReferences<_$TelemetryDatabase, $LogEntriesTable, LogEntry>),
          LogEntry,
          PrefetchHooks Function()
        > {
  $$LogEntriesTableTableManager(_$TelemetryDatabase db, $LogEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$LogEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$LogEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LogEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> time = const Value.absent(),
                Value<int> level = const Value.absent(),
                Value<String> message = const Value.absent(),
                Value<String?> stack = const Value.absent(),
              }) => LogEntriesCompanion(
                id: id,
                time: time,
                level: level,
                message: message,
                stack: stack,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int time,
                required int level,
                required String message,
                Value<String?> stack = const Value.absent(),
              }) => LogEntriesCompanion.insert(
                id: id,
                time: time,
                level: level,
                message: message,
                stack: stack,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LogEntriesTable, LogEntry>(table),
                  BaseReferences<_$TelemetryDatabase, $LogEntriesTable, LogEntry>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LogEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$TelemetryDatabase,
      $LogEntriesTable,
      LogEntry,
      $$LogEntriesTableFilterComposer,
      $$LogEntriesTableOrderingComposer,
      $$LogEntriesTableAnnotationComposer,
      $$LogEntriesTableCreateCompanionBuilder,
      $$LogEntriesTableUpdateCompanionBuilder,
      (LogEntry, BaseReferences<_$TelemetryDatabase, $LogEntriesTable, LogEntry>),
      LogEntry,
      PrefetchHooks Function()
    >;
typedef $$ErrorOutboxEntriesTableCreateCompanionBuilder = ErrorOutboxEntriesCompanion Function({
  Value<int> id,
  required String fingerprint,
  required int firstAt,
  required int lastAt,
  Value<int> count,
  Value<int> attempts,
  required String level,
  required String type,
  required String message,
  required String stack,
  Value<String?> hint,
  required String breadcrumbs,
  required String appVersion,
  required String platform,
});
typedef $$ErrorOutboxEntriesTableUpdateCompanionBuilder = ErrorOutboxEntriesCompanion Function({
  Value<int> id,
  Value<String> fingerprint,
  Value<int> firstAt,
  Value<int> lastAt,
  Value<int> count,
  Value<int> attempts,
  Value<String> level,
  Value<String> type,
  Value<String> message,
  Value<String> stack,
  Value<String?> hint,
  Value<String> breadcrumbs,
  Value<String> appVersion,
  Value<String> platform,
});

class $$ErrorOutboxEntriesTableFilterComposer
    extends Composer<_$TelemetryDatabase, $ErrorOutboxEntriesTable> {
  $$ErrorOutboxEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get fingerprint =>
      $composableBuilder(column: $table.fingerprint, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get firstAt =>
      $composableBuilder(column: $table.firstAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lastAt =>
      $composableBuilder(column: $table.lastAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get count =>
      $composableBuilder(column: $table.count, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get level =>
      $composableBuilder(column: $table.level, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get message =>
      $composableBuilder(column: $table.message, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get stack =>
      $composableBuilder(column: $table.stack, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get hint =>
      $composableBuilder(column: $table.hint, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get breadcrumbs =>
      $composableBuilder(column: $table.breadcrumbs, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get appVersion =>
      $composableBuilder(column: $table.appVersion, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get platform =>
      $composableBuilder(column: $table.platform, builder: (column) => ColumnFilters(column));
}

class $$ErrorOutboxEntriesTableOrderingComposer
    extends Composer<_$TelemetryDatabase, $ErrorOutboxEntriesTable> {
  $$ErrorOutboxEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fingerprint =>
      $composableBuilder(column: $table.fingerprint, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get firstAt =>
      $composableBuilder(column: $table.firstAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lastAt =>
      $composableBuilder(column: $table.lastAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get count =>
      $composableBuilder(column: $table.count, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get level =>
      $composableBuilder(column: $table.level, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get message =>
      $composableBuilder(column: $table.message, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get stack =>
      $composableBuilder(column: $table.stack, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get hint =>
      $composableBuilder(column: $table.hint, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get breadcrumbs =>
      $composableBuilder(column: $table.breadcrumbs, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get appVersion =>
      $composableBuilder(column: $table.appVersion, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get platform =>
      $composableBuilder(column: $table.platform, builder: (column) => ColumnOrderings(column));
}

class $$ErrorOutboxEntriesTableAnnotationComposer
    extends Composer<_$TelemetryDatabase, $ErrorOutboxEntriesTable> {
  $$ErrorOutboxEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fingerprint =>
      $composableBuilder(column: $table.fingerprint, builder: (column) => column);

  GeneratedColumn<int> get firstAt =>
      $composableBuilder(column: $table.firstAt, builder: (column) => column);

  GeneratedColumn<int> get lastAt =>
      $composableBuilder(column: $table.lastAt, builder: (column) => column);

  GeneratedColumn<int> get count =>
      $composableBuilder(column: $table.count, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<String> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get message =>
      $composableBuilder(column: $table.message, builder: (column) => column);

  GeneratedColumn<String> get stack =>
      $composableBuilder(column: $table.stack, builder: (column) => column);

  GeneratedColumn<String> get hint =>
      $composableBuilder(column: $table.hint, builder: (column) => column);

  GeneratedColumn<String> get breadcrumbs =>
      $composableBuilder(column: $table.breadcrumbs, builder: (column) => column);

  GeneratedColumn<String> get appVersion =>
      $composableBuilder(column: $table.appVersion, builder: (column) => column);

  GeneratedColumn<String> get platform =>
      $composableBuilder(column: $table.platform, builder: (column) => column);
}

class $$ErrorOutboxEntriesTableTableManager
    extends
        RootTableManager<
          _$TelemetryDatabase,
          $ErrorOutboxEntriesTable,
          ErrorOutboxEntry,
          $$ErrorOutboxEntriesTableFilterComposer,
          $$ErrorOutboxEntriesTableOrderingComposer,
          $$ErrorOutboxEntriesTableAnnotationComposer,
          $$ErrorOutboxEntriesTableCreateCompanionBuilder,
          $$ErrorOutboxEntriesTableUpdateCompanionBuilder,
          (
            ErrorOutboxEntry,
            BaseReferences<_$TelemetryDatabase, $ErrorOutboxEntriesTable, ErrorOutboxEntry>,
          ),
          ErrorOutboxEntry,
          PrefetchHooks Function()
        > {
  $$ErrorOutboxEntriesTableTableManager(_$TelemetryDatabase db, $ErrorOutboxEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ErrorOutboxEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ErrorOutboxEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ErrorOutboxEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> fingerprint = const Value.absent(),
                Value<int> firstAt = const Value.absent(),
                Value<int> lastAt = const Value.absent(),
                Value<int> count = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String> level = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> message = const Value.absent(),
                Value<String> stack = const Value.absent(),
                Value<String?> hint = const Value.absent(),
                Value<String> breadcrumbs = const Value.absent(),
                Value<String> appVersion = const Value.absent(),
                Value<String> platform = const Value.absent(),
              }) => ErrorOutboxEntriesCompanion(
                id: id,
                fingerprint: fingerprint,
                firstAt: firstAt,
                lastAt: lastAt,
                count: count,
                attempts: attempts,
                level: level,
                type: type,
                message: message,
                stack: stack,
                hint: hint,
                breadcrumbs: breadcrumbs,
                appVersion: appVersion,
                platform: platform,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String fingerprint,
                required int firstAt,
                required int lastAt,
                Value<int> count = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                required String level,
                required String type,
                required String message,
                required String stack,
                Value<String?> hint = const Value.absent(),
                required String breadcrumbs,
                required String appVersion,
                required String platform,
              }) => ErrorOutboxEntriesCompanion.insert(
                id: id,
                fingerprint: fingerprint,
                firstAt: firstAt,
                lastAt: lastAt,
                count: count,
                attempts: attempts,
                level: level,
                type: type,
                message: message,
                stack: stack,
                hint: hint,
                breadcrumbs: breadcrumbs,
                appVersion: appVersion,
                platform: platform,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ErrorOutboxEntriesTable, ErrorOutboxEntry>(table),
                  BaseReferences<_$TelemetryDatabase, $ErrorOutboxEntriesTable, ErrorOutboxEntry>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ErrorOutboxEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$TelemetryDatabase,
      $ErrorOutboxEntriesTable,
      ErrorOutboxEntry,
      $$ErrorOutboxEntriesTableFilterComposer,
      $$ErrorOutboxEntriesTableOrderingComposer,
      $$ErrorOutboxEntriesTableAnnotationComposer,
      $$ErrorOutboxEntriesTableCreateCompanionBuilder,
      $$ErrorOutboxEntriesTableUpdateCompanionBuilder,
      (
        ErrorOutboxEntry,
        BaseReferences<_$TelemetryDatabase, $ErrorOutboxEntriesTable, ErrorOutboxEntry>,
      ),
      ErrorOutboxEntry,
      PrefetchHooks Function()
    >;

class $TelemetryDatabaseManager {
  final _$TelemetryDatabase _db;
  $TelemetryDatabaseManager(this._db);
  $$LogEntriesTableTableManager get logEntries =>
      $$LogEntriesTableTableManager(_db, _db.logEntries);
  $$ErrorOutboxEntriesTableTableManager get errorOutboxEntries =>
      $$ErrorOutboxEntriesTableTableManager(_db, _db.errorOutboxEntries);
}

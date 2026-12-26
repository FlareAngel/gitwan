// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ReposCacheTable extends ReposCache
    with TableInfo<$ReposCacheTable, ReposCacheData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReposCacheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _repoIdMeta = const VerificationMeta('repoId');
  @override
  late final GeneratedColumn<String> repoId = GeneratedColumn<String>(
    'repo_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
    defaultValue: const Constant('ai'),
  );
  static const VerificationMeta _starsMeta = const VerificationMeta('stars');
  @override
  late final GeneratedColumn<int> stars = GeneratedColumn<int>(
    'stars',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta(
    'fetchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    repoId,
    payloadJson,
    category,
    stars,
    fetchedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'repos_cache';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReposCacheData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('repo_id')) {
      context.handle(
        _repoIdMeta,
        repoId.isAcceptableOrUnknown(data['repo_id']!, _repoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_repoIdMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('stars')) {
      context.handle(
        _starsMeta,
        stars.isAcceptableOrUnknown(data['stars']!, _starsMeta),
      );
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {repoId};
  @override
  ReposCacheData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReposCacheData(
      repoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}repo_id'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      stars: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stars'],
      )!,
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fetched_at'],
      )!,
    );
  }

  @override
  $ReposCacheTable createAlias(String alias) {
    return $ReposCacheTable(attachedDatabase, alias);
  }
}

class ReposCacheData extends DataClass implements Insertable<ReposCacheData> {
  final String repoId;
  final String payloadJson;
  final String category;
  final int stars;
  final DateTime fetchedAt;
  const ReposCacheData({
    required this.repoId,
    required this.payloadJson,
    required this.category,
    required this.stars,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['repo_id'] = Variable<String>(repoId);
    map['payload_json'] = Variable<String>(payloadJson);
    map['category'] = Variable<String>(category);
    map['stars'] = Variable<int>(stars);
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    return map;
  }

  ReposCacheCompanion toCompanion(bool nullToAbsent) {
    return ReposCacheCompanion(
      repoId: Value(repoId),
      payloadJson: Value(payloadJson),
      category: Value(category),
      stars: Value(stars),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory ReposCacheData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReposCacheData(
      repoId: serializer.fromJson<String>(json['repoId']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      category: serializer.fromJson<String>(json['category']),
      stars: serializer.fromJson<int>(json['stars']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'repoId': serializer.toJson<String>(repoId),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'category': serializer.toJson<String>(category),
      'stars': serializer.toJson<int>(stars),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
    };
  }

  ReposCacheData copyWith({
    String? repoId,
    String? payloadJson,
    String? category,
    int? stars,
    DateTime? fetchedAt,
  }) => ReposCacheData(
    repoId: repoId ?? this.repoId,
    payloadJson: payloadJson ?? this.payloadJson,
    category: category ?? this.category,
    stars: stars ?? this.stars,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
  ReposCacheData copyWithCompanion(ReposCacheCompanion data) {
    return ReposCacheData(
      repoId: data.repoId.present ? data.repoId.value : this.repoId,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      category: data.category.present ? data.category.value : this.category,
      stars: data.stars.present ? data.stars.value : this.stars,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReposCacheData(')
          ..write('repoId: $repoId, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('category: $category, ')
          ..write('stars: $stars, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(repoId, payloadJson, category, stars, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReposCacheData &&
          other.repoId == this.repoId &&
          other.payloadJson == this.payloadJson &&
          other.category == this.category &&
          other.stars == this.stars &&
          other.fetchedAt == this.fetchedAt);
}

class ReposCacheCompanion extends UpdateCompanion<ReposCacheData> {
  final Value<String> repoId;
  final Value<String> payloadJson;
  final Value<String> category;
  final Value<int> stars;
  final Value<DateTime> fetchedAt;
  final Value<int> rowid;
  const ReposCacheCompanion({
    this.repoId = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.category = const Value.absent(),
    this.stars = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReposCacheCompanion.insert({
    required String repoId,
    required String payloadJson,
    this.category = const Value.absent(),
    this.stars = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : repoId = Value(repoId),
       payloadJson = Value(payloadJson);
  static Insertable<ReposCacheData> custom({
    Expression<String>? repoId,
    Expression<String>? payloadJson,
    Expression<String>? category,
    Expression<int>? stars,
    Expression<DateTime>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (repoId != null) 'repo_id': repoId,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (category != null) 'category': category,
      if (stars != null) 'stars': stars,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReposCacheCompanion copyWith({
    Value<String>? repoId,
    Value<String>? payloadJson,
    Value<String>? category,
    Value<int>? stars,
    Value<DateTime>? fetchedAt,
    Value<int>? rowid,
  }) {
    return ReposCacheCompanion(
      repoId: repoId ?? this.repoId,
      payloadJson: payloadJson ?? this.payloadJson,
      category: category ?? this.category,
      stars: stars ?? this.stars,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (repoId.present) {
      map['repo_id'] = Variable<String>(repoId.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (stars.present) {
      map['stars'] = Variable<int>(stars.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReposCacheCompanion(')
          ..write('repoId: $repoId, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('category: $category, ')
          ..write('stars: $stars, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReadmeOfflineTable extends ReadmeOffline
    with TableInfo<$ReadmeOfflineTable, ReadmeOfflineData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadmeOfflineTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _repoIdMeta = const VerificationMeta('repoId');
  @override
  late final GeneratedColumn<String> repoId = GeneratedColumn<String>(
    'repo_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rawMarkdownMeta = const VerificationMeta(
    'rawMarkdown',
  );
  @override
  late final GeneratedColumn<String> rawMarkdown = GeneratedColumn<String>(
    'raw_markdown',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _zhMarkdownMeta = const VerificationMeta(
    'zhMarkdown',
  );
  @override
  late final GeneratedColumn<String> zhMarkdown = GeneratedColumn<String>(
    'zh_markdown',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _zhPathMeta = const VerificationMeta('zhPath');
  @override
  late final GeneratedColumn<String> zhPath = GeneratedColumn<String>(
    'zh_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cleanedTextMeta = const VerificationMeta(
    'cleanedText',
  );
  @override
  late final GeneratedColumn<String> cleanedText = GeneratedColumn<String>(
    'cleaned_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta(
    'sizeBytes',
  );
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _cachedAtMeta = const VerificationMeta(
    'cachedAt',
  );
  @override
  late final GeneratedColumn<DateTime> cachedAt = GeneratedColumn<DateTime>(
    'cached_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    repoId,
    rawMarkdown,
    zhMarkdown,
    zhPath,
    cleanedText,
    sizeBytes,
    cachedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'readme_offline';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReadmeOfflineData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('repo_id')) {
      context.handle(
        _repoIdMeta,
        repoId.isAcceptableOrUnknown(data['repo_id']!, _repoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_repoIdMeta);
    }
    if (data.containsKey('raw_markdown')) {
      context.handle(
        _rawMarkdownMeta,
        rawMarkdown.isAcceptableOrUnknown(
          data['raw_markdown']!,
          _rawMarkdownMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_rawMarkdownMeta);
    }
    if (data.containsKey('zh_markdown')) {
      context.handle(
        _zhMarkdownMeta,
        zhMarkdown.isAcceptableOrUnknown(data['zh_markdown']!, _zhMarkdownMeta),
      );
    }
    if (data.containsKey('zh_path')) {
      context.handle(
        _zhPathMeta,
        zhPath.isAcceptableOrUnknown(data['zh_path']!, _zhPathMeta),
      );
    }
    if (data.containsKey('cleaned_text')) {
      context.handle(
        _cleanedTextMeta,
        cleanedText.isAcceptableOrUnknown(
          data['cleaned_text']!,
          _cleanedTextMeta,
        ),
      );
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
      );
    }
    if (data.containsKey('cached_at')) {
      context.handle(
        _cachedAtMeta,
        cachedAt.isAcceptableOrUnknown(data['cached_at']!, _cachedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {repoId};
  @override
  ReadmeOfflineData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReadmeOfflineData(
      repoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}repo_id'],
      )!,
      rawMarkdown: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_markdown'],
      )!,
      zhMarkdown: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}zh_markdown'],
      ),
      zhPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}zh_path'],
      ),
      cleanedText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cleaned_text'],
      )!,
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      )!,
      cachedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cached_at'],
      )!,
    );
  }

  @override
  $ReadmeOfflineTable createAlias(String alias) {
    return $ReadmeOfflineTable(attachedDatabase, alias);
  }
}

class ReadmeOfflineData extends DataClass
    implements Insertable<ReadmeOfflineData> {
  final String repoId;
  final String rawMarkdown;
  final String? zhMarkdown;
  final String? zhPath;
  final String cleanedText;
  final int sizeBytes;
  final DateTime cachedAt;
  const ReadmeOfflineData({
    required this.repoId,
    required this.rawMarkdown,
    this.zhMarkdown,
    this.zhPath,
    required this.cleanedText,
    required this.sizeBytes,
    required this.cachedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['repo_id'] = Variable<String>(repoId);
    map['raw_markdown'] = Variable<String>(rawMarkdown);
    if (!nullToAbsent || zhMarkdown != null) {
      map['zh_markdown'] = Variable<String>(zhMarkdown);
    }
    if (!nullToAbsent || zhPath != null) {
      map['zh_path'] = Variable<String>(zhPath);
    }
    map['cleaned_text'] = Variable<String>(cleanedText);
    map['size_bytes'] = Variable<int>(sizeBytes);
    map['cached_at'] = Variable<DateTime>(cachedAt);
    return map;
  }

  ReadmeOfflineCompanion toCompanion(bool nullToAbsent) {
    return ReadmeOfflineCompanion(
      repoId: Value(repoId),
      rawMarkdown: Value(rawMarkdown),
      zhMarkdown: zhMarkdown == null && nullToAbsent
          ? const Value.absent()
          : Value(zhMarkdown),
      zhPath: zhPath == null && nullToAbsent
          ? const Value.absent()
          : Value(zhPath),
      cleanedText: Value(cleanedText),
      sizeBytes: Value(sizeBytes),
      cachedAt: Value(cachedAt),
    );
  }

  factory ReadmeOfflineData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReadmeOfflineData(
      repoId: serializer.fromJson<String>(json['repoId']),
      rawMarkdown: serializer.fromJson<String>(json['rawMarkdown']),
      zhMarkdown: serializer.fromJson<String?>(json['zhMarkdown']),
      zhPath: serializer.fromJson<String?>(json['zhPath']),
      cleanedText: serializer.fromJson<String>(json['cleanedText']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      cachedAt: serializer.fromJson<DateTime>(json['cachedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'repoId': serializer.toJson<String>(repoId),
      'rawMarkdown': serializer.toJson<String>(rawMarkdown),
      'zhMarkdown': serializer.toJson<String?>(zhMarkdown),
      'zhPath': serializer.toJson<String?>(zhPath),
      'cleanedText': serializer.toJson<String>(cleanedText),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'cachedAt': serializer.toJson<DateTime>(cachedAt),
    };
  }

  ReadmeOfflineData copyWith({
    String? repoId,
    String? rawMarkdown,
    Value<String?> zhMarkdown = const Value.absent(),
    Value<String?> zhPath = const Value.absent(),
    String? cleanedText,
    int? sizeBytes,
    DateTime? cachedAt,
  }) => ReadmeOfflineData(
    repoId: repoId ?? this.repoId,
    rawMarkdown: rawMarkdown ?? this.rawMarkdown,
    zhMarkdown: zhMarkdown.present ? zhMarkdown.value : this.zhMarkdown,
    zhPath: zhPath.present ? zhPath.value : this.zhPath,
    cleanedText: cleanedText ?? this.cleanedText,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    cachedAt: cachedAt ?? this.cachedAt,
  );
  ReadmeOfflineData copyWithCompanion(ReadmeOfflineCompanion data) {
    return ReadmeOfflineData(
      repoId: data.repoId.present ? data.repoId.value : this.repoId,
      rawMarkdown: data.rawMarkdown.present
          ? data.rawMarkdown.value
          : this.rawMarkdown,
      zhMarkdown: data.zhMarkdown.present
          ? data.zhMarkdown.value
          : this.zhMarkdown,
      zhPath: data.zhPath.present ? data.zhPath.value : this.zhPath,
      cleanedText: data.cleanedText.present
          ? data.cleanedText.value
          : this.cleanedText,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      cachedAt: data.cachedAt.present ? data.cachedAt.value : this.cachedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReadmeOfflineData(')
          ..write('repoId: $repoId, ')
          ..write('rawMarkdown: $rawMarkdown, ')
          ..write('zhMarkdown: $zhMarkdown, ')
          ..write('zhPath: $zhPath, ')
          ..write('cleanedText: $cleanedText, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('cachedAt: $cachedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    repoId,
    rawMarkdown,
    zhMarkdown,
    zhPath,
    cleanedText,
    sizeBytes,
    cachedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReadmeOfflineData &&
          other.repoId == this.repoId &&
          other.rawMarkdown == this.rawMarkdown &&
          other.zhMarkdown == this.zhMarkdown &&
          other.zhPath == this.zhPath &&
          other.cleanedText == this.cleanedText &&
          other.sizeBytes == this.sizeBytes &&
          other.cachedAt == this.cachedAt);
}

class ReadmeOfflineCompanion extends UpdateCompanion<ReadmeOfflineData> {
  final Value<String> repoId;
  final Value<String> rawMarkdown;
  final Value<String?> zhMarkdown;
  final Value<String?> zhPath;
  final Value<String> cleanedText;
  final Value<int> sizeBytes;
  final Value<DateTime> cachedAt;
  final Value<int> rowid;
  const ReadmeOfflineCompanion({
    this.repoId = const Value.absent(),
    this.rawMarkdown = const Value.absent(),
    this.zhMarkdown = const Value.absent(),
    this.zhPath = const Value.absent(),
    this.cleanedText = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.cachedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReadmeOfflineCompanion.insert({
    required String repoId,
    required String rawMarkdown,
    this.zhMarkdown = const Value.absent(),
    this.zhPath = const Value.absent(),
    this.cleanedText = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.cachedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : repoId = Value(repoId),
       rawMarkdown = Value(rawMarkdown);
  static Insertable<ReadmeOfflineData> custom({
    Expression<String>? repoId,
    Expression<String>? rawMarkdown,
    Expression<String>? zhMarkdown,
    Expression<String>? zhPath,
    Expression<String>? cleanedText,
    Expression<int>? sizeBytes,
    Expression<DateTime>? cachedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (repoId != null) 'repo_id': repoId,
      if (rawMarkdown != null) 'raw_markdown': rawMarkdown,
      if (zhMarkdown != null) 'zh_markdown': zhMarkdown,
      if (zhPath != null) 'zh_path': zhPath,
      if (cleanedText != null) 'cleaned_text': cleanedText,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (cachedAt != null) 'cached_at': cachedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReadmeOfflineCompanion copyWith({
    Value<String>? repoId,
    Value<String>? rawMarkdown,
    Value<String?>? zhMarkdown,
    Value<String?>? zhPath,
    Value<String>? cleanedText,
    Value<int>? sizeBytes,
    Value<DateTime>? cachedAt,
    Value<int>? rowid,
  }) {
    return ReadmeOfflineCompanion(
      repoId: repoId ?? this.repoId,
      rawMarkdown: rawMarkdown ?? this.rawMarkdown,
      zhMarkdown: zhMarkdown ?? this.zhMarkdown,
      zhPath: zhPath ?? this.zhPath,
      cleanedText: cleanedText ?? this.cleanedText,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      cachedAt: cachedAt ?? this.cachedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (repoId.present) {
      map['repo_id'] = Variable<String>(repoId.value);
    }
    if (rawMarkdown.present) {
      map['raw_markdown'] = Variable<String>(rawMarkdown.value);
    }
    if (zhMarkdown.present) {
      map['zh_markdown'] = Variable<String>(zhMarkdown.value);
    }
    if (zhPath.present) {
      map['zh_path'] = Variable<String>(zhPath.value);
    }
    if (cleanedText.present) {
      map['cleaned_text'] = Variable<String>(cleanedText.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (cachedAt.present) {
      map['cached_at'] = Variable<DateTime>(cachedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadmeOfflineCompanion(')
          ..write('repoId: $repoId, ')
          ..write('rawMarkdown: $rawMarkdown, ')
          ..write('zhMarkdown: $zhMarkdown, ')
          ..write('zhPath: $zhPath, ')
          ..write('cleanedText: $cleanedText, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('cachedAt: $cachedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UserCollectionsTable extends UserCollections
    with TableInfo<$UserCollectionsTable, UserCollection> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserCollectionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
  List<GeneratedColumn> get $columns => [id, name, description, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_collections';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserCollection> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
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
  UserCollection map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserCollection(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $UserCollectionsTable createAlias(String alias) {
    return $UserCollectionsTable(attachedDatabase, alias);
  }
}

class UserCollection extends DataClass implements Insertable<UserCollection> {
  final int id;
  final String name;
  final String description;
  final DateTime createdAt;
  const UserCollection({
    required this.id,
    required this.name,
    required this.description,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['description'] = Variable<String>(description);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  UserCollectionsCompanion toCompanion(bool nullToAbsent) {
    return UserCollectionsCompanion(
      id: Value(id),
      name: Value(name),
      description: Value(description),
      createdAt: Value(createdAt),
    );
  }

  factory UserCollection.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserCollection(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String>(json['description']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String>(description),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  UserCollection copyWith({
    int? id,
    String? name,
    String? description,
    DateTime? createdAt,
  }) => UserCollection(
    id: id ?? this.id,
    name: name ?? this.name,
    description: description ?? this.description,
    createdAt: createdAt ?? this.createdAt,
  );
  UserCollection copyWithCompanion(UserCollectionsCompanion data) {
    return UserCollection(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserCollection(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, description, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserCollection &&
          other.id == this.id &&
          other.name == this.name &&
          other.description == this.description &&
          other.createdAt == this.createdAt);
}

class UserCollectionsCompanion extends UpdateCompanion<UserCollection> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> description;
  final Value<DateTime> createdAt;
  const UserCollectionsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  UserCollectionsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.description = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : name = Value(name);
  static Insertable<UserCollection> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? description,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  UserCollectionsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? description,
    Value<DateTime>? createdAt,
  }) {
    return UserCollectionsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserCollectionsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $CollectionItemsTable extends CollectionItems
    with TableInfo<$CollectionItemsTable, CollectionItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CollectionItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _repoIdMeta = const VerificationMeta('repoId');
  @override
  late final GeneratedColumn<String> repoId = GeneratedColumn<String>(
    'repo_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _collectionIdMeta = const VerificationMeta(
    'collectionId',
  );
  @override
  late final GeneratedColumn<int> collectionId = GeneratedColumn<int>(
    'collection_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isReadLaterMeta = const VerificationMeta(
    'isReadLater',
  );
  @override
  late final GeneratedColumn<bool> isReadLater = GeneratedColumn<bool>(
    'is_read_later',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_read_later" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    repoId,
    collectionId,
    isReadLater,
    addedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'collection_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<CollectionItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('repo_id')) {
      context.handle(
        _repoIdMeta,
        repoId.isAcceptableOrUnknown(data['repo_id']!, _repoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_repoIdMeta);
    }
    if (data.containsKey('collection_id')) {
      context.handle(
        _collectionIdMeta,
        collectionId.isAcceptableOrUnknown(
          data['collection_id']!,
          _collectionIdMeta,
        ),
      );
    }
    if (data.containsKey('is_read_later')) {
      context.handle(
        _isReadLaterMeta,
        isReadLater.isAcceptableOrUnknown(
          data['is_read_later']!,
          _isReadLaterMeta,
        ),
      );
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {repoId, collectionId};
  @override
  CollectionItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CollectionItem(
      repoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}repo_id'],
      )!,
      collectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}collection_id'],
      )!,
      isReadLater: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_read_later'],
      )!,
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_at'],
      )!,
    );
  }

  @override
  $CollectionItemsTable createAlias(String alias) {
    return $CollectionItemsTable(attachedDatabase, alias);
  }
}

class CollectionItem extends DataClass implements Insertable<CollectionItem> {
  final String repoId;
  final int collectionId;
  final bool isReadLater;
  final DateTime addedAt;
  const CollectionItem({
    required this.repoId,
    required this.collectionId,
    required this.isReadLater,
    required this.addedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['repo_id'] = Variable<String>(repoId);
    map['collection_id'] = Variable<int>(collectionId);
    map['is_read_later'] = Variable<bool>(isReadLater);
    map['added_at'] = Variable<DateTime>(addedAt);
    return map;
  }

  CollectionItemsCompanion toCompanion(bool nullToAbsent) {
    return CollectionItemsCompanion(
      repoId: Value(repoId),
      collectionId: Value(collectionId),
      isReadLater: Value(isReadLater),
      addedAt: Value(addedAt),
    );
  }

  factory CollectionItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CollectionItem(
      repoId: serializer.fromJson<String>(json['repoId']),
      collectionId: serializer.fromJson<int>(json['collectionId']),
      isReadLater: serializer.fromJson<bool>(json['isReadLater']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'repoId': serializer.toJson<String>(repoId),
      'collectionId': serializer.toJson<int>(collectionId),
      'isReadLater': serializer.toJson<bool>(isReadLater),
      'addedAt': serializer.toJson<DateTime>(addedAt),
    };
  }

  CollectionItem copyWith({
    String? repoId,
    int? collectionId,
    bool? isReadLater,
    DateTime? addedAt,
  }) => CollectionItem(
    repoId: repoId ?? this.repoId,
    collectionId: collectionId ?? this.collectionId,
    isReadLater: isReadLater ?? this.isReadLater,
    addedAt: addedAt ?? this.addedAt,
  );
  CollectionItem copyWithCompanion(CollectionItemsCompanion data) {
    return CollectionItem(
      repoId: data.repoId.present ? data.repoId.value : this.repoId,
      collectionId: data.collectionId.present
          ? data.collectionId.value
          : this.collectionId,
      isReadLater: data.isReadLater.present
          ? data.isReadLater.value
          : this.isReadLater,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CollectionItem(')
          ..write('repoId: $repoId, ')
          ..write('collectionId: $collectionId, ')
          ..write('isReadLater: $isReadLater, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(repoId, collectionId, isReadLater, addedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CollectionItem &&
          other.repoId == this.repoId &&
          other.collectionId == this.collectionId &&
          other.isReadLater == this.isReadLater &&
          other.addedAt == this.addedAt);
}

class CollectionItemsCompanion extends UpdateCompanion<CollectionItem> {
  final Value<String> repoId;
  final Value<int> collectionId;
  final Value<bool> isReadLater;
  final Value<DateTime> addedAt;
  final Value<int> rowid;
  const CollectionItemsCompanion({
    this.repoId = const Value.absent(),
    this.collectionId = const Value.absent(),
    this.isReadLater = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CollectionItemsCompanion.insert({
    required String repoId,
    this.collectionId = const Value.absent(),
    this.isReadLater = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : repoId = Value(repoId);
  static Insertable<CollectionItem> custom({
    Expression<String>? repoId,
    Expression<int>? collectionId,
    Expression<bool>? isReadLater,
    Expression<DateTime>? addedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (repoId != null) 'repo_id': repoId,
      if (collectionId != null) 'collection_id': collectionId,
      if (isReadLater != null) 'is_read_later': isReadLater,
      if (addedAt != null) 'added_at': addedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CollectionItemsCompanion copyWith({
    Value<String>? repoId,
    Value<int>? collectionId,
    Value<bool>? isReadLater,
    Value<DateTime>? addedAt,
    Value<int>? rowid,
  }) {
    return CollectionItemsCompanion(
      repoId: repoId ?? this.repoId,
      collectionId: collectionId ?? this.collectionId,
      isReadLater: isReadLater ?? this.isReadLater,
      addedAt: addedAt ?? this.addedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (repoId.present) {
      map['repo_id'] = Variable<String>(repoId.value);
    }
    if (collectionId.present) {
      map['collection_id'] = Variable<int>(collectionId.value);
    }
    if (isReadLater.present) {
      map['is_read_later'] = Variable<bool>(isReadLater.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CollectionItemsCompanion(')
          ..write('repoId: $repoId, ')
          ..write('collectionId: $collectionId, ')
          ..write('isReadLater: $isReadLater, ')
          ..write('addedAt: $addedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RepoNotesTable extends RepoNotes
    with TableInfo<$RepoNotesTable, RepoNote> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RepoNotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _repoIdMeta = const VerificationMeta('repoId');
  @override
  late final GeneratedColumn<String> repoId = GeneratedColumn<String>(
    'repo_id',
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
  List<GeneratedColumn> get $columns => [repoId, content, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'repo_notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<RepoNote> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('repo_id')) {
      context.handle(
        _repoIdMeta,
        repoId.isAcceptableOrUnknown(data['repo_id']!, _repoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_repoIdMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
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
  Set<GeneratedColumn> get $primaryKey => {repoId};
  @override
  RepoNote map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RepoNote(
      repoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}repo_id'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $RepoNotesTable createAlias(String alias) {
    return $RepoNotesTable(attachedDatabase, alias);
  }
}

class RepoNote extends DataClass implements Insertable<RepoNote> {
  final String repoId;
  final String content;
  final DateTime updatedAt;
  const RepoNote({
    required this.repoId,
    required this.content,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['repo_id'] = Variable<String>(repoId);
    map['content'] = Variable<String>(content);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  RepoNotesCompanion toCompanion(bool nullToAbsent) {
    return RepoNotesCompanion(
      repoId: Value(repoId),
      content: Value(content),
      updatedAt: Value(updatedAt),
    );
  }

  factory RepoNote.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RepoNote(
      repoId: serializer.fromJson<String>(json['repoId']),
      content: serializer.fromJson<String>(json['content']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'repoId': serializer.toJson<String>(repoId),
      'content': serializer.toJson<String>(content),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  RepoNote copyWith({String? repoId, String? content, DateTime? updatedAt}) =>
      RepoNote(
        repoId: repoId ?? this.repoId,
        content: content ?? this.content,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  RepoNote copyWithCompanion(RepoNotesCompanion data) {
    return RepoNote(
      repoId: data.repoId.present ? data.repoId.value : this.repoId,
      content: data.content.present ? data.content.value : this.content,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RepoNote(')
          ..write('repoId: $repoId, ')
          ..write('content: $content, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(repoId, content, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RepoNote &&
          other.repoId == this.repoId &&
          other.content == this.content &&
          other.updatedAt == this.updatedAt);
}

class RepoNotesCompanion extends UpdateCompanion<RepoNote> {
  final Value<String> repoId;
  final Value<String> content;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const RepoNotesCompanion({
    this.repoId = const Value.absent(),
    this.content = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RepoNotesCompanion.insert({
    required String repoId,
    required String content,
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : repoId = Value(repoId),
       content = Value(content);
  static Insertable<RepoNote> custom({
    Expression<String>? repoId,
    Expression<String>? content,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (repoId != null) 'repo_id': repoId,
      if (content != null) 'content': content,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RepoNotesCompanion copyWith({
    Value<String>? repoId,
    Value<String>? content,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return RepoNotesCompanion(
      repoId: repoId ?? this.repoId,
      content: content ?? this.content,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (repoId.present) {
      map['repo_id'] = Variable<String>(repoId.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RepoNotesCompanion(')
          ..write('repoId: $repoId, ')
          ..write('content: $content, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CustomChannelsTable extends CustomChannels
    with TableInfo<$CustomChannelsTable, CustomChannel> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomChannelsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _queryMeta = const VerificationMeta('query');
  @override
  late final GeneratedColumn<String> query = GeneratedColumn<String>(
    'query',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _langMeta = const VerificationMeta('lang');
  @override
  late final GeneratedColumn<String> lang = GeneratedColumn<String>(
    'lang',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _daysMeta = const VerificationMeta('days');
  @override
  late final GeneratedColumn<int> days = GeneratedColumn<int>(
    'days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(30),
  );
  static const VerificationMeta _minStarsMeta = const VerificationMeta(
    'minStars',
  );
  @override
  late final GeneratedColumn<int> minStars = GeneratedColumn<int>(
    'min_stars',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(30),
  );
  static const VerificationMeta _popularityWeightMeta = const VerificationMeta(
    'popularityWeight',
  );
  @override
  late final GeneratedColumn<double> popularityWeight = GeneratedColumn<double>(
    'popularity_weight',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.5),
  );
  static const VerificationMeta _boostWordsJsonMeta = const VerificationMeta(
    'boostWordsJson',
  );
  @override
  late final GeneratedColumn<String> boostWordsJson = GeneratedColumn<String>(
    'boost_words_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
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
    name,
    query,
    lang,
    days,
    minStars,
    popularityWeight,
    boostWordsJson,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'custom_channels';
  @override
  VerificationContext validateIntegrity(
    Insertable<CustomChannel> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('query')) {
      context.handle(
        _queryMeta,
        query.isAcceptableOrUnknown(data['query']!, _queryMeta),
      );
    } else if (isInserting) {
      context.missing(_queryMeta);
    }
    if (data.containsKey('lang')) {
      context.handle(
        _langMeta,
        lang.isAcceptableOrUnknown(data['lang']!, _langMeta),
      );
    }
    if (data.containsKey('days')) {
      context.handle(
        _daysMeta,
        days.isAcceptableOrUnknown(data['days']!, _daysMeta),
      );
    }
    if (data.containsKey('min_stars')) {
      context.handle(
        _minStarsMeta,
        minStars.isAcceptableOrUnknown(data['min_stars']!, _minStarsMeta),
      );
    }
    if (data.containsKey('popularity_weight')) {
      context.handle(
        _popularityWeightMeta,
        popularityWeight.isAcceptableOrUnknown(
          data['popularity_weight']!,
          _popularityWeightMeta,
        ),
      );
    }
    if (data.containsKey('boost_words_json')) {
      context.handle(
        _boostWordsJsonMeta,
        boostWordsJson.isAcceptableOrUnknown(
          data['boost_words_json']!,
          _boostWordsJsonMeta,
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
  CustomChannel map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomChannel(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      query: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}query'],
      )!,
      lang: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lang'],
      )!,
      days: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}days'],
      )!,
      minStars: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}min_stars'],
      )!,
      popularityWeight: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}popularity_weight'],
      )!,
      boostWordsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}boost_words_json'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CustomChannelsTable createAlias(String alias) {
    return $CustomChannelsTable(attachedDatabase, alias);
  }
}

class CustomChannel extends DataClass implements Insertable<CustomChannel> {
  final int id;
  final String name;
  final String query;
  final String lang;
  final int days;
  final int minStars;
  final double popularityWeight;
  final String boostWordsJson;
  final DateTime createdAt;
  const CustomChannel({
    required this.id,
    required this.name,
    required this.query,
    required this.lang,
    required this.days,
    required this.minStars,
    required this.popularityWeight,
    required this.boostWordsJson,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['query'] = Variable<String>(query);
    map['lang'] = Variable<String>(lang);
    map['days'] = Variable<int>(days);
    map['min_stars'] = Variable<int>(minStars);
    map['popularity_weight'] = Variable<double>(popularityWeight);
    map['boost_words_json'] = Variable<String>(boostWordsJson);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  CustomChannelsCompanion toCompanion(bool nullToAbsent) {
    return CustomChannelsCompanion(
      id: Value(id),
      name: Value(name),
      query: Value(query),
      lang: Value(lang),
      days: Value(days),
      minStars: Value(minStars),
      popularityWeight: Value(popularityWeight),
      boostWordsJson: Value(boostWordsJson),
      createdAt: Value(createdAt),
    );
  }

  factory CustomChannel.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomChannel(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      query: serializer.fromJson<String>(json['query']),
      lang: serializer.fromJson<String>(json['lang']),
      days: serializer.fromJson<int>(json['days']),
      minStars: serializer.fromJson<int>(json['minStars']),
      popularityWeight: serializer.fromJson<double>(json['popularityWeight']),
      boostWordsJson: serializer.fromJson<String>(json['boostWordsJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'query': serializer.toJson<String>(query),
      'lang': serializer.toJson<String>(lang),
      'days': serializer.toJson<int>(days),
      'minStars': serializer.toJson<int>(minStars),
      'popularityWeight': serializer.toJson<double>(popularityWeight),
      'boostWordsJson': serializer.toJson<String>(boostWordsJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  CustomChannel copyWith({
    int? id,
    String? name,
    String? query,
    String? lang,
    int? days,
    int? minStars,
    double? popularityWeight,
    String? boostWordsJson,
    DateTime? createdAt,
  }) => CustomChannel(
    id: id ?? this.id,
    name: name ?? this.name,
    query: query ?? this.query,
    lang: lang ?? this.lang,
    days: days ?? this.days,
    minStars: minStars ?? this.minStars,
    popularityWeight: popularityWeight ?? this.popularityWeight,
    boostWordsJson: boostWordsJson ?? this.boostWordsJson,
    createdAt: createdAt ?? this.createdAt,
  );
  CustomChannel copyWithCompanion(CustomChannelsCompanion data) {
    return CustomChannel(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      query: data.query.present ? data.query.value : this.query,
      lang: data.lang.present ? data.lang.value : this.lang,
      days: data.days.present ? data.days.value : this.days,
      minStars: data.minStars.present ? data.minStars.value : this.minStars,
      popularityWeight: data.popularityWeight.present
          ? data.popularityWeight.value
          : this.popularityWeight,
      boostWordsJson: data.boostWordsJson.present
          ? data.boostWordsJson.value
          : this.boostWordsJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomChannel(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('query: $query, ')
          ..write('lang: $lang, ')
          ..write('days: $days, ')
          ..write('minStars: $minStars, ')
          ..write('popularityWeight: $popularityWeight, ')
          ..write('boostWordsJson: $boostWordsJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    query,
    lang,
    days,
    minStars,
    popularityWeight,
    boostWordsJson,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomChannel &&
          other.id == this.id &&
          other.name == this.name &&
          other.query == this.query &&
          other.lang == this.lang &&
          other.days == this.days &&
          other.minStars == this.minStars &&
          other.popularityWeight == this.popularityWeight &&
          other.boostWordsJson == this.boostWordsJson &&
          other.createdAt == this.createdAt);
}

class CustomChannelsCompanion extends UpdateCompanion<CustomChannel> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> query;
  final Value<String> lang;
  final Value<int> days;
  final Value<int> minStars;
  final Value<double> popularityWeight;
  final Value<String> boostWordsJson;
  final Value<DateTime> createdAt;
  const CustomChannelsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.query = const Value.absent(),
    this.lang = const Value.absent(),
    this.days = const Value.absent(),
    this.minStars = const Value.absent(),
    this.popularityWeight = const Value.absent(),
    this.boostWordsJson = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  CustomChannelsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String query,
    this.lang = const Value.absent(),
    this.days = const Value.absent(),
    this.minStars = const Value.absent(),
    this.popularityWeight = const Value.absent(),
    this.boostWordsJson = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : name = Value(name),
       query = Value(query);
  static Insertable<CustomChannel> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? query,
    Expression<String>? lang,
    Expression<int>? days,
    Expression<int>? minStars,
    Expression<double>? popularityWeight,
    Expression<String>? boostWordsJson,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (query != null) 'query': query,
      if (lang != null) 'lang': lang,
      if (days != null) 'days': days,
      if (minStars != null) 'min_stars': minStars,
      if (popularityWeight != null) 'popularity_weight': popularityWeight,
      if (boostWordsJson != null) 'boost_words_json': boostWordsJson,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  CustomChannelsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? query,
    Value<String>? lang,
    Value<int>? days,
    Value<int>? minStars,
    Value<double>? popularityWeight,
    Value<String>? boostWordsJson,
    Value<DateTime>? createdAt,
  }) {
    return CustomChannelsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      query: query ?? this.query,
      lang: lang ?? this.lang,
      days: days ?? this.days,
      minStars: minStars ?? this.minStars,
      popularityWeight: popularityWeight ?? this.popularityWeight,
      boostWordsJson: boostWordsJson ?? this.boostWordsJson,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (query.present) {
      map['query'] = Variable<String>(query.value);
    }
    if (lang.present) {
      map['lang'] = Variable<String>(lang.value);
    }
    if (days.present) {
      map['days'] = Variable<int>(days.value);
    }
    if (minStars.present) {
      map['min_stars'] = Variable<int>(minStars.value);
    }
    if (popularityWeight.present) {
      map['popularity_weight'] = Variable<double>(popularityWeight.value);
    }
    if (boostWordsJson.present) {
      map['boost_words_json'] = Variable<String>(boostWordsJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomChannelsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('query: $query, ')
          ..write('lang: $lang, ')
          ..write('days: $days, ')
          ..write('minStars: $minStars, ')
          ..write('popularityWeight: $popularityWeight, ')
          ..write('boostWordsJson: $boostWordsJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $WatchedReleasesTable extends WatchedReleases
    with TableInfo<$WatchedReleasesTable, WatchedRelease> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WatchedReleasesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _repoIdMeta = const VerificationMeta('repoId');
  @override
  late final GeneratedColumn<String> repoId = GeneratedColumn<String>(
    'repo_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isPinnedMeta = const VerificationMeta(
    'isPinned',
  );
  @override
  late final GeneratedColumn<bool> isPinned = GeneratedColumn<bool>(
    'is_pinned',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_pinned" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isMutedMeta = const VerificationMeta(
    'isMuted',
  );
  @override
  late final GeneratedColumn<bool> isMuted = GeneratedColumn<bool>(
    'is_muted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_muted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastReadTagMeta = const VerificationMeta(
    'lastReadTag',
  );
  @override
  late final GeneratedColumn<String> lastReadTag = GeneratedColumn<String>(
    'last_read_tag',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _latestTagMeta = const VerificationMeta(
    'latestTag',
  );
  @override
  late final GeneratedColumn<String> latestTag = GeneratedColumn<String>(
    'latest_tag',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _latestNameMeta = const VerificationMeta(
    'latestName',
  );
  @override
  late final GeneratedColumn<String> latestName = GeneratedColumn<String>(
    'latest_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _latestBodyMeta = const VerificationMeta(
    'latestBody',
  );
  @override
  late final GeneratedColumn<String> latestBody = GeneratedColumn<String>(
    'latest_body',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _latestHtmlUrlMeta = const VerificationMeta(
    'latestHtmlUrl',
  );
  @override
  late final GeneratedColumn<String> latestHtmlUrl = GeneratedColumn<String>(
    'latest_html_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _latestPublishedAtMeta = const VerificationMeta(
    'latestPublishedAt',
  );
  @override
  late final GeneratedColumn<String> latestPublishedAt =
      GeneratedColumn<String>(
        'latest_published_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _aiSummaryJsonMeta = const VerificationMeta(
    'aiSummaryJson',
  );
  @override
  late final GeneratedColumn<String> aiSummaryJson = GeneratedColumn<String>(
    'ai_summary_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _checkedAtMeta = const VerificationMeta(
    'checkedAt',
  );
  @override
  late final GeneratedColumn<DateTime> checkedAt = GeneratedColumn<DateTime>(
    'checked_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    repoId,
    isPinned,
    isMuted,
    lastReadTag,
    latestTag,
    latestName,
    latestBody,
    latestHtmlUrl,
    latestPublishedAt,
    aiSummaryJson,
    checkedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'watched_releases';
  @override
  VerificationContext validateIntegrity(
    Insertable<WatchedRelease> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('repo_id')) {
      context.handle(
        _repoIdMeta,
        repoId.isAcceptableOrUnknown(data['repo_id']!, _repoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_repoIdMeta);
    }
    if (data.containsKey('is_pinned')) {
      context.handle(
        _isPinnedMeta,
        isPinned.isAcceptableOrUnknown(data['is_pinned']!, _isPinnedMeta),
      );
    }
    if (data.containsKey('is_muted')) {
      context.handle(
        _isMutedMeta,
        isMuted.isAcceptableOrUnknown(data['is_muted']!, _isMutedMeta),
      );
    }
    if (data.containsKey('last_read_tag')) {
      context.handle(
        _lastReadTagMeta,
        lastReadTag.isAcceptableOrUnknown(
          data['last_read_tag']!,
          _lastReadTagMeta,
        ),
      );
    }
    if (data.containsKey('latest_tag')) {
      context.handle(
        _latestTagMeta,
        latestTag.isAcceptableOrUnknown(data['latest_tag']!, _latestTagMeta),
      );
    }
    if (data.containsKey('latest_name')) {
      context.handle(
        _latestNameMeta,
        latestName.isAcceptableOrUnknown(data['latest_name']!, _latestNameMeta),
      );
    }
    if (data.containsKey('latest_body')) {
      context.handle(
        _latestBodyMeta,
        latestBody.isAcceptableOrUnknown(data['latest_body']!, _latestBodyMeta),
      );
    }
    if (data.containsKey('latest_html_url')) {
      context.handle(
        _latestHtmlUrlMeta,
        latestHtmlUrl.isAcceptableOrUnknown(
          data['latest_html_url']!,
          _latestHtmlUrlMeta,
        ),
      );
    }
    if (data.containsKey('latest_published_at')) {
      context.handle(
        _latestPublishedAtMeta,
        latestPublishedAt.isAcceptableOrUnknown(
          data['latest_published_at']!,
          _latestPublishedAtMeta,
        ),
      );
    }
    if (data.containsKey('ai_summary_json')) {
      context.handle(
        _aiSummaryJsonMeta,
        aiSummaryJson.isAcceptableOrUnknown(
          data['ai_summary_json']!,
          _aiSummaryJsonMeta,
        ),
      );
    }
    if (data.containsKey('checked_at')) {
      context.handle(
        _checkedAtMeta,
        checkedAt.isAcceptableOrUnknown(data['checked_at']!, _checkedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {repoId};
  @override
  WatchedRelease map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WatchedRelease(
      repoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}repo_id'],
      )!,
      isPinned: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_pinned'],
      )!,
      isMuted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_muted'],
      )!,
      lastReadTag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_read_tag'],
      ),
      latestTag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}latest_tag'],
      ),
      latestName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}latest_name'],
      ),
      latestBody: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}latest_body'],
      ),
      latestHtmlUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}latest_html_url'],
      ),
      latestPublishedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}latest_published_at'],
      ),
      aiSummaryJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ai_summary_json'],
      ),
      checkedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}checked_at'],
      )!,
    );
  }

  @override
  $WatchedReleasesTable createAlias(String alias) {
    return $WatchedReleasesTable(attachedDatabase, alias);
  }
}

class WatchedRelease extends DataClass implements Insertable<WatchedRelease> {
  final String repoId;
  final bool isPinned;
  final bool isMuted;
  final String? lastReadTag;
  final String? latestTag;
  final String? latestName;
  final String? latestBody;
  final String? latestHtmlUrl;
  final String? latestPublishedAt;
  final String? aiSummaryJson;
  final DateTime checkedAt;
  const WatchedRelease({
    required this.repoId,
    required this.isPinned,
    required this.isMuted,
    this.lastReadTag,
    this.latestTag,
    this.latestName,
    this.latestBody,
    this.latestHtmlUrl,
    this.latestPublishedAt,
    this.aiSummaryJson,
    required this.checkedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['repo_id'] = Variable<String>(repoId);
    map['is_pinned'] = Variable<bool>(isPinned);
    map['is_muted'] = Variable<bool>(isMuted);
    if (!nullToAbsent || lastReadTag != null) {
      map['last_read_tag'] = Variable<String>(lastReadTag);
    }
    if (!nullToAbsent || latestTag != null) {
      map['latest_tag'] = Variable<String>(latestTag);
    }
    if (!nullToAbsent || latestName != null) {
      map['latest_name'] = Variable<String>(latestName);
    }
    if (!nullToAbsent || latestBody != null) {
      map['latest_body'] = Variable<String>(latestBody);
    }
    if (!nullToAbsent || latestHtmlUrl != null) {
      map['latest_html_url'] = Variable<String>(latestHtmlUrl);
    }
    if (!nullToAbsent || latestPublishedAt != null) {
      map['latest_published_at'] = Variable<String>(latestPublishedAt);
    }
    if (!nullToAbsent || aiSummaryJson != null) {
      map['ai_summary_json'] = Variable<String>(aiSummaryJson);
    }
    map['checked_at'] = Variable<DateTime>(checkedAt);
    return map;
  }

  WatchedReleasesCompanion toCompanion(bool nullToAbsent) {
    return WatchedReleasesCompanion(
      repoId: Value(repoId),
      isPinned: Value(isPinned),
      isMuted: Value(isMuted),
      lastReadTag: lastReadTag == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReadTag),
      latestTag: latestTag == null && nullToAbsent
          ? const Value.absent()
          : Value(latestTag),
      latestName: latestName == null && nullToAbsent
          ? const Value.absent()
          : Value(latestName),
      latestBody: latestBody == null && nullToAbsent
          ? const Value.absent()
          : Value(latestBody),
      latestHtmlUrl: latestHtmlUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(latestHtmlUrl),
      latestPublishedAt: latestPublishedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(latestPublishedAt),
      aiSummaryJson: aiSummaryJson == null && nullToAbsent
          ? const Value.absent()
          : Value(aiSummaryJson),
      checkedAt: Value(checkedAt),
    );
  }

  factory WatchedRelease.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WatchedRelease(
      repoId: serializer.fromJson<String>(json['repoId']),
      isPinned: serializer.fromJson<bool>(json['isPinned']),
      isMuted: serializer.fromJson<bool>(json['isMuted']),
      lastReadTag: serializer.fromJson<String?>(json['lastReadTag']),
      latestTag: serializer.fromJson<String?>(json['latestTag']),
      latestName: serializer.fromJson<String?>(json['latestName']),
      latestBody: serializer.fromJson<String?>(json['latestBody']),
      latestHtmlUrl: serializer.fromJson<String?>(json['latestHtmlUrl']),
      latestPublishedAt: serializer.fromJson<String?>(
        json['latestPublishedAt'],
      ),
      aiSummaryJson: serializer.fromJson<String?>(json['aiSummaryJson']),
      checkedAt: serializer.fromJson<DateTime>(json['checkedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'repoId': serializer.toJson<String>(repoId),
      'isPinned': serializer.toJson<bool>(isPinned),
      'isMuted': serializer.toJson<bool>(isMuted),
      'lastReadTag': serializer.toJson<String?>(lastReadTag),
      'latestTag': serializer.toJson<String?>(latestTag),
      'latestName': serializer.toJson<String?>(latestName),
      'latestBody': serializer.toJson<String?>(latestBody),
      'latestHtmlUrl': serializer.toJson<String?>(latestHtmlUrl),
      'latestPublishedAt': serializer.toJson<String?>(latestPublishedAt),
      'aiSummaryJson': serializer.toJson<String?>(aiSummaryJson),
      'checkedAt': serializer.toJson<DateTime>(checkedAt),
    };
  }

  WatchedRelease copyWith({
    String? repoId,
    bool? isPinned,
    bool? isMuted,
    Value<String?> lastReadTag = const Value.absent(),
    Value<String?> latestTag = const Value.absent(),
    Value<String?> latestName = const Value.absent(),
    Value<String?> latestBody = const Value.absent(),
    Value<String?> latestHtmlUrl = const Value.absent(),
    Value<String?> latestPublishedAt = const Value.absent(),
    Value<String?> aiSummaryJson = const Value.absent(),
    DateTime? checkedAt,
  }) => WatchedRelease(
    repoId: repoId ?? this.repoId,
    isPinned: isPinned ?? this.isPinned,
    isMuted: isMuted ?? this.isMuted,
    lastReadTag: lastReadTag.present ? lastReadTag.value : this.lastReadTag,
    latestTag: latestTag.present ? latestTag.value : this.latestTag,
    latestName: latestName.present ? latestName.value : this.latestName,
    latestBody: latestBody.present ? latestBody.value : this.latestBody,
    latestHtmlUrl: latestHtmlUrl.present
        ? latestHtmlUrl.value
        : this.latestHtmlUrl,
    latestPublishedAt: latestPublishedAt.present
        ? latestPublishedAt.value
        : this.latestPublishedAt,
    aiSummaryJson: aiSummaryJson.present
        ? aiSummaryJson.value
        : this.aiSummaryJson,
    checkedAt: checkedAt ?? this.checkedAt,
  );
  WatchedRelease copyWithCompanion(WatchedReleasesCompanion data) {
    return WatchedRelease(
      repoId: data.repoId.present ? data.repoId.value : this.repoId,
      isPinned: data.isPinned.present ? data.isPinned.value : this.isPinned,
      isMuted: data.isMuted.present ? data.isMuted.value : this.isMuted,
      lastReadTag: data.lastReadTag.present
          ? data.lastReadTag.value
          : this.lastReadTag,
      latestTag: data.latestTag.present ? data.latestTag.value : this.latestTag,
      latestName: data.latestName.present
          ? data.latestName.value
          : this.latestName,
      latestBody: data.latestBody.present
          ? data.latestBody.value
          : this.latestBody,
      latestHtmlUrl: data.latestHtmlUrl.present
          ? data.latestHtmlUrl.value
          : this.latestHtmlUrl,
      latestPublishedAt: data.latestPublishedAt.present
          ? data.latestPublishedAt.value
          : this.latestPublishedAt,
      aiSummaryJson: data.aiSummaryJson.present
          ? data.aiSummaryJson.value
          : this.aiSummaryJson,
      checkedAt: data.checkedAt.present ? data.checkedAt.value : this.checkedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WatchedRelease(')
          ..write('repoId: $repoId, ')
          ..write('isPinned: $isPinned, ')
          ..write('isMuted: $isMuted, ')
          ..write('lastReadTag: $lastReadTag, ')
          ..write('latestTag: $latestTag, ')
          ..write('latestName: $latestName, ')
          ..write('latestBody: $latestBody, ')
          ..write('latestHtmlUrl: $latestHtmlUrl, ')
          ..write('latestPublishedAt: $latestPublishedAt, ')
          ..write('aiSummaryJson: $aiSummaryJson, ')
          ..write('checkedAt: $checkedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    repoId,
    isPinned,
    isMuted,
    lastReadTag,
    latestTag,
    latestName,
    latestBody,
    latestHtmlUrl,
    latestPublishedAt,
    aiSummaryJson,
    checkedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WatchedRelease &&
          other.repoId == this.repoId &&
          other.isPinned == this.isPinned &&
          other.isMuted == this.isMuted &&
          other.lastReadTag == this.lastReadTag &&
          other.latestTag == this.latestTag &&
          other.latestName == this.latestName &&
          other.latestBody == this.latestBody &&
          other.latestHtmlUrl == this.latestHtmlUrl &&
          other.latestPublishedAt == this.latestPublishedAt &&
          other.aiSummaryJson == this.aiSummaryJson &&
          other.checkedAt == this.checkedAt);
}

class WatchedReleasesCompanion extends UpdateCompanion<WatchedRelease> {
  final Value<String> repoId;
  final Value<bool> isPinned;
  final Value<bool> isMuted;
  final Value<String?> lastReadTag;
  final Value<String?> latestTag;
  final Value<String?> latestName;
  final Value<String?> latestBody;
  final Value<String?> latestHtmlUrl;
  final Value<String?> latestPublishedAt;
  final Value<String?> aiSummaryJson;
  final Value<DateTime> checkedAt;
  final Value<int> rowid;
  const WatchedReleasesCompanion({
    this.repoId = const Value.absent(),
    this.isPinned = const Value.absent(),
    this.isMuted = const Value.absent(),
    this.lastReadTag = const Value.absent(),
    this.latestTag = const Value.absent(),
    this.latestName = const Value.absent(),
    this.latestBody = const Value.absent(),
    this.latestHtmlUrl = const Value.absent(),
    this.latestPublishedAt = const Value.absent(),
    this.aiSummaryJson = const Value.absent(),
    this.checkedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WatchedReleasesCompanion.insert({
    required String repoId,
    this.isPinned = const Value.absent(),
    this.isMuted = const Value.absent(),
    this.lastReadTag = const Value.absent(),
    this.latestTag = const Value.absent(),
    this.latestName = const Value.absent(),
    this.latestBody = const Value.absent(),
    this.latestHtmlUrl = const Value.absent(),
    this.latestPublishedAt = const Value.absent(),
    this.aiSummaryJson = const Value.absent(),
    this.checkedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : repoId = Value(repoId);
  static Insertable<WatchedRelease> custom({
    Expression<String>? repoId,
    Expression<bool>? isPinned,
    Expression<bool>? isMuted,
    Expression<String>? lastReadTag,
    Expression<String>? latestTag,
    Expression<String>? latestName,
    Expression<String>? latestBody,
    Expression<String>? latestHtmlUrl,
    Expression<String>? latestPublishedAt,
    Expression<String>? aiSummaryJson,
    Expression<DateTime>? checkedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (repoId != null) 'repo_id': repoId,
      if (isPinned != null) 'is_pinned': isPinned,
      if (isMuted != null) 'is_muted': isMuted,
      if (lastReadTag != null) 'last_read_tag': lastReadTag,
      if (latestTag != null) 'latest_tag': latestTag,
      if (latestName != null) 'latest_name': latestName,
      if (latestBody != null) 'latest_body': latestBody,
      if (latestHtmlUrl != null) 'latest_html_url': latestHtmlUrl,
      if (latestPublishedAt != null) 'latest_published_at': latestPublishedAt,
      if (aiSummaryJson != null) 'ai_summary_json': aiSummaryJson,
      if (checkedAt != null) 'checked_at': checkedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WatchedReleasesCompanion copyWith({
    Value<String>? repoId,
    Value<bool>? isPinned,
    Value<bool>? isMuted,
    Value<String?>? lastReadTag,
    Value<String?>? latestTag,
    Value<String?>? latestName,
    Value<String?>? latestBody,
    Value<String?>? latestHtmlUrl,
    Value<String?>? latestPublishedAt,
    Value<String?>? aiSummaryJson,
    Value<DateTime>? checkedAt,
    Value<int>? rowid,
  }) {
    return WatchedReleasesCompanion(
      repoId: repoId ?? this.repoId,
      isPinned: isPinned ?? this.isPinned,
      isMuted: isMuted ?? this.isMuted,
      lastReadTag: lastReadTag ?? this.lastReadTag,
      latestTag: latestTag ?? this.latestTag,
      latestName: latestName ?? this.latestName,
      latestBody: latestBody ?? this.latestBody,
      latestHtmlUrl: latestHtmlUrl ?? this.latestHtmlUrl,
      latestPublishedAt: latestPublishedAt ?? this.latestPublishedAt,
      aiSummaryJson: aiSummaryJson ?? this.aiSummaryJson,
      checkedAt: checkedAt ?? this.checkedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (repoId.present) {
      map['repo_id'] = Variable<String>(repoId.value);
    }
    if (isPinned.present) {
      map['is_pinned'] = Variable<bool>(isPinned.value);
    }
    if (isMuted.present) {
      map['is_muted'] = Variable<bool>(isMuted.value);
    }
    if (lastReadTag.present) {
      map['last_read_tag'] = Variable<String>(lastReadTag.value);
    }
    if (latestTag.present) {
      map['latest_tag'] = Variable<String>(latestTag.value);
    }
    if (latestName.present) {
      map['latest_name'] = Variable<String>(latestName.value);
    }
    if (latestBody.present) {
      map['latest_body'] = Variable<String>(latestBody.value);
    }
    if (latestHtmlUrl.present) {
      map['latest_html_url'] = Variable<String>(latestHtmlUrl.value);
    }
    if (latestPublishedAt.present) {
      map['latest_published_at'] = Variable<String>(latestPublishedAt.value);
    }
    if (aiSummaryJson.present) {
      map['ai_summary_json'] = Variable<String>(aiSummaryJson.value);
    }
    if (checkedAt.present) {
      map['checked_at'] = Variable<DateTime>(checkedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WatchedReleasesCompanion(')
          ..write('repoId: $repoId, ')
          ..write('isPinned: $isPinned, ')
          ..write('isMuted: $isMuted, ')
          ..write('lastReadTag: $lastReadTag, ')
          ..write('latestTag: $latestTag, ')
          ..write('latestName: $latestName, ')
          ..write('latestBody: $latestBody, ')
          ..write('latestHtmlUrl: $latestHtmlUrl, ')
          ..write('latestPublishedAt: $latestPublishedAt, ')
          ..write('aiSummaryJson: $aiSummaryJson, ')
          ..write('checkedAt: $checkedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ActivityEventsTable extends ActivityEvents
    with TableInfo<$ActivityEventsTable, ActivityEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ActivityEventsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _repoIdMeta = const VerificationMeta('repoId');
  @override
  late final GeneratedColumn<String> repoId = GeneratedColumn<String>(
    'repo_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eventTypeMeta = const VerificationMeta(
    'eventType',
  );
  @override
  late final GeneratedColumn<String> eventType = GeneratedColumn<String>(
    'event_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _topicMeta = const VerificationMeta('topic');
  @override
  late final GeneratedColumn<String> topic = GeneratedColumn<String>(
    'topic',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<double> value = GeneratedColumn<double>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1.0),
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
    repoId,
    eventType,
    topic,
    value,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'activity_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<ActivityEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('repo_id')) {
      context.handle(
        _repoIdMeta,
        repoId.isAcceptableOrUnknown(data['repo_id']!, _repoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_repoIdMeta);
    }
    if (data.containsKey('event_type')) {
      context.handle(
        _eventTypeMeta,
        eventType.isAcceptableOrUnknown(data['event_type']!, _eventTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_eventTypeMeta);
    }
    if (data.containsKey('topic')) {
      context.handle(
        _topicMeta,
        topic.isAcceptableOrUnknown(data['topic']!, _topicMeta),
      );
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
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
  ActivityEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ActivityEvent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      repoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}repo_id'],
      )!,
      eventType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_type'],
      )!,
      topic: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}topic'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}value'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ActivityEventsTable createAlias(String alias) {
    return $ActivityEventsTable(attachedDatabase, alias);
  }
}

class ActivityEvent extends DataClass implements Insertable<ActivityEvent> {
  final int id;
  final String repoId;
  final String eventType;
  final String topic;
  final double value;
  final DateTime createdAt;
  const ActivityEvent({
    required this.id,
    required this.repoId,
    required this.eventType,
    required this.topic,
    required this.value,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['repo_id'] = Variable<String>(repoId);
    map['event_type'] = Variable<String>(eventType);
    map['topic'] = Variable<String>(topic);
    map['value'] = Variable<double>(value);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ActivityEventsCompanion toCompanion(bool nullToAbsent) {
    return ActivityEventsCompanion(
      id: Value(id),
      repoId: Value(repoId),
      eventType: Value(eventType),
      topic: Value(topic),
      value: Value(value),
      createdAt: Value(createdAt),
    );
  }

  factory ActivityEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ActivityEvent(
      id: serializer.fromJson<int>(json['id']),
      repoId: serializer.fromJson<String>(json['repoId']),
      eventType: serializer.fromJson<String>(json['eventType']),
      topic: serializer.fromJson<String>(json['topic']),
      value: serializer.fromJson<double>(json['value']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'repoId': serializer.toJson<String>(repoId),
      'eventType': serializer.toJson<String>(eventType),
      'topic': serializer.toJson<String>(topic),
      'value': serializer.toJson<double>(value),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ActivityEvent copyWith({
    int? id,
    String? repoId,
    String? eventType,
    String? topic,
    double? value,
    DateTime? createdAt,
  }) => ActivityEvent(
    id: id ?? this.id,
    repoId: repoId ?? this.repoId,
    eventType: eventType ?? this.eventType,
    topic: topic ?? this.topic,
    value: value ?? this.value,
    createdAt: createdAt ?? this.createdAt,
  );
  ActivityEvent copyWithCompanion(ActivityEventsCompanion data) {
    return ActivityEvent(
      id: data.id.present ? data.id.value : this.id,
      repoId: data.repoId.present ? data.repoId.value : this.repoId,
      eventType: data.eventType.present ? data.eventType.value : this.eventType,
      topic: data.topic.present ? data.topic.value : this.topic,
      value: data.value.present ? data.value.value : this.value,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ActivityEvent(')
          ..write('id: $id, ')
          ..write('repoId: $repoId, ')
          ..write('eventType: $eventType, ')
          ..write('topic: $topic, ')
          ..write('value: $value, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, repoId, eventType, topic, value, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ActivityEvent &&
          other.id == this.id &&
          other.repoId == this.repoId &&
          other.eventType == this.eventType &&
          other.topic == this.topic &&
          other.value == this.value &&
          other.createdAt == this.createdAt);
}

class ActivityEventsCompanion extends UpdateCompanion<ActivityEvent> {
  final Value<int> id;
  final Value<String> repoId;
  final Value<String> eventType;
  final Value<String> topic;
  final Value<double> value;
  final Value<DateTime> createdAt;
  const ActivityEventsCompanion({
    this.id = const Value.absent(),
    this.repoId = const Value.absent(),
    this.eventType = const Value.absent(),
    this.topic = const Value.absent(),
    this.value = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ActivityEventsCompanion.insert({
    this.id = const Value.absent(),
    required String repoId,
    required String eventType,
    this.topic = const Value.absent(),
    this.value = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : repoId = Value(repoId),
       eventType = Value(eventType);
  static Insertable<ActivityEvent> custom({
    Expression<int>? id,
    Expression<String>? repoId,
    Expression<String>? eventType,
    Expression<String>? topic,
    Expression<double>? value,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (repoId != null) 'repo_id': repoId,
      if (eventType != null) 'event_type': eventType,
      if (topic != null) 'topic': topic,
      if (value != null) 'value': value,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ActivityEventsCompanion copyWith({
    Value<int>? id,
    Value<String>? repoId,
    Value<String>? eventType,
    Value<String>? topic,
    Value<double>? value,
    Value<DateTime>? createdAt,
  }) {
    return ActivityEventsCompanion(
      id: id ?? this.id,
      repoId: repoId ?? this.repoId,
      eventType: eventType ?? this.eventType,
      topic: topic ?? this.topic,
      value: value ?? this.value,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (repoId.present) {
      map['repo_id'] = Variable<String>(repoId.value);
    }
    if (eventType.present) {
      map['event_type'] = Variable<String>(eventType.value);
    }
    if (topic.present) {
      map['topic'] = Variable<String>(topic.value);
    }
    if (value.present) {
      map['value'] = Variable<double>(value.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ActivityEventsCompanion(')
          ..write('id: $id, ')
          ..write('repoId: $repoId, ')
          ..write('eventType: $eventType, ')
          ..write('topic: $topic, ')
          ..write('value: $value, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $StarredReposTable extends StarredRepos
    with TableInfo<$StarredReposTable, StarredRepo> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StarredReposTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _repoIdMeta = const VerificationMeta('repoId');
  @override
  late final GeneratedColumn<String> repoId = GeneratedColumn<String>(
    'repo_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _starredAtMeta = const VerificationMeta(
    'starredAt',
  );
  @override
  late final GeneratedColumn<DateTime> starredAt = GeneratedColumn<DateTime>(
    'starred_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [repoId, starredAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'starred_repos';
  @override
  VerificationContext validateIntegrity(
    Insertable<StarredRepo> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('repo_id')) {
      context.handle(
        _repoIdMeta,
        repoId.isAcceptableOrUnknown(data['repo_id']!, _repoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_repoIdMeta);
    }
    if (data.containsKey('starred_at')) {
      context.handle(
        _starredAtMeta,
        starredAt.isAcceptableOrUnknown(data['starred_at']!, _starredAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {repoId};
  @override
  StarredRepo map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StarredRepo(
      repoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}repo_id'],
      )!,
      starredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}starred_at'],
      )!,
    );
  }

  @override
  $StarredReposTable createAlias(String alias) {
    return $StarredReposTable(attachedDatabase, alias);
  }
}

class StarredRepo extends DataClass implements Insertable<StarredRepo> {
  final String repoId;
  final DateTime starredAt;
  const StarredRepo({required this.repoId, required this.starredAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['repo_id'] = Variable<String>(repoId);
    map['starred_at'] = Variable<DateTime>(starredAt);
    return map;
  }

  StarredReposCompanion toCompanion(bool nullToAbsent) {
    return StarredReposCompanion(
      repoId: Value(repoId),
      starredAt: Value(starredAt),
    );
  }

  factory StarredRepo.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StarredRepo(
      repoId: serializer.fromJson<String>(json['repoId']),
      starredAt: serializer.fromJson<DateTime>(json['starredAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'repoId': serializer.toJson<String>(repoId),
      'starredAt': serializer.toJson<DateTime>(starredAt),
    };
  }

  StarredRepo copyWith({String? repoId, DateTime? starredAt}) => StarredRepo(
    repoId: repoId ?? this.repoId,
    starredAt: starredAt ?? this.starredAt,
  );
  StarredRepo copyWithCompanion(StarredReposCompanion data) {
    return StarredRepo(
      repoId: data.repoId.present ? data.repoId.value : this.repoId,
      starredAt: data.starredAt.present ? data.starredAt.value : this.starredAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StarredRepo(')
          ..write('repoId: $repoId, ')
          ..write('starredAt: $starredAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(repoId, starredAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StarredRepo &&
          other.repoId == this.repoId &&
          other.starredAt == this.starredAt);
}

class StarredReposCompanion extends UpdateCompanion<StarredRepo> {
  final Value<String> repoId;
  final Value<DateTime> starredAt;
  final Value<int> rowid;
  const StarredReposCompanion({
    this.repoId = const Value.absent(),
    this.starredAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StarredReposCompanion.insert({
    required String repoId,
    this.starredAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : repoId = Value(repoId);
  static Insertable<StarredRepo> custom({
    Expression<String>? repoId,
    Expression<DateTime>? starredAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (repoId != null) 'repo_id': repoId,
      if (starredAt != null) 'starred_at': starredAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StarredReposCompanion copyWith({
    Value<String>? repoId,
    Value<DateTime>? starredAt,
    Value<int>? rowid,
  }) {
    return StarredReposCompanion(
      repoId: repoId ?? this.repoId,
      starredAt: starredAt ?? this.starredAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (repoId.present) {
      map['repo_id'] = Variable<String>(repoId.value);
    }
    if (starredAt.present) {
      map['starred_at'] = Variable<DateTime>(starredAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StarredReposCompanion(')
          ..write('repoId: $repoId, ')
          ..write('starredAt: $starredAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FollowedOwnersTable extends FollowedOwners
    with TableInfo<$FollowedOwnersTable, FollowedOwner> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FollowedOwnersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _loginMeta = const VerificationMeta('login');
  @override
  late final GeneratedColumn<String> login = GeneratedColumn<String>(
    'login',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _avatarUrlMeta = const VerificationMeta(
    'avatarUrl',
  );
  @override
  late final GeneratedColumn<String> avatarUrl = GeneratedColumn<String>(
    'avatar_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _syncedToGithubMeta = const VerificationMeta(
    'syncedToGithub',
  );
  @override
  late final GeneratedColumn<bool> syncedToGithub = GeneratedColumn<bool>(
    'synced_to_github',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("synced_to_github" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _followedAtMeta = const VerificationMeta(
    'followedAt',
  );
  @override
  late final GeneratedColumn<DateTime> followedAt = GeneratedColumn<DateTime>(
    'followed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    login,
    avatarUrl,
    syncedToGithub,
    followedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'followed_owners';
  @override
  VerificationContext validateIntegrity(
    Insertable<FollowedOwner> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('login')) {
      context.handle(
        _loginMeta,
        login.isAcceptableOrUnknown(data['login']!, _loginMeta),
      );
    } else if (isInserting) {
      context.missing(_loginMeta);
    }
    if (data.containsKey('avatar_url')) {
      context.handle(
        _avatarUrlMeta,
        avatarUrl.isAcceptableOrUnknown(data['avatar_url']!, _avatarUrlMeta),
      );
    }
    if (data.containsKey('synced_to_github')) {
      context.handle(
        _syncedToGithubMeta,
        syncedToGithub.isAcceptableOrUnknown(
          data['synced_to_github']!,
          _syncedToGithubMeta,
        ),
      );
    }
    if (data.containsKey('followed_at')) {
      context.handle(
        _followedAtMeta,
        followedAt.isAcceptableOrUnknown(data['followed_at']!, _followedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {login};
  @override
  FollowedOwner map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FollowedOwner(
      login: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}login'],
      )!,
      avatarUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_url'],
      )!,
      syncedToGithub: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}synced_to_github'],
      )!,
      followedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}followed_at'],
      )!,
    );
  }

  @override
  $FollowedOwnersTable createAlias(String alias) {
    return $FollowedOwnersTable(attachedDatabase, alias);
  }
}

class FollowedOwner extends DataClass implements Insertable<FollowedOwner> {
  final String login;
  final String avatarUrl;
  final bool syncedToGithub;
  final DateTime followedAt;
  const FollowedOwner({
    required this.login,
    required this.avatarUrl,
    required this.syncedToGithub,
    required this.followedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['login'] = Variable<String>(login);
    map['avatar_url'] = Variable<String>(avatarUrl);
    map['synced_to_github'] = Variable<bool>(syncedToGithub);
    map['followed_at'] = Variable<DateTime>(followedAt);
    return map;
  }

  FollowedOwnersCompanion toCompanion(bool nullToAbsent) {
    return FollowedOwnersCompanion(
      login: Value(login),
      avatarUrl: Value(avatarUrl),
      syncedToGithub: Value(syncedToGithub),
      followedAt: Value(followedAt),
    );
  }

  factory FollowedOwner.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FollowedOwner(
      login: serializer.fromJson<String>(json['login']),
      avatarUrl: serializer.fromJson<String>(json['avatarUrl']),
      syncedToGithub: serializer.fromJson<bool>(json['syncedToGithub']),
      followedAt: serializer.fromJson<DateTime>(json['followedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'login': serializer.toJson<String>(login),
      'avatarUrl': serializer.toJson<String>(avatarUrl),
      'syncedToGithub': serializer.toJson<bool>(syncedToGithub),
      'followedAt': serializer.toJson<DateTime>(followedAt),
    };
  }

  FollowedOwner copyWith({
    String? login,
    String? avatarUrl,
    bool? syncedToGithub,
    DateTime? followedAt,
  }) => FollowedOwner(
    login: login ?? this.login,
    avatarUrl: avatarUrl ?? this.avatarUrl,
    syncedToGithub: syncedToGithub ?? this.syncedToGithub,
    followedAt: followedAt ?? this.followedAt,
  );
  FollowedOwner copyWithCompanion(FollowedOwnersCompanion data) {
    return FollowedOwner(
      login: data.login.present ? data.login.value : this.login,
      avatarUrl: data.avatarUrl.present ? data.avatarUrl.value : this.avatarUrl,
      syncedToGithub: data.syncedToGithub.present
          ? data.syncedToGithub.value
          : this.syncedToGithub,
      followedAt: data.followedAt.present
          ? data.followedAt.value
          : this.followedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FollowedOwner(')
          ..write('login: $login, ')
          ..write('avatarUrl: $avatarUrl, ')
          ..write('syncedToGithub: $syncedToGithub, ')
          ..write('followedAt: $followedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(login, avatarUrl, syncedToGithub, followedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FollowedOwner &&
          other.login == this.login &&
          other.avatarUrl == this.avatarUrl &&
          other.syncedToGithub == this.syncedToGithub &&
          other.followedAt == this.followedAt);
}

class FollowedOwnersCompanion extends UpdateCompanion<FollowedOwner> {
  final Value<String> login;
  final Value<String> avatarUrl;
  final Value<bool> syncedToGithub;
  final Value<DateTime> followedAt;
  final Value<int> rowid;
  const FollowedOwnersCompanion({
    this.login = const Value.absent(),
    this.avatarUrl = const Value.absent(),
    this.syncedToGithub = const Value.absent(),
    this.followedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FollowedOwnersCompanion.insert({
    required String login,
    this.avatarUrl = const Value.absent(),
    this.syncedToGithub = const Value.absent(),
    this.followedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : login = Value(login);
  static Insertable<FollowedOwner> custom({
    Expression<String>? login,
    Expression<String>? avatarUrl,
    Expression<bool>? syncedToGithub,
    Expression<DateTime>? followedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (login != null) 'login': login,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
      if (syncedToGithub != null) 'synced_to_github': syncedToGithub,
      if (followedAt != null) 'followed_at': followedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FollowedOwnersCompanion copyWith({
    Value<String>? login,
    Value<String>? avatarUrl,
    Value<bool>? syncedToGithub,
    Value<DateTime>? followedAt,
    Value<int>? rowid,
  }) {
    return FollowedOwnersCompanion(
      login: login ?? this.login,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      syncedToGithub: syncedToGithub ?? this.syncedToGithub,
      followedAt: followedAt ?? this.followedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (login.present) {
      map['login'] = Variable<String>(login.value);
    }
    if (avatarUrl.present) {
      map['avatar_url'] = Variable<String>(avatarUrl.value);
    }
    if (syncedToGithub.present) {
      map['synced_to_github'] = Variable<bool>(syncedToGithub.value);
    }
    if (followedAt.present) {
      map['followed_at'] = Variable<DateTime>(followedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FollowedOwnersCompanion(')
          ..write('login: $login, ')
          ..write('avatarUrl: $avatarUrl, ')
          ..write('syncedToGithub: $syncedToGithub, ')
          ..write('followedAt: $followedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FeedSnapshotsTable extends FeedSnapshots
    with TableInfo<$FeedSnapshotsTable, FeedSnapshot> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FeedSnapshotsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _cacheKeyMeta = const VerificationMeta(
    'cacheKey',
  );
  @override
  late final GeneratedColumn<String> cacheKey = GeneratedColumn<String>(
    'cache_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  List<GeneratedColumn> get $columns => [cacheKey, payloadJson, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'feed_snapshots';
  @override
  VerificationContext validateIntegrity(
    Insertable<FeedSnapshot> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('cache_key')) {
      context.handle(
        _cacheKeyMeta,
        cacheKey.isAcceptableOrUnknown(data['cache_key']!, _cacheKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_cacheKeyMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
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
  Set<GeneratedColumn> get $primaryKey => {cacheKey};
  @override
  FeedSnapshot map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FeedSnapshot(
      cacheKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cache_key'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $FeedSnapshotsTable createAlias(String alias) {
    return $FeedSnapshotsTable(attachedDatabase, alias);
  }
}

class FeedSnapshot extends DataClass implements Insertable<FeedSnapshot> {
  final String cacheKey;
  final String payloadJson;
  final DateTime updatedAt;
  const FeedSnapshot({
    required this.cacheKey,
    required this.payloadJson,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['cache_key'] = Variable<String>(cacheKey);
    map['payload_json'] = Variable<String>(payloadJson);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  FeedSnapshotsCompanion toCompanion(bool nullToAbsent) {
    return FeedSnapshotsCompanion(
      cacheKey: Value(cacheKey),
      payloadJson: Value(payloadJson),
      updatedAt: Value(updatedAt),
    );
  }

  factory FeedSnapshot.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FeedSnapshot(
      cacheKey: serializer.fromJson<String>(json['cacheKey']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'cacheKey': serializer.toJson<String>(cacheKey),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  FeedSnapshot copyWith({
    String? cacheKey,
    String? payloadJson,
    DateTime? updatedAt,
  }) => FeedSnapshot(
    cacheKey: cacheKey ?? this.cacheKey,
    payloadJson: payloadJson ?? this.payloadJson,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  FeedSnapshot copyWithCompanion(FeedSnapshotsCompanion data) {
    return FeedSnapshot(
      cacheKey: data.cacheKey.present ? data.cacheKey.value : this.cacheKey,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FeedSnapshot(')
          ..write('cacheKey: $cacheKey, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(cacheKey, payloadJson, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FeedSnapshot &&
          other.cacheKey == this.cacheKey &&
          other.payloadJson == this.payloadJson &&
          other.updatedAt == this.updatedAt);
}

class FeedSnapshotsCompanion extends UpdateCompanion<FeedSnapshot> {
  final Value<String> cacheKey;
  final Value<String> payloadJson;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const FeedSnapshotsCompanion({
    this.cacheKey = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FeedSnapshotsCompanion.insert({
    required String cacheKey,
    required String payloadJson,
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : cacheKey = Value(cacheKey),
       payloadJson = Value(payloadJson);
  static Insertable<FeedSnapshot> custom({
    Expression<String>? cacheKey,
    Expression<String>? payloadJson,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (cacheKey != null) 'cache_key': cacheKey,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FeedSnapshotsCompanion copyWith({
    Value<String>? cacheKey,
    Value<String>? payloadJson,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return FeedSnapshotsCompanion(
      cacheKey: cacheKey ?? this.cacheKey,
      payloadJson: payloadJson ?? this.payloadJson,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (cacheKey.present) {
      map['cache_key'] = Variable<String>(cacheKey.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FeedSnapshotsCompanion(')
          ..write('cacheKey: $cacheKey, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ReposCacheTable reposCache = $ReposCacheTable(this);
  late final $ReadmeOfflineTable readmeOffline = $ReadmeOfflineTable(this);
  late final $UserCollectionsTable userCollections = $UserCollectionsTable(
    this,
  );
  late final $CollectionItemsTable collectionItems = $CollectionItemsTable(
    this,
  );
  late final $RepoNotesTable repoNotes = $RepoNotesTable(this);
  late final $CustomChannelsTable customChannels = $CustomChannelsTable(this);
  late final $WatchedReleasesTable watchedReleases = $WatchedReleasesTable(
    this,
  );
  late final $ActivityEventsTable activityEvents = $ActivityEventsTable(this);
  late final $StarredReposTable starredRepos = $StarredReposTable(this);
  late final $FollowedOwnersTable followedOwners = $FollowedOwnersTable(this);
  late final $FeedSnapshotsTable feedSnapshots = $FeedSnapshotsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    reposCache,
    readmeOffline,
    userCollections,
    collectionItems,
    repoNotes,
    customChannels,
    watchedReleases,
    activityEvents,
    starredRepos,
    followedOwners,
    feedSnapshots,
  ];
}

typedef $$ReposCacheTableCreateCompanionBuilder =
    ReposCacheCompanion Function({
      required String repoId,
      required String payloadJson,
      Value<String> category,
      Value<int> stars,
      Value<DateTime> fetchedAt,
      Value<int> rowid,
    });
typedef $$ReposCacheTableUpdateCompanionBuilder =
    ReposCacheCompanion Function({
      Value<String> repoId,
      Value<String> payloadJson,
      Value<String> category,
      Value<int> stars,
      Value<DateTime> fetchedAt,
      Value<int> rowid,
    });

class $$ReposCacheTableFilterComposer
    extends Composer<_$AppDatabase, $ReposCacheTable> {
  $$ReposCacheTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get repoId => $composableBuilder(
    column: $table.repoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stars => $composableBuilder(
    column: $table.stars,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReposCacheTableOrderingComposer
    extends Composer<_$AppDatabase, $ReposCacheTable> {
  $$ReposCacheTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get repoId => $composableBuilder(
    column: $table.repoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stars => $composableBuilder(
    column: $table.stars,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReposCacheTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReposCacheTable> {
  $$ReposCacheTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get repoId =>
      $composableBuilder(column: $table.repoId, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<int> get stars =>
      $composableBuilder(column: $table.stars, builder: (column) => column);

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$ReposCacheTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReposCacheTable,
          ReposCacheData,
          $$ReposCacheTableFilterComposer,
          $$ReposCacheTableOrderingComposer,
          $$ReposCacheTableAnnotationComposer,
          $$ReposCacheTableCreateCompanionBuilder,
          $$ReposCacheTableUpdateCompanionBuilder,
          (
            ReposCacheData,
            BaseReferences<_$AppDatabase, $ReposCacheTable, ReposCacheData>,
          ),
          ReposCacheData,
          PrefetchHooks Function()
        > {
  $$ReposCacheTableTableManager(_$AppDatabase db, $ReposCacheTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReposCacheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReposCacheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReposCacheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> repoId = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<int> stars = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReposCacheCompanion(
                repoId: repoId,
                payloadJson: payloadJson,
                category: category,
                stars: stars,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String repoId,
                required String payloadJson,
                Value<String> category = const Value.absent(),
                Value<int> stars = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReposCacheCompanion.insert(
                repoId: repoId,
                payloadJson: payloadJson,
                category: category,
                stars: stars,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReposCacheTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReposCacheTable,
      ReposCacheData,
      $$ReposCacheTableFilterComposer,
      $$ReposCacheTableOrderingComposer,
      $$ReposCacheTableAnnotationComposer,
      $$ReposCacheTableCreateCompanionBuilder,
      $$ReposCacheTableUpdateCompanionBuilder,
      (
        ReposCacheData,
        BaseReferences<_$AppDatabase, $ReposCacheTable, ReposCacheData>,
      ),
      ReposCacheData,
      PrefetchHooks Function()
    >;
typedef $$ReadmeOfflineTableCreateCompanionBuilder =
    ReadmeOfflineCompanion Function({
      required String repoId,
      required String rawMarkdown,
      Value<String?> zhMarkdown,
      Value<String?> zhPath,
      Value<String> cleanedText,
      Value<int> sizeBytes,
      Value<DateTime> cachedAt,
      Value<int> rowid,
    });
typedef $$ReadmeOfflineTableUpdateCompanionBuilder =
    ReadmeOfflineCompanion Function({
      Value<String> repoId,
      Value<String> rawMarkdown,
      Value<String?> zhMarkdown,
      Value<String?> zhPath,
      Value<String> cleanedText,
      Value<int> sizeBytes,
      Value<DateTime> cachedAt,
      Value<int> rowid,
    });

class $$ReadmeOfflineTableFilterComposer
    extends Composer<_$AppDatabase, $ReadmeOfflineTable> {
  $$ReadmeOfflineTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get repoId => $composableBuilder(
    column: $table.repoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rawMarkdown => $composableBuilder(
    column: $table.rawMarkdown,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get zhMarkdown => $composableBuilder(
    column: $table.zhMarkdown,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get zhPath => $composableBuilder(
    column: $table.zhPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cleanedText => $composableBuilder(
    column: $table.cleanedText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReadmeOfflineTableOrderingComposer
    extends Composer<_$AppDatabase, $ReadmeOfflineTable> {
  $$ReadmeOfflineTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get repoId => $composableBuilder(
    column: $table.repoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rawMarkdown => $composableBuilder(
    column: $table.rawMarkdown,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get zhMarkdown => $composableBuilder(
    column: $table.zhMarkdown,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get zhPath => $composableBuilder(
    column: $table.zhPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cleanedText => $composableBuilder(
    column: $table.cleanedText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReadmeOfflineTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReadmeOfflineTable> {
  $$ReadmeOfflineTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get repoId =>
      $composableBuilder(column: $table.repoId, builder: (column) => column);

  GeneratedColumn<String> get rawMarkdown => $composableBuilder(
    column: $table.rawMarkdown,
    builder: (column) => column,
  );

  GeneratedColumn<String> get zhMarkdown => $composableBuilder(
    column: $table.zhMarkdown,
    builder: (column) => column,
  );

  GeneratedColumn<String> get zhPath =>
      $composableBuilder(column: $table.zhPath, builder: (column) => column);

  GeneratedColumn<String> get cleanedText => $composableBuilder(
    column: $table.cleanedText,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<DateTime> get cachedAt =>
      $composableBuilder(column: $table.cachedAt, builder: (column) => column);
}

class $$ReadmeOfflineTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReadmeOfflineTable,
          ReadmeOfflineData,
          $$ReadmeOfflineTableFilterComposer,
          $$ReadmeOfflineTableOrderingComposer,
          $$ReadmeOfflineTableAnnotationComposer,
          $$ReadmeOfflineTableCreateCompanionBuilder,
          $$ReadmeOfflineTableUpdateCompanionBuilder,
          (
            ReadmeOfflineData,
            BaseReferences<
              _$AppDatabase,
              $ReadmeOfflineTable,
              ReadmeOfflineData
            >,
          ),
          ReadmeOfflineData,
          PrefetchHooks Function()
        > {
  $$ReadmeOfflineTableTableManager(_$AppDatabase db, $ReadmeOfflineTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReadmeOfflineTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReadmeOfflineTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReadmeOfflineTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> repoId = const Value.absent(),
                Value<String> rawMarkdown = const Value.absent(),
                Value<String?> zhMarkdown = const Value.absent(),
                Value<String?> zhPath = const Value.absent(),
                Value<String> cleanedText = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<DateTime> cachedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReadmeOfflineCompanion(
                repoId: repoId,
                rawMarkdown: rawMarkdown,
                zhMarkdown: zhMarkdown,
                zhPath: zhPath,
                cleanedText: cleanedText,
                sizeBytes: sizeBytes,
                cachedAt: cachedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String repoId,
                required String rawMarkdown,
                Value<String?> zhMarkdown = const Value.absent(),
                Value<String?> zhPath = const Value.absent(),
                Value<String> cleanedText = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<DateTime> cachedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReadmeOfflineCompanion.insert(
                repoId: repoId,
                rawMarkdown: rawMarkdown,
                zhMarkdown: zhMarkdown,
                zhPath: zhPath,
                cleanedText: cleanedText,
                sizeBytes: sizeBytes,
                cachedAt: cachedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReadmeOfflineTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReadmeOfflineTable,
      ReadmeOfflineData,
      $$ReadmeOfflineTableFilterComposer,
      $$ReadmeOfflineTableOrderingComposer,
      $$ReadmeOfflineTableAnnotationComposer,
      $$ReadmeOfflineTableCreateCompanionBuilder,
      $$ReadmeOfflineTableUpdateCompanionBuilder,
      (
        ReadmeOfflineData,
        BaseReferences<_$AppDatabase, $ReadmeOfflineTable, ReadmeOfflineData>,
      ),
      ReadmeOfflineData,
      PrefetchHooks Function()
    >;
typedef $$UserCollectionsTableCreateCompanionBuilder =
    UserCollectionsCompanion Function({
      Value<int> id,
      required String name,
      Value<String> description,
      Value<DateTime> createdAt,
    });
typedef $$UserCollectionsTableUpdateCompanionBuilder =
    UserCollectionsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> description,
      Value<DateTime> createdAt,
    });

class $$UserCollectionsTableFilterComposer
    extends Composer<_$AppDatabase, $UserCollectionsTable> {
  $$UserCollectionsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserCollectionsTableOrderingComposer
    extends Composer<_$AppDatabase, $UserCollectionsTable> {
  $$UserCollectionsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserCollectionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserCollectionsTable> {
  $$UserCollectionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$UserCollectionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserCollectionsTable,
          UserCollection,
          $$UserCollectionsTableFilterComposer,
          $$UserCollectionsTableOrderingComposer,
          $$UserCollectionsTableAnnotationComposer,
          $$UserCollectionsTableCreateCompanionBuilder,
          $$UserCollectionsTableUpdateCompanionBuilder,
          (
            UserCollection,
            BaseReferences<
              _$AppDatabase,
              $UserCollectionsTable,
              UserCollection
            >,
          ),
          UserCollection,
          PrefetchHooks Function()
        > {
  $$UserCollectionsTableTableManager(
    _$AppDatabase db,
    $UserCollectionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserCollectionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserCollectionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserCollectionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => UserCollectionsCompanion(
                id: id,
                name: name,
                description: description,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String> description = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => UserCollectionsCompanion.insert(
                id: id,
                name: name,
                description: description,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserCollectionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserCollectionsTable,
      UserCollection,
      $$UserCollectionsTableFilterComposer,
      $$UserCollectionsTableOrderingComposer,
      $$UserCollectionsTableAnnotationComposer,
      $$UserCollectionsTableCreateCompanionBuilder,
      $$UserCollectionsTableUpdateCompanionBuilder,
      (
        UserCollection,
        BaseReferences<_$AppDatabase, $UserCollectionsTable, UserCollection>,
      ),
      UserCollection,
      PrefetchHooks Function()
    >;
typedef $$CollectionItemsTableCreateCompanionBuilder =
    CollectionItemsCompanion Function({
      required String repoId,
      Value<int> collectionId,
      Value<bool> isReadLater,
      Value<DateTime> addedAt,
      Value<int> rowid,
    });
typedef $$CollectionItemsTableUpdateCompanionBuilder =
    CollectionItemsCompanion Function({
      Value<String> repoId,
      Value<int> collectionId,
      Value<bool> isReadLater,
      Value<DateTime> addedAt,
      Value<int> rowid,
    });

class $$CollectionItemsTableFilterComposer
    extends Composer<_$AppDatabase, $CollectionItemsTable> {
  $$CollectionItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get repoId => $composableBuilder(
    column: $table.repoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get collectionId => $composableBuilder(
    column: $table.collectionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isReadLater => $composableBuilder(
    column: $table.isReadLater,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CollectionItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $CollectionItemsTable> {
  $$CollectionItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get repoId => $composableBuilder(
    column: $table.repoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get collectionId => $composableBuilder(
    column: $table.collectionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isReadLater => $composableBuilder(
    column: $table.isReadLater,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CollectionItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CollectionItemsTable> {
  $$CollectionItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get repoId =>
      $composableBuilder(column: $table.repoId, builder: (column) => column);

  GeneratedColumn<int> get collectionId => $composableBuilder(
    column: $table.collectionId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isReadLater => $composableBuilder(
    column: $table.isReadLater,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);
}

class $$CollectionItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CollectionItemsTable,
          CollectionItem,
          $$CollectionItemsTableFilterComposer,
          $$CollectionItemsTableOrderingComposer,
          $$CollectionItemsTableAnnotationComposer,
          $$CollectionItemsTableCreateCompanionBuilder,
          $$CollectionItemsTableUpdateCompanionBuilder,
          (
            CollectionItem,
            BaseReferences<
              _$AppDatabase,
              $CollectionItemsTable,
              CollectionItem
            >,
          ),
          CollectionItem,
          PrefetchHooks Function()
        > {
  $$CollectionItemsTableTableManager(
    _$AppDatabase db,
    $CollectionItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CollectionItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CollectionItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CollectionItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> repoId = const Value.absent(),
                Value<int> collectionId = const Value.absent(),
                Value<bool> isReadLater = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CollectionItemsCompanion(
                repoId: repoId,
                collectionId: collectionId,
                isReadLater: isReadLater,
                addedAt: addedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String repoId,
                Value<int> collectionId = const Value.absent(),
                Value<bool> isReadLater = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CollectionItemsCompanion.insert(
                repoId: repoId,
                collectionId: collectionId,
                isReadLater: isReadLater,
                addedAt: addedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CollectionItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CollectionItemsTable,
      CollectionItem,
      $$CollectionItemsTableFilterComposer,
      $$CollectionItemsTableOrderingComposer,
      $$CollectionItemsTableAnnotationComposer,
      $$CollectionItemsTableCreateCompanionBuilder,
      $$CollectionItemsTableUpdateCompanionBuilder,
      (
        CollectionItem,
        BaseReferences<_$AppDatabase, $CollectionItemsTable, CollectionItem>,
      ),
      CollectionItem,
      PrefetchHooks Function()
    >;
typedef $$RepoNotesTableCreateCompanionBuilder =
    RepoNotesCompanion Function({
      required String repoId,
      required String content,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$RepoNotesTableUpdateCompanionBuilder =
    RepoNotesCompanion Function({
      Value<String> repoId,
      Value<String> content,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$RepoNotesTableFilterComposer
    extends Composer<_$AppDatabase, $RepoNotesTable> {
  $$RepoNotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get repoId => $composableBuilder(
    column: $table.repoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RepoNotesTableOrderingComposer
    extends Composer<_$AppDatabase, $RepoNotesTable> {
  $$RepoNotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get repoId => $composableBuilder(
    column: $table.repoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RepoNotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RepoNotesTable> {
  $$RepoNotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get repoId =>
      $composableBuilder(column: $table.repoId, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$RepoNotesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RepoNotesTable,
          RepoNote,
          $$RepoNotesTableFilterComposer,
          $$RepoNotesTableOrderingComposer,
          $$RepoNotesTableAnnotationComposer,
          $$RepoNotesTableCreateCompanionBuilder,
          $$RepoNotesTableUpdateCompanionBuilder,
          (RepoNote, BaseReferences<_$AppDatabase, $RepoNotesTable, RepoNote>),
          RepoNote,
          PrefetchHooks Function()
        > {
  $$RepoNotesTableTableManager(_$AppDatabase db, $RepoNotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RepoNotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RepoNotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RepoNotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> repoId = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RepoNotesCompanion(
                repoId: repoId,
                content: content,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String repoId,
                required String content,
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RepoNotesCompanion.insert(
                repoId: repoId,
                content: content,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RepoNotesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RepoNotesTable,
      RepoNote,
      $$RepoNotesTableFilterComposer,
      $$RepoNotesTableOrderingComposer,
      $$RepoNotesTableAnnotationComposer,
      $$RepoNotesTableCreateCompanionBuilder,
      $$RepoNotesTableUpdateCompanionBuilder,
      (RepoNote, BaseReferences<_$AppDatabase, $RepoNotesTable, RepoNote>),
      RepoNote,
      PrefetchHooks Function()
    >;
typedef $$CustomChannelsTableCreateCompanionBuilder =
    CustomChannelsCompanion Function({
      Value<int> id,
      required String name,
      required String query,
      Value<String> lang,
      Value<int> days,
      Value<int> minStars,
      Value<double> popularityWeight,
      Value<String> boostWordsJson,
      Value<DateTime> createdAt,
    });
typedef $$CustomChannelsTableUpdateCompanionBuilder =
    CustomChannelsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> query,
      Value<String> lang,
      Value<int> days,
      Value<int> minStars,
      Value<double> popularityWeight,
      Value<String> boostWordsJson,
      Value<DateTime> createdAt,
    });

class $$CustomChannelsTableFilterComposer
    extends Composer<_$AppDatabase, $CustomChannelsTable> {
  $$CustomChannelsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get query => $composableBuilder(
    column: $table.query,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lang => $composableBuilder(
    column: $table.lang,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get days => $composableBuilder(
    column: $table.days,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minStars => $composableBuilder(
    column: $table.minStars,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get popularityWeight => $composableBuilder(
    column: $table.popularityWeight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get boostWordsJson => $composableBuilder(
    column: $table.boostWordsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CustomChannelsTableOrderingComposer
    extends Composer<_$AppDatabase, $CustomChannelsTable> {
  $$CustomChannelsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get query => $composableBuilder(
    column: $table.query,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lang => $composableBuilder(
    column: $table.lang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get days => $composableBuilder(
    column: $table.days,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minStars => $composableBuilder(
    column: $table.minStars,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get popularityWeight => $composableBuilder(
    column: $table.popularityWeight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get boostWordsJson => $composableBuilder(
    column: $table.boostWordsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CustomChannelsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CustomChannelsTable> {
  $$CustomChannelsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get query =>
      $composableBuilder(column: $table.query, builder: (column) => column);

  GeneratedColumn<String> get lang =>
      $composableBuilder(column: $table.lang, builder: (column) => column);

  GeneratedColumn<int> get days =>
      $composableBuilder(column: $table.days, builder: (column) => column);

  GeneratedColumn<int> get minStars =>
      $composableBuilder(column: $table.minStars, builder: (column) => column);

  GeneratedColumn<double> get popularityWeight => $composableBuilder(
    column: $table.popularityWeight,
    builder: (column) => column,
  );

  GeneratedColumn<String> get boostWordsJson => $composableBuilder(
    column: $table.boostWordsJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$CustomChannelsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CustomChannelsTable,
          CustomChannel,
          $$CustomChannelsTableFilterComposer,
          $$CustomChannelsTableOrderingComposer,
          $$CustomChannelsTableAnnotationComposer,
          $$CustomChannelsTableCreateCompanionBuilder,
          $$CustomChannelsTableUpdateCompanionBuilder,
          (
            CustomChannel,
            BaseReferences<_$AppDatabase, $CustomChannelsTable, CustomChannel>,
          ),
          CustomChannel,
          PrefetchHooks Function()
        > {
  $$CustomChannelsTableTableManager(
    _$AppDatabase db,
    $CustomChannelsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomChannelsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomChannelsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomChannelsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> query = const Value.absent(),
                Value<String> lang = const Value.absent(),
                Value<int> days = const Value.absent(),
                Value<int> minStars = const Value.absent(),
                Value<double> popularityWeight = const Value.absent(),
                Value<String> boostWordsJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => CustomChannelsCompanion(
                id: id,
                name: name,
                query: query,
                lang: lang,
                days: days,
                minStars: minStars,
                popularityWeight: popularityWeight,
                boostWordsJson: boostWordsJson,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String query,
                Value<String> lang = const Value.absent(),
                Value<int> days = const Value.absent(),
                Value<int> minStars = const Value.absent(),
                Value<double> popularityWeight = const Value.absent(),
                Value<String> boostWordsJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => CustomChannelsCompanion.insert(
                id: id,
                name: name,
                query: query,
                lang: lang,
                days: days,
                minStars: minStars,
                popularityWeight: popularityWeight,
                boostWordsJson: boostWordsJson,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CustomChannelsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CustomChannelsTable,
      CustomChannel,
      $$CustomChannelsTableFilterComposer,
      $$CustomChannelsTableOrderingComposer,
      $$CustomChannelsTableAnnotationComposer,
      $$CustomChannelsTableCreateCompanionBuilder,
      $$CustomChannelsTableUpdateCompanionBuilder,
      (
        CustomChannel,
        BaseReferences<_$AppDatabase, $CustomChannelsTable, CustomChannel>,
      ),
      CustomChannel,
      PrefetchHooks Function()
    >;
typedef $$WatchedReleasesTableCreateCompanionBuilder =
    WatchedReleasesCompanion Function({
      required String repoId,
      Value<bool> isPinned,
      Value<bool> isMuted,
      Value<String?> lastReadTag,
      Value<String?> latestTag,
      Value<String?> latestName,
      Value<String?> latestBody,
      Value<String?> latestHtmlUrl,
      Value<String?> latestPublishedAt,
      Value<String?> aiSummaryJson,
      Value<DateTime> checkedAt,
      Value<int> rowid,
    });
typedef $$WatchedReleasesTableUpdateCompanionBuilder =
    WatchedReleasesCompanion Function({
      Value<String> repoId,
      Value<bool> isPinned,
      Value<bool> isMuted,
      Value<String?> lastReadTag,
      Value<String?> latestTag,
      Value<String?> latestName,
      Value<String?> latestBody,
      Value<String?> latestHtmlUrl,
      Value<String?> latestPublishedAt,
      Value<String?> aiSummaryJson,
      Value<DateTime> checkedAt,
      Value<int> rowid,
    });

class $$WatchedReleasesTableFilterComposer
    extends Composer<_$AppDatabase, $WatchedReleasesTable> {
  $$WatchedReleasesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get repoId => $composableBuilder(
    column: $table.repoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPinned => $composableBuilder(
    column: $table.isPinned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isMuted => $composableBuilder(
    column: $table.isMuted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastReadTag => $composableBuilder(
    column: $table.lastReadTag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get latestTag => $composableBuilder(
    column: $table.latestTag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get latestName => $composableBuilder(
    column: $table.latestName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get latestBody => $composableBuilder(
    column: $table.latestBody,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get latestHtmlUrl => $composableBuilder(
    column: $table.latestHtmlUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get latestPublishedAt => $composableBuilder(
    column: $table.latestPublishedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aiSummaryJson => $composableBuilder(
    column: $table.aiSummaryJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get checkedAt => $composableBuilder(
    column: $table.checkedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WatchedReleasesTableOrderingComposer
    extends Composer<_$AppDatabase, $WatchedReleasesTable> {
  $$WatchedReleasesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get repoId => $composableBuilder(
    column: $table.repoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPinned => $composableBuilder(
    column: $table.isPinned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isMuted => $composableBuilder(
    column: $table.isMuted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastReadTag => $composableBuilder(
    column: $table.lastReadTag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get latestTag => $composableBuilder(
    column: $table.latestTag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get latestName => $composableBuilder(
    column: $table.latestName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get latestBody => $composableBuilder(
    column: $table.latestBody,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get latestHtmlUrl => $composableBuilder(
    column: $table.latestHtmlUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get latestPublishedAt => $composableBuilder(
    column: $table.latestPublishedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aiSummaryJson => $composableBuilder(
    column: $table.aiSummaryJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get checkedAt => $composableBuilder(
    column: $table.checkedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WatchedReleasesTableAnnotationComposer
    extends Composer<_$AppDatabase, $WatchedReleasesTable> {
  $$WatchedReleasesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get repoId =>
      $composableBuilder(column: $table.repoId, builder: (column) => column);

  GeneratedColumn<bool> get isPinned =>
      $composableBuilder(column: $table.isPinned, builder: (column) => column);

  GeneratedColumn<bool> get isMuted =>
      $composableBuilder(column: $table.isMuted, builder: (column) => column);

  GeneratedColumn<String> get lastReadTag => $composableBuilder(
    column: $table.lastReadTag,
    builder: (column) => column,
  );

  GeneratedColumn<String> get latestTag =>
      $composableBuilder(column: $table.latestTag, builder: (column) => column);

  GeneratedColumn<String> get latestName => $composableBuilder(
    column: $table.latestName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get latestBody => $composableBuilder(
    column: $table.latestBody,
    builder: (column) => column,
  );

  GeneratedColumn<String> get latestHtmlUrl => $composableBuilder(
    column: $table.latestHtmlUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get latestPublishedAt => $composableBuilder(
    column: $table.latestPublishedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get aiSummaryJson => $composableBuilder(
    column: $table.aiSummaryJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get checkedAt =>
      $composableBuilder(column: $table.checkedAt, builder: (column) => column);
}

class $$WatchedReleasesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WatchedReleasesTable,
          WatchedRelease,
          $$WatchedReleasesTableFilterComposer,
          $$WatchedReleasesTableOrderingComposer,
          $$WatchedReleasesTableAnnotationComposer,
          $$WatchedReleasesTableCreateCompanionBuilder,
          $$WatchedReleasesTableUpdateCompanionBuilder,
          (
            WatchedRelease,
            BaseReferences<
              _$AppDatabase,
              $WatchedReleasesTable,
              WatchedRelease
            >,
          ),
          WatchedRelease,
          PrefetchHooks Function()
        > {
  $$WatchedReleasesTableTableManager(
    _$AppDatabase db,
    $WatchedReleasesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WatchedReleasesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WatchedReleasesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WatchedReleasesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> repoId = const Value.absent(),
                Value<bool> isPinned = const Value.absent(),
                Value<bool> isMuted = const Value.absent(),
                Value<String?> lastReadTag = const Value.absent(),
                Value<String?> latestTag = const Value.absent(),
                Value<String?> latestName = const Value.absent(),
                Value<String?> latestBody = const Value.absent(),
                Value<String?> latestHtmlUrl = const Value.absent(),
                Value<String?> latestPublishedAt = const Value.absent(),
                Value<String?> aiSummaryJson = const Value.absent(),
                Value<DateTime> checkedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WatchedReleasesCompanion(
                repoId: repoId,
                isPinned: isPinned,
                isMuted: isMuted,
                lastReadTag: lastReadTag,
                latestTag: latestTag,
                latestName: latestName,
                latestBody: latestBody,
                latestHtmlUrl: latestHtmlUrl,
                latestPublishedAt: latestPublishedAt,
                aiSummaryJson: aiSummaryJson,
                checkedAt: checkedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String repoId,
                Value<bool> isPinned = const Value.absent(),
                Value<bool> isMuted = const Value.absent(),
                Value<String?> lastReadTag = const Value.absent(),
                Value<String?> latestTag = const Value.absent(),
                Value<String?> latestName = const Value.absent(),
                Value<String?> latestBody = const Value.absent(),
                Value<String?> latestHtmlUrl = const Value.absent(),
                Value<String?> latestPublishedAt = const Value.absent(),
                Value<String?> aiSummaryJson = const Value.absent(),
                Value<DateTime> checkedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WatchedReleasesCompanion.insert(
                repoId: repoId,
                isPinned: isPinned,
                isMuted: isMuted,
                lastReadTag: lastReadTag,
                latestTag: latestTag,
                latestName: latestName,
                latestBody: latestBody,
                latestHtmlUrl: latestHtmlUrl,
                latestPublishedAt: latestPublishedAt,
                aiSummaryJson: aiSummaryJson,
                checkedAt: checkedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WatchedReleasesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WatchedReleasesTable,
      WatchedRelease,
      $$WatchedReleasesTableFilterComposer,
      $$WatchedReleasesTableOrderingComposer,
      $$WatchedReleasesTableAnnotationComposer,
      $$WatchedReleasesTableCreateCompanionBuilder,
      $$WatchedReleasesTableUpdateCompanionBuilder,
      (
        WatchedRelease,
        BaseReferences<_$AppDatabase, $WatchedReleasesTable, WatchedRelease>,
      ),
      WatchedRelease,
      PrefetchHooks Function()
    >;
typedef $$ActivityEventsTableCreateCompanionBuilder =
    ActivityEventsCompanion Function({
      Value<int> id,
      required String repoId,
      required String eventType,
      Value<String> topic,
      Value<double> value,
      Value<DateTime> createdAt,
    });
typedef $$ActivityEventsTableUpdateCompanionBuilder =
    ActivityEventsCompanion Function({
      Value<int> id,
      Value<String> repoId,
      Value<String> eventType,
      Value<String> topic,
      Value<double> value,
      Value<DateTime> createdAt,
    });

class $$ActivityEventsTableFilterComposer
    extends Composer<_$AppDatabase, $ActivityEventsTable> {
  $$ActivityEventsTableFilterComposer({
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

  ColumnFilters<String> get repoId => $composableBuilder(
    column: $table.repoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get topic => $composableBuilder(
    column: $table.topic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ActivityEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $ActivityEventsTable> {
  $$ActivityEventsTableOrderingComposer({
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

  ColumnOrderings<String> get repoId => $composableBuilder(
    column: $table.repoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get topic => $composableBuilder(
    column: $table.topic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ActivityEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ActivityEventsTable> {
  $$ActivityEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get repoId =>
      $composableBuilder(column: $table.repoId, builder: (column) => column);

  GeneratedColumn<String> get eventType =>
      $composableBuilder(column: $table.eventType, builder: (column) => column);

  GeneratedColumn<String> get topic =>
      $composableBuilder(column: $table.topic, builder: (column) => column);

  GeneratedColumn<double> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ActivityEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ActivityEventsTable,
          ActivityEvent,
          $$ActivityEventsTableFilterComposer,
          $$ActivityEventsTableOrderingComposer,
          $$ActivityEventsTableAnnotationComposer,
          $$ActivityEventsTableCreateCompanionBuilder,
          $$ActivityEventsTableUpdateCompanionBuilder,
          (
            ActivityEvent,
            BaseReferences<_$AppDatabase, $ActivityEventsTable, ActivityEvent>,
          ),
          ActivityEvent,
          PrefetchHooks Function()
        > {
  $$ActivityEventsTableTableManager(
    _$AppDatabase db,
    $ActivityEventsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ActivityEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ActivityEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ActivityEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> repoId = const Value.absent(),
                Value<String> eventType = const Value.absent(),
                Value<String> topic = const Value.absent(),
                Value<double> value = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ActivityEventsCompanion(
                id: id,
                repoId: repoId,
                eventType: eventType,
                topic: topic,
                value: value,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String repoId,
                required String eventType,
                Value<String> topic = const Value.absent(),
                Value<double> value = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ActivityEventsCompanion.insert(
                id: id,
                repoId: repoId,
                eventType: eventType,
                topic: topic,
                value: value,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ActivityEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ActivityEventsTable,
      ActivityEvent,
      $$ActivityEventsTableFilterComposer,
      $$ActivityEventsTableOrderingComposer,
      $$ActivityEventsTableAnnotationComposer,
      $$ActivityEventsTableCreateCompanionBuilder,
      $$ActivityEventsTableUpdateCompanionBuilder,
      (
        ActivityEvent,
        BaseReferences<_$AppDatabase, $ActivityEventsTable, ActivityEvent>,
      ),
      ActivityEvent,
      PrefetchHooks Function()
    >;
typedef $$StarredReposTableCreateCompanionBuilder =
    StarredReposCompanion Function({
      required String repoId,
      Value<DateTime> starredAt,
      Value<int> rowid,
    });
typedef $$StarredReposTableUpdateCompanionBuilder =
    StarredReposCompanion Function({
      Value<String> repoId,
      Value<DateTime> starredAt,
      Value<int> rowid,
    });

class $$StarredReposTableFilterComposer
    extends Composer<_$AppDatabase, $StarredReposTable> {
  $$StarredReposTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get repoId => $composableBuilder(
    column: $table.repoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get starredAt => $composableBuilder(
    column: $table.starredAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StarredReposTableOrderingComposer
    extends Composer<_$AppDatabase, $StarredReposTable> {
  $$StarredReposTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get repoId => $composableBuilder(
    column: $table.repoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get starredAt => $composableBuilder(
    column: $table.starredAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StarredReposTableAnnotationComposer
    extends Composer<_$AppDatabase, $StarredReposTable> {
  $$StarredReposTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get repoId =>
      $composableBuilder(column: $table.repoId, builder: (column) => column);

  GeneratedColumn<DateTime> get starredAt =>
      $composableBuilder(column: $table.starredAt, builder: (column) => column);
}

class $$StarredReposTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StarredReposTable,
          StarredRepo,
          $$StarredReposTableFilterComposer,
          $$StarredReposTableOrderingComposer,
          $$StarredReposTableAnnotationComposer,
          $$StarredReposTableCreateCompanionBuilder,
          $$StarredReposTableUpdateCompanionBuilder,
          (
            StarredRepo,
            BaseReferences<_$AppDatabase, $StarredReposTable, StarredRepo>,
          ),
          StarredRepo,
          PrefetchHooks Function()
        > {
  $$StarredReposTableTableManager(_$AppDatabase db, $StarredReposTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StarredReposTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StarredReposTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StarredReposTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> repoId = const Value.absent(),
                Value<DateTime> starredAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StarredReposCompanion(
                repoId: repoId,
                starredAt: starredAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String repoId,
                Value<DateTime> starredAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StarredReposCompanion.insert(
                repoId: repoId,
                starredAt: starredAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StarredReposTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StarredReposTable,
      StarredRepo,
      $$StarredReposTableFilterComposer,
      $$StarredReposTableOrderingComposer,
      $$StarredReposTableAnnotationComposer,
      $$StarredReposTableCreateCompanionBuilder,
      $$StarredReposTableUpdateCompanionBuilder,
      (
        StarredRepo,
        BaseReferences<_$AppDatabase, $StarredReposTable, StarredRepo>,
      ),
      StarredRepo,
      PrefetchHooks Function()
    >;
typedef $$FollowedOwnersTableCreateCompanionBuilder =
    FollowedOwnersCompanion Function({
      required String login,
      Value<String> avatarUrl,
      Value<bool> syncedToGithub,
      Value<DateTime> followedAt,
      Value<int> rowid,
    });
typedef $$FollowedOwnersTableUpdateCompanionBuilder =
    FollowedOwnersCompanion Function({
      Value<String> login,
      Value<String> avatarUrl,
      Value<bool> syncedToGithub,
      Value<DateTime> followedAt,
      Value<int> rowid,
    });

class $$FollowedOwnersTableFilterComposer
    extends Composer<_$AppDatabase, $FollowedOwnersTable> {
  $$FollowedOwnersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get login => $composableBuilder(
    column: $table.login,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatarUrl => $composableBuilder(
    column: $table.avatarUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get syncedToGithub => $composableBuilder(
    column: $table.syncedToGithub,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get followedAt => $composableBuilder(
    column: $table.followedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FollowedOwnersTableOrderingComposer
    extends Composer<_$AppDatabase, $FollowedOwnersTable> {
  $$FollowedOwnersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get login => $composableBuilder(
    column: $table.login,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatarUrl => $composableBuilder(
    column: $table.avatarUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get syncedToGithub => $composableBuilder(
    column: $table.syncedToGithub,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get followedAt => $composableBuilder(
    column: $table.followedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FollowedOwnersTableAnnotationComposer
    extends Composer<_$AppDatabase, $FollowedOwnersTable> {
  $$FollowedOwnersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get login =>
      $composableBuilder(column: $table.login, builder: (column) => column);

  GeneratedColumn<String> get avatarUrl =>
      $composableBuilder(column: $table.avatarUrl, builder: (column) => column);

  GeneratedColumn<bool> get syncedToGithub => $composableBuilder(
    column: $table.syncedToGithub,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get followedAt => $composableBuilder(
    column: $table.followedAt,
    builder: (column) => column,
  );
}

class $$FollowedOwnersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FollowedOwnersTable,
          FollowedOwner,
          $$FollowedOwnersTableFilterComposer,
          $$FollowedOwnersTableOrderingComposer,
          $$FollowedOwnersTableAnnotationComposer,
          $$FollowedOwnersTableCreateCompanionBuilder,
          $$FollowedOwnersTableUpdateCompanionBuilder,
          (
            FollowedOwner,
            BaseReferences<_$AppDatabase, $FollowedOwnersTable, FollowedOwner>,
          ),
          FollowedOwner,
          PrefetchHooks Function()
        > {
  $$FollowedOwnersTableTableManager(
    _$AppDatabase db,
    $FollowedOwnersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FollowedOwnersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FollowedOwnersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FollowedOwnersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> login = const Value.absent(),
                Value<String> avatarUrl = const Value.absent(),
                Value<bool> syncedToGithub = const Value.absent(),
                Value<DateTime> followedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FollowedOwnersCompanion(
                login: login,
                avatarUrl: avatarUrl,
                syncedToGithub: syncedToGithub,
                followedAt: followedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String login,
                Value<String> avatarUrl = const Value.absent(),
                Value<bool> syncedToGithub = const Value.absent(),
                Value<DateTime> followedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FollowedOwnersCompanion.insert(
                login: login,
                avatarUrl: avatarUrl,
                syncedToGithub: syncedToGithub,
                followedAt: followedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FollowedOwnersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FollowedOwnersTable,
      FollowedOwner,
      $$FollowedOwnersTableFilterComposer,
      $$FollowedOwnersTableOrderingComposer,
      $$FollowedOwnersTableAnnotationComposer,
      $$FollowedOwnersTableCreateCompanionBuilder,
      $$FollowedOwnersTableUpdateCompanionBuilder,
      (
        FollowedOwner,
        BaseReferences<_$AppDatabase, $FollowedOwnersTable, FollowedOwner>,
      ),
      FollowedOwner,
      PrefetchHooks Function()
    >;
typedef $$FeedSnapshotsTableCreateCompanionBuilder =
    FeedSnapshotsCompanion Function({
      required String cacheKey,
      required String payloadJson,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$FeedSnapshotsTableUpdateCompanionBuilder =
    FeedSnapshotsCompanion Function({
      Value<String> cacheKey,
      Value<String> payloadJson,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$FeedSnapshotsTableFilterComposer
    extends Composer<_$AppDatabase, $FeedSnapshotsTable> {
  $$FeedSnapshotsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get cacheKey => $composableBuilder(
    column: $table.cacheKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FeedSnapshotsTableOrderingComposer
    extends Composer<_$AppDatabase, $FeedSnapshotsTable> {
  $$FeedSnapshotsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get cacheKey => $composableBuilder(
    column: $table.cacheKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FeedSnapshotsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FeedSnapshotsTable> {
  $$FeedSnapshotsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get cacheKey =>
      $composableBuilder(column: $table.cacheKey, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$FeedSnapshotsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FeedSnapshotsTable,
          FeedSnapshot,
          $$FeedSnapshotsTableFilterComposer,
          $$FeedSnapshotsTableOrderingComposer,
          $$FeedSnapshotsTableAnnotationComposer,
          $$FeedSnapshotsTableCreateCompanionBuilder,
          $$FeedSnapshotsTableUpdateCompanionBuilder,
          (
            FeedSnapshot,
            BaseReferences<_$AppDatabase, $FeedSnapshotsTable, FeedSnapshot>,
          ),
          FeedSnapshot,
          PrefetchHooks Function()
        > {
  $$FeedSnapshotsTableTableManager(_$AppDatabase db, $FeedSnapshotsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FeedSnapshotsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FeedSnapshotsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FeedSnapshotsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> cacheKey = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FeedSnapshotsCompanion(
                cacheKey: cacheKey,
                payloadJson: payloadJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String cacheKey,
                required String payloadJson,
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FeedSnapshotsCompanion.insert(
                cacheKey: cacheKey,
                payloadJson: payloadJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FeedSnapshotsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FeedSnapshotsTable,
      FeedSnapshot,
      $$FeedSnapshotsTableFilterComposer,
      $$FeedSnapshotsTableOrderingComposer,
      $$FeedSnapshotsTableAnnotationComposer,
      $$FeedSnapshotsTableCreateCompanionBuilder,
      $$FeedSnapshotsTableUpdateCompanionBuilder,
      (
        FeedSnapshot,
        BaseReferences<_$AppDatabase, $FeedSnapshotsTable, FeedSnapshot>,
      ),
      FeedSnapshot,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ReposCacheTableTableManager get reposCache =>
      $$ReposCacheTableTableManager(_db, _db.reposCache);
  $$ReadmeOfflineTableTableManager get readmeOffline =>
      $$ReadmeOfflineTableTableManager(_db, _db.readmeOffline);
  $$UserCollectionsTableTableManager get userCollections =>
      $$UserCollectionsTableTableManager(_db, _db.userCollections);
  $$CollectionItemsTableTableManager get collectionItems =>
      $$CollectionItemsTableTableManager(_db, _db.collectionItems);
  $$RepoNotesTableTableManager get repoNotes =>
      $$RepoNotesTableTableManager(_db, _db.repoNotes);
  $$CustomChannelsTableTableManager get customChannels =>
      $$CustomChannelsTableTableManager(_db, _db.customChannels);
  $$WatchedReleasesTableTableManager get watchedReleases =>
      $$WatchedReleasesTableTableManager(_db, _db.watchedReleases);
  $$ActivityEventsTableTableManager get activityEvents =>
      $$ActivityEventsTableTableManager(_db, _db.activityEvents);
  $$StarredReposTableTableManager get starredRepos =>
      $$StarredReposTableTableManager(_db, _db.starredRepos);
  $$FollowedOwnersTableTableManager get followedOwners =>
      $$FollowedOwnersTableTableManager(_db, _db.followedOwners);
  $$FeedSnapshotsTableTableManager get feedSnapshots =>
      $$FeedSnapshotsTableTableManager(_db, _db.feedSnapshots);
}

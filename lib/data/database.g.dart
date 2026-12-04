// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class KbUserFts extends Table
    with TableInfo<KbUserFts, KbUserFt>, VirtualTableInfo<KbUserFts, KbUserFt> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  KbUserFts(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: '',
  );
  static const VerificationMeta _headingMeta = const VerificationMeta(
    'heading',
  );
  late final GeneratedColumn<String> heading = GeneratedColumn<String>(
    'heading',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: '',
  );
  static const VerificationMeta _text$Meta = const VerificationMeta('text\$');
  late final GeneratedColumn<String> text$ = GeneratedColumn<String>(
    'text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: '',
  );
  static const VerificationMeta _synonymsMeta = const VerificationMeta(
    'synonyms',
  );
  late final GeneratedColumn<String> synonyms = GeneratedColumn<String>(
    'synonyms',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [title, heading, text$, synonyms];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'kb_user_fts';
  @override
  VerificationContext validateIntegrity(
    Insertable<KbUserFt> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('heading')) {
      context.handle(
        _headingMeta,
        heading.isAcceptableOrUnknown(data['heading']!, _headingMeta),
      );
    } else if (isInserting) {
      context.missing(_headingMeta);
    }
    if (data.containsKey('text')) {
      context.handle(
        _text$Meta,
        text$.isAcceptableOrUnknown(data['text']!, _text$Meta),
      );
    } else if (isInserting) {
      context.missing(_text$Meta);
    }
    if (data.containsKey('synonyms')) {
      context.handle(
        _synonymsMeta,
        synonyms.isAcceptableOrUnknown(data['synonyms']!, _synonymsMeta),
      );
    } else if (isInserting) {
      context.missing(_synonymsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => const {};
  @override
  KbUserFt map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KbUserFt(
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      heading: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}heading'],
      )!,
      text$: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text'],
      )!,
      synonyms: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}synonyms'],
      )!,
    );
  }

  @override
  KbUserFts createAlias(String alias) {
    return KbUserFts(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
  @override
  String get moduleAndArgs =>
      'fts5(title, heading, text, synonyms, tokenize = \'unicode61 remove_diacritics 2\')';
}

class KbUserFt extends DataClass implements Insertable<KbUserFt> {
  final String title;
  final String heading;
  final String text$;
  final String synonyms;
  const KbUserFt({
    required this.title,
    required this.heading,
    required this.text$,
    required this.synonyms,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['title'] = Variable<String>(title);
    map['heading'] = Variable<String>(heading);
    map['text'] = Variable<String>(text$);
    map['synonyms'] = Variable<String>(synonyms);
    return map;
  }

  KbUserFtsCompanion toCompanion(bool nullToAbsent) {
    return KbUserFtsCompanion(
      title: Value(title),
      heading: Value(heading),
      text$: Value(text$),
      synonyms: Value(synonyms),
    );
  }

  factory KbUserFt.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KbUserFt(
      title: serializer.fromJson<String>(json['title']),
      heading: serializer.fromJson<String>(json['heading']),
      text$: serializer.fromJson<String>(json['text']),
      synonyms: serializer.fromJson<String>(json['synonyms']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'title': serializer.toJson<String>(title),
      'heading': serializer.toJson<String>(heading),
      'text': serializer.toJson<String>(text$),
      'synonyms': serializer.toJson<String>(synonyms),
    };
  }

  KbUserFt copyWith({
    String? title,
    String? heading,
    String? text$,
    String? synonyms,
  }) => KbUserFt(
    title: title ?? this.title,
    heading: heading ?? this.heading,
    text$: text$ ?? this.text$,
    synonyms: synonyms ?? this.synonyms,
  );
  KbUserFt copyWithCompanion(KbUserFtsCompanion data) {
    return KbUserFt(
      title: data.title.present ? data.title.value : this.title,
      heading: data.heading.present ? data.heading.value : this.heading,
      text$: data.text$.present ? data.text$.value : this.text$,
      synonyms: data.synonyms.present ? data.synonyms.value : this.synonyms,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KbUserFt(')
          ..write('title: $title, ')
          ..write('heading: $heading, ')
          ..write('text\$: ${text$}, ')
          ..write('synonyms: $synonyms')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(title, heading, text$, synonyms);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KbUserFt &&
          other.title == this.title &&
          other.heading == this.heading &&
          other.text$ == this.text$ &&
          other.synonyms == this.synonyms);
}

class KbUserFtsCompanion extends UpdateCompanion<KbUserFt> {
  final Value<String> title;
  final Value<String> heading;
  final Value<String> text$;
  final Value<String> synonyms;
  final Value<int> rowid;
  const KbUserFtsCompanion({
    this.title = const Value.absent(),
    this.heading = const Value.absent(),
    this.text$ = const Value.absent(),
    this.synonyms = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KbUserFtsCompanion.insert({
    required String title,
    required String heading,
    required String text$,
    required String synonyms,
    this.rowid = const Value.absent(),
  }) : title = Value(title),
       heading = Value(heading),
       text$ = Value(text$),
       synonyms = Value(synonyms);
  static Insertable<KbUserFt> custom({
    Expression<String>? title,
    Expression<String>? heading,
    Expression<String>? text$,
    Expression<String>? synonyms,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (title != null) 'title': title,
      if (heading != null) 'heading': heading,
      if (text$ != null) 'text': text$,
      if (synonyms != null) 'synonyms': synonyms,
      if (rowid != null) 'rowid': rowid,
    });
  }

  KbUserFtsCompanion copyWith({
    Value<String>? title,
    Value<String>? heading,
    Value<String>? text$,
    Value<String>? synonyms,
    Value<int>? rowid,
  }) {
    return KbUserFtsCompanion(
      title: title ?? this.title,
      heading: heading ?? this.heading,
      text$: text$ ?? this.text$,
      synonyms: synonyms ?? this.synonyms,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (heading.present) {
      map['heading'] = Variable<String>(heading.value);
    }
    if (text$.present) {
      map['text'] = Variable<String>(text$.value);
    }
    if (synonyms.present) {
      map['synonyms'] = Variable<String>(synonyms.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KbUserFtsCompanion(')
          ..write('title: $title, ')
          ..write('heading: $heading, ')
          ..write('text\$: ${text$}, ')
          ..write('synonyms: $synonyms, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FarmsTable extends Farms with TableInfo<$FarmsTable, Farm> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FarmsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _farmIdMeta = const VerificationMeta('farmId');
  @override
  late final GeneratedColumn<String> farmId = GeneratedColumn<String>(
    'farm_id',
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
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
  static const VerificationMeta _adm4CodeMeta = const VerificationMeta(
    'adm4Code',
  );
  @override
  late final GeneratedColumn<String> adm4Code = GeneratedColumn<String>(
    'adm4_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _latMeta = const VerificationMeta('lat');
  @override
  late final GeneratedColumn<double> lat = GeneratedColumn<double>(
    'lat',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lonMeta = const VerificationMeta('lon');
  @override
  late final GeneratedColumn<double> lon = GeneratedColumn<double>(
    'lon',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _eggPriceRpMeta = const VerificationMeta(
    'eggPriceRp',
  );
  @override
  late final GeneratedColumn<int> eggPriceRp = GeneratedColumn<int>(
    'egg_price_rp',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reminderMinuteMeta = const VerificationMeta(
    'reminderMinute',
  );
  @override
  late final GeneratedColumn<int> reminderMinute = GeneratedColumn<int>(
    'reminder_minute',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NULL CHECK (reminder_minute BETWEEN 0 AND 1439)',
  );
  static const VerificationMeta _feedPriceRpMeta = const VerificationMeta(
    'feedPriceRp',
  );
  @override
  late final GeneratedColumn<int> feedPriceRp = GeneratedColumn<int>(
    'feed_price_rp',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NULL CHECK (feed_price_rp > 0)',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    farmId,
    createdAt,
    updatedAt,
    deletedAt,
    name,
    adm4Code,
    lat,
    lon,
    eggPriceRp,
    reminderMinute,
    feedPriceRp,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'farm';
  @override
  VerificationContext validateIntegrity(
    Insertable<Farm> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('farm_id')) {
      context.handle(
        _farmIdMeta,
        farmId.isAcceptableOrUnknown(data['farm_id']!, _farmIdMeta),
      );
    } else if (isInserting) {
      context.missing(_farmIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('adm4_code')) {
      context.handle(
        _adm4CodeMeta,
        adm4Code.isAcceptableOrUnknown(data['adm4_code']!, _adm4CodeMeta),
      );
    }
    if (data.containsKey('lat')) {
      context.handle(
        _latMeta,
        lat.isAcceptableOrUnknown(data['lat']!, _latMeta),
      );
    }
    if (data.containsKey('lon')) {
      context.handle(
        _lonMeta,
        lon.isAcceptableOrUnknown(data['lon']!, _lonMeta),
      );
    }
    if (data.containsKey('egg_price_rp')) {
      context.handle(
        _eggPriceRpMeta,
        eggPriceRp.isAcceptableOrUnknown(
          data['egg_price_rp']!,
          _eggPriceRpMeta,
        ),
      );
    }
    if (data.containsKey('reminder_minute')) {
      context.handle(
        _reminderMinuteMeta,
        reminderMinute.isAcceptableOrUnknown(
          data['reminder_minute']!,
          _reminderMinuteMeta,
        ),
      );
    }
    if (data.containsKey('feed_price_rp')) {
      context.handle(
        _feedPriceRpMeta,
        feedPriceRp.isAcceptableOrUnknown(
          data['feed_price_rp']!,
          _feedPriceRpMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Farm map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Farm(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      farmId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}farm_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      adm4Code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}adm4_code'],
      ),
      lat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lat'],
      ),
      lon: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lon'],
      ),
      eggPriceRp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}egg_price_rp'],
      ),
      reminderMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_minute'],
      ),
      feedPriceRp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}feed_price_rp'],
      ),
    );
  }

  @override
  $FarmsTable createAlias(String alias) {
    return $FarmsTable(attachedDatabase, alias);
  }
}

class Farm extends DataClass implements Insertable<Farm> {
  final String id;
  final String farmId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String name;
  final String? adm4Code;
  final double? lat;
  final double? lon;
  final int? eggPriceRp;
  final int? reminderMinute;
  final int? feedPriceRp;
  const Farm({
    required this.id,
    required this.farmId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.name,
    this.adm4Code,
    this.lat,
    this.lon,
    this.eggPriceRp,
    this.reminderMinute,
    this.feedPriceRp,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['farm_id'] = Variable<String>(farmId);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || adm4Code != null) {
      map['adm4_code'] = Variable<String>(adm4Code);
    }
    if (!nullToAbsent || lat != null) {
      map['lat'] = Variable<double>(lat);
    }
    if (!nullToAbsent || lon != null) {
      map['lon'] = Variable<double>(lon);
    }
    if (!nullToAbsent || eggPriceRp != null) {
      map['egg_price_rp'] = Variable<int>(eggPriceRp);
    }
    if (!nullToAbsent || reminderMinute != null) {
      map['reminder_minute'] = Variable<int>(reminderMinute);
    }
    if (!nullToAbsent || feedPriceRp != null) {
      map['feed_price_rp'] = Variable<int>(feedPriceRp);
    }
    return map;
  }

  FarmsCompanion toCompanion(bool nullToAbsent) {
    return FarmsCompanion(
      id: Value(id),
      farmId: Value(farmId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      name: Value(name),
      adm4Code: adm4Code == null && nullToAbsent
          ? const Value.absent()
          : Value(adm4Code),
      lat: lat == null && nullToAbsent ? const Value.absent() : Value(lat),
      lon: lon == null && nullToAbsent ? const Value.absent() : Value(lon),
      eggPriceRp: eggPriceRp == null && nullToAbsent
          ? const Value.absent()
          : Value(eggPriceRp),
      reminderMinute: reminderMinute == null && nullToAbsent
          ? const Value.absent()
          : Value(reminderMinute),
      feedPriceRp: feedPriceRp == null && nullToAbsent
          ? const Value.absent()
          : Value(feedPriceRp),
    );
  }

  factory Farm.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Farm(
      id: serializer.fromJson<String>(json['id']),
      farmId: serializer.fromJson<String>(json['farmId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      name: serializer.fromJson<String>(json['name']),
      adm4Code: serializer.fromJson<String?>(json['adm4Code']),
      lat: serializer.fromJson<double?>(json['lat']),
      lon: serializer.fromJson<double?>(json['lon']),
      eggPriceRp: serializer.fromJson<int?>(json['eggPriceRp']),
      reminderMinute: serializer.fromJson<int?>(json['reminderMinute']),
      feedPriceRp: serializer.fromJson<int?>(json['feedPriceRp']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'farmId': serializer.toJson<String>(farmId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'name': serializer.toJson<String>(name),
      'adm4Code': serializer.toJson<String?>(adm4Code),
      'lat': serializer.toJson<double?>(lat),
      'lon': serializer.toJson<double?>(lon),
      'eggPriceRp': serializer.toJson<int?>(eggPriceRp),
      'reminderMinute': serializer.toJson<int?>(reminderMinute),
      'feedPriceRp': serializer.toJson<int?>(feedPriceRp),
    };
  }

  Farm copyWith({
    String? id,
    String? farmId,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? name,
    Value<String?> adm4Code = const Value.absent(),
    Value<double?> lat = const Value.absent(),
    Value<double?> lon = const Value.absent(),
    Value<int?> eggPriceRp = const Value.absent(),
    Value<int?> reminderMinute = const Value.absent(),
    Value<int?> feedPriceRp = const Value.absent(),
  }) => Farm(
    id: id ?? this.id,
    farmId: farmId ?? this.farmId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    name: name ?? this.name,
    adm4Code: adm4Code.present ? adm4Code.value : this.adm4Code,
    lat: lat.present ? lat.value : this.lat,
    lon: lon.present ? lon.value : this.lon,
    eggPriceRp: eggPriceRp.present ? eggPriceRp.value : this.eggPriceRp,
    reminderMinute: reminderMinute.present
        ? reminderMinute.value
        : this.reminderMinute,
    feedPriceRp: feedPriceRp.present ? feedPriceRp.value : this.feedPriceRp,
  );
  Farm copyWithCompanion(FarmsCompanion data) {
    return Farm(
      id: data.id.present ? data.id.value : this.id,
      farmId: data.farmId.present ? data.farmId.value : this.farmId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      name: data.name.present ? data.name.value : this.name,
      adm4Code: data.adm4Code.present ? data.adm4Code.value : this.adm4Code,
      lat: data.lat.present ? data.lat.value : this.lat,
      lon: data.lon.present ? data.lon.value : this.lon,
      eggPriceRp: data.eggPriceRp.present
          ? data.eggPriceRp.value
          : this.eggPriceRp,
      reminderMinute: data.reminderMinute.present
          ? data.reminderMinute.value
          : this.reminderMinute,
      feedPriceRp: data.feedPriceRp.present
          ? data.feedPriceRp.value
          : this.feedPriceRp,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Farm(')
          ..write('id: $id, ')
          ..write('farmId: $farmId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('name: $name, ')
          ..write('adm4Code: $adm4Code, ')
          ..write('lat: $lat, ')
          ..write('lon: $lon, ')
          ..write('eggPriceRp: $eggPriceRp, ')
          ..write('reminderMinute: $reminderMinute, ')
          ..write('feedPriceRp: $feedPriceRp')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    farmId,
    createdAt,
    updatedAt,
    deletedAt,
    name,
    adm4Code,
    lat,
    lon,
    eggPriceRp,
    reminderMinute,
    feedPriceRp,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Farm &&
          other.id == this.id &&
          other.farmId == this.farmId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.name == this.name &&
          other.adm4Code == this.adm4Code &&
          other.lat == this.lat &&
          other.lon == this.lon &&
          other.eggPriceRp == this.eggPriceRp &&
          other.reminderMinute == this.reminderMinute &&
          other.feedPriceRp == this.feedPriceRp);
}

class FarmsCompanion extends UpdateCompanion<Farm> {
  final Value<String> id;
  final Value<String> farmId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> name;
  final Value<String?> adm4Code;
  final Value<double?> lat;
  final Value<double?> lon;
  final Value<int?> eggPriceRp;
  final Value<int?> reminderMinute;
  final Value<int?> feedPriceRp;
  final Value<int> rowid;
  const FarmsCompanion({
    this.id = const Value.absent(),
    this.farmId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.name = const Value.absent(),
    this.adm4Code = const Value.absent(),
    this.lat = const Value.absent(),
    this.lon = const Value.absent(),
    this.eggPriceRp = const Value.absent(),
    this.reminderMinute = const Value.absent(),
    this.feedPriceRp = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FarmsCompanion.insert({
    required String id,
    required String farmId,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    required String name,
    this.adm4Code = const Value.absent(),
    this.lat = const Value.absent(),
    this.lon = const Value.absent(),
    this.eggPriceRp = const Value.absent(),
    this.reminderMinute = const Value.absent(),
    this.feedPriceRp = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       farmId = Value(farmId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       name = Value(name);
  static Insertable<Farm> custom({
    Expression<String>? id,
    Expression<String>? farmId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? name,
    Expression<String>? adm4Code,
    Expression<double>? lat,
    Expression<double>? lon,
    Expression<int>? eggPriceRp,
    Expression<int>? reminderMinute,
    Expression<int>? feedPriceRp,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (farmId != null) 'farm_id': farmId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (name != null) 'name': name,
      if (adm4Code != null) 'adm4_code': adm4Code,
      if (lat != null) 'lat': lat,
      if (lon != null) 'lon': lon,
      if (eggPriceRp != null) 'egg_price_rp': eggPriceRp,
      if (reminderMinute != null) 'reminder_minute': reminderMinute,
      if (feedPriceRp != null) 'feed_price_rp': feedPriceRp,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FarmsCompanion copyWith({
    Value<String>? id,
    Value<String>? farmId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? name,
    Value<String?>? adm4Code,
    Value<double?>? lat,
    Value<double?>? lon,
    Value<int?>? eggPriceRp,
    Value<int?>? reminderMinute,
    Value<int?>? feedPriceRp,
    Value<int>? rowid,
  }) {
    return FarmsCompanion(
      id: id ?? this.id,
      farmId: farmId ?? this.farmId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      name: name ?? this.name,
      adm4Code: adm4Code ?? this.adm4Code,
      lat: lat ?? this.lat,
      lon: lon ?? this.lon,
      eggPriceRp: eggPriceRp ?? this.eggPriceRp,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      feedPriceRp: feedPriceRp ?? this.feedPriceRp,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (farmId.present) {
      map['farm_id'] = Variable<String>(farmId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (adm4Code.present) {
      map['adm4_code'] = Variable<String>(adm4Code.value);
    }
    if (lat.present) {
      map['lat'] = Variable<double>(lat.value);
    }
    if (lon.present) {
      map['lon'] = Variable<double>(lon.value);
    }
    if (eggPriceRp.present) {
      map['egg_price_rp'] = Variable<int>(eggPriceRp.value);
    }
    if (reminderMinute.present) {
      map['reminder_minute'] = Variable<int>(reminderMinute.value);
    }
    if (feedPriceRp.present) {
      map['feed_price_rp'] = Variable<int>(feedPriceRp.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FarmsCompanion(')
          ..write('id: $id, ')
          ..write('farmId: $farmId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('name: $name, ')
          ..write('adm4Code: $adm4Code, ')
          ..write('lat: $lat, ')
          ..write('lon: $lon, ')
          ..write('eggPriceRp: $eggPriceRp, ')
          ..write('reminderMinute: $reminderMinute, ')
          ..write('feedPriceRp: $feedPriceRp, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $KbUserSourcesTable extends KbUserSources
    with TableInfo<$KbUserSourcesTable, KbUserSource> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KbUserSourcesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _farmIdMeta = const VerificationMeta('farmId');
  @override
  late final GeneratedColumn<String> farmId = GeneratedColumn<String>(
    'farm_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES farm (id)',
    ),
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _publisherMeta = const VerificationMeta(
    'publisher',
  );
  @override
  late final GeneratedColumn<String> publisher = GeneratedColumn<String>(
    'publisher',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  @override
  late final GeneratedColumn<String> year = GeneratedColumn<String>(
    'year',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<KbOrigin, String> origin =
      GeneratedColumn<String>(
        'origin',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<KbOrigin>($KbUserSourcesTable.$converterorigin);
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    farmId,
    createdAt,
    updatedAt,
    deletedAt,
    title,
    publisher,
    year,
    origin,
    enabled,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'kb_user_source';
  @override
  VerificationContext validateIntegrity(
    Insertable<KbUserSource> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('farm_id')) {
      context.handle(
        _farmIdMeta,
        farmId.isAcceptableOrUnknown(data['farm_id']!, _farmIdMeta),
      );
    } else if (isInserting) {
      context.missing(_farmIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('publisher')) {
      context.handle(
        _publisherMeta,
        publisher.isAcceptableOrUnknown(data['publisher']!, _publisherMeta),
      );
    }
    if (data.containsKey('year')) {
      context.handle(
        _yearMeta,
        year.isAcceptableOrUnknown(data['year']!, _yearMeta),
      );
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  KbUserSource map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KbUserSource(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      farmId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}farm_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      publisher: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}publisher'],
      ),
      year: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}year'],
      ),
      origin: $KbUserSourcesTable.$converterorigin.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}origin'],
        )!,
      ),
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
    );
  }

  @override
  $KbUserSourcesTable createAlias(String alias) {
    return $KbUserSourcesTable(attachedDatabase, alias);
  }

  static TypeConverter<KbOrigin, String> $converterorigin =
      const CodedConverter(KbOrigin.values);
}

class KbUserSource extends DataClass implements Insertable<KbUserSource> {
  final String id;
  final String farmId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String title;
  final String? publisher;
  final String? year;
  final KbOrigin origin;
  final bool enabled;
  const KbUserSource({
    required this.id,
    required this.farmId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.title,
    this.publisher,
    this.year,
    required this.origin,
    required this.enabled,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['farm_id'] = Variable<String>(farmId);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || publisher != null) {
      map['publisher'] = Variable<String>(publisher);
    }
    if (!nullToAbsent || year != null) {
      map['year'] = Variable<String>(year);
    }
    {
      map['origin'] = Variable<String>(
        $KbUserSourcesTable.$converterorigin.toSql(origin),
      );
    }
    map['enabled'] = Variable<bool>(enabled);
    return map;
  }

  KbUserSourcesCompanion toCompanion(bool nullToAbsent) {
    return KbUserSourcesCompanion(
      id: Value(id),
      farmId: Value(farmId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      title: Value(title),
      publisher: publisher == null && nullToAbsent
          ? const Value.absent()
          : Value(publisher),
      year: year == null && nullToAbsent ? const Value.absent() : Value(year),
      origin: Value(origin),
      enabled: Value(enabled),
    );
  }

  factory KbUserSource.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KbUserSource(
      id: serializer.fromJson<String>(json['id']),
      farmId: serializer.fromJson<String>(json['farmId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      title: serializer.fromJson<String>(json['title']),
      publisher: serializer.fromJson<String?>(json['publisher']),
      year: serializer.fromJson<String?>(json['year']),
      origin: serializer.fromJson<KbOrigin>(json['origin']),
      enabled: serializer.fromJson<bool>(json['enabled']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'farmId': serializer.toJson<String>(farmId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'title': serializer.toJson<String>(title),
      'publisher': serializer.toJson<String?>(publisher),
      'year': serializer.toJson<String?>(year),
      'origin': serializer.toJson<KbOrigin>(origin),
      'enabled': serializer.toJson<bool>(enabled),
    };
  }

  KbUserSource copyWith({
    String? id,
    String? farmId,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? title,
    Value<String?> publisher = const Value.absent(),
    Value<String?> year = const Value.absent(),
    KbOrigin? origin,
    bool? enabled,
  }) => KbUserSource(
    id: id ?? this.id,
    farmId: farmId ?? this.farmId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    title: title ?? this.title,
    publisher: publisher.present ? publisher.value : this.publisher,
    year: year.present ? year.value : this.year,
    origin: origin ?? this.origin,
    enabled: enabled ?? this.enabled,
  );
  KbUserSource copyWithCompanion(KbUserSourcesCompanion data) {
    return KbUserSource(
      id: data.id.present ? data.id.value : this.id,
      farmId: data.farmId.present ? data.farmId.value : this.farmId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      title: data.title.present ? data.title.value : this.title,
      publisher: data.publisher.present ? data.publisher.value : this.publisher,
      year: data.year.present ? data.year.value : this.year,
      origin: data.origin.present ? data.origin.value : this.origin,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KbUserSource(')
          ..write('id: $id, ')
          ..write('farmId: $farmId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('title: $title, ')
          ..write('publisher: $publisher, ')
          ..write('year: $year, ')
          ..write('origin: $origin, ')
          ..write('enabled: $enabled')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    farmId,
    createdAt,
    updatedAt,
    deletedAt,
    title,
    publisher,
    year,
    origin,
    enabled,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KbUserSource &&
          other.id == this.id &&
          other.farmId == this.farmId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.title == this.title &&
          other.publisher == this.publisher &&
          other.year == this.year &&
          other.origin == this.origin &&
          other.enabled == this.enabled);
}

class KbUserSourcesCompanion extends UpdateCompanion<KbUserSource> {
  final Value<String> id;
  final Value<String> farmId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> title;
  final Value<String?> publisher;
  final Value<String?> year;
  final Value<KbOrigin> origin;
  final Value<bool> enabled;
  final Value<int> rowid;
  const KbUserSourcesCompanion({
    this.id = const Value.absent(),
    this.farmId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.title = const Value.absent(),
    this.publisher = const Value.absent(),
    this.year = const Value.absent(),
    this.origin = const Value.absent(),
    this.enabled = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KbUserSourcesCompanion.insert({
    required String id,
    required String farmId,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    required String title,
    this.publisher = const Value.absent(),
    this.year = const Value.absent(),
    required KbOrigin origin,
    this.enabled = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       farmId = Value(farmId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       title = Value(title),
       origin = Value(origin);
  static Insertable<KbUserSource> custom({
    Expression<String>? id,
    Expression<String>? farmId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? title,
    Expression<String>? publisher,
    Expression<String>? year,
    Expression<String>? origin,
    Expression<bool>? enabled,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (farmId != null) 'farm_id': farmId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (title != null) 'title': title,
      if (publisher != null) 'publisher': publisher,
      if (year != null) 'year': year,
      if (origin != null) 'origin': origin,
      if (enabled != null) 'enabled': enabled,
      if (rowid != null) 'rowid': rowid,
    });
  }

  KbUserSourcesCompanion copyWith({
    Value<String>? id,
    Value<String>? farmId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? title,
    Value<String?>? publisher,
    Value<String?>? year,
    Value<KbOrigin>? origin,
    Value<bool>? enabled,
    Value<int>? rowid,
  }) {
    return KbUserSourcesCompanion(
      id: id ?? this.id,
      farmId: farmId ?? this.farmId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      title: title ?? this.title,
      publisher: publisher ?? this.publisher,
      year: year ?? this.year,
      origin: origin ?? this.origin,
      enabled: enabled ?? this.enabled,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (farmId.present) {
      map['farm_id'] = Variable<String>(farmId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (publisher.present) {
      map['publisher'] = Variable<String>(publisher.value);
    }
    if (year.present) {
      map['year'] = Variable<String>(year.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(
        $KbUserSourcesTable.$converterorigin.toSql(origin.value),
      );
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KbUserSourcesCompanion(')
          ..write('id: $id, ')
          ..write('farmId: $farmId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('title: $title, ')
          ..write('publisher: $publisher, ')
          ..write('year: $year, ')
          ..write('origin: $origin, ')
          ..write('enabled: $enabled, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $KbUserChunksTable extends KbUserChunks
    with TableInfo<$KbUserChunksTable, KbUserChunk> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KbUserChunksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _farmIdMeta = const VerificationMeta('farmId');
  @override
  late final GeneratedColumn<String> farmId = GeneratedColumn<String>(
    'farm_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES farm (id)',
    ),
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ridMeta = const VerificationMeta('rid');
  @override
  late final GeneratedColumn<int> rid = GeneratedColumn<int>(
    'rid',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES kb_user_source (id)',
    ),
  );
  static const VerificationMeta _ordinalMeta = const VerificationMeta(
    'ordinal',
  );
  @override
  late final GeneratedColumn<int> ordinal = GeneratedColumn<int>(
    'ordinal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _headingMeta = const VerificationMeta(
    'heading',
  );
  @override
  late final GeneratedColumn<String> heading = GeneratedColumn<String>(
    'heading',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _topicsMeta = const VerificationMeta('topics');
  @override
  late final GeneratedColumn<String> topics = GeneratedColumn<String>(
    'topics',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _synonymsMeta = const VerificationMeta(
    'synonyms',
  );
  @override
  late final GeneratedColumn<String> synonyms = GeneratedColumn<String>(
    'synonyms',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hashMeta = const VerificationMeta('hash');
  @override
  late final GeneratedColumn<String> hash = GeneratedColumn<String>(
    'hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _embeddingMeta = const VerificationMeta(
    'embedding',
  );
  @override
  late final GeneratedColumn<Uint8List> embedding = GeneratedColumn<Uint8List>(
    'embedding',
    aliasedName,
    true,
    type: DriftSqlType.blob,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _embedModelMeta = const VerificationMeta(
    'embedModel',
  );
  @override
  late final GeneratedColumn<String> embedModel = GeneratedColumn<String>(
    'embed_model',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _excludedFromAnswersMeta =
      const VerificationMeta('excludedFromAnswers');
  @override
  late final GeneratedColumn<bool> excludedFromAnswers = GeneratedColumn<bool>(
    'excluded_from_answers',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("excluded_from_answers" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    farmId,
    createdAt,
    updatedAt,
    deletedAt,
    rid,
    sourceId,
    ordinal,
    title,
    heading,
    body,
    topics,
    synonyms,
    hash,
    embedding,
    embedModel,
    excludedFromAnswers,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'kb_user_chunk';
  @override
  VerificationContext validateIntegrity(
    Insertable<KbUserChunk> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('farm_id')) {
      context.handle(
        _farmIdMeta,
        farmId.isAcceptableOrUnknown(data['farm_id']!, _farmIdMeta),
      );
    } else if (isInserting) {
      context.missing(_farmIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('rid')) {
      context.handle(
        _ridMeta,
        rid.isAcceptableOrUnknown(data['rid']!, _ridMeta),
      );
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('ordinal')) {
      context.handle(
        _ordinalMeta,
        ordinal.isAcceptableOrUnknown(data['ordinal']!, _ordinalMeta),
      );
    } else if (isInserting) {
      context.missing(_ordinalMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('heading')) {
      context.handle(
        _headingMeta,
        heading.isAcceptableOrUnknown(data['heading']!, _headingMeta),
      );
    } else if (isInserting) {
      context.missing(_headingMeta);
    }
    if (data.containsKey('text')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['text']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('topics')) {
      context.handle(
        _topicsMeta,
        topics.isAcceptableOrUnknown(data['topics']!, _topicsMeta),
      );
    } else if (isInserting) {
      context.missing(_topicsMeta);
    }
    if (data.containsKey('synonyms')) {
      context.handle(
        _synonymsMeta,
        synonyms.isAcceptableOrUnknown(data['synonyms']!, _synonymsMeta),
      );
    } else if (isInserting) {
      context.missing(_synonymsMeta);
    }
    if (data.containsKey('hash')) {
      context.handle(
        _hashMeta,
        hash.isAcceptableOrUnknown(data['hash']!, _hashMeta),
      );
    } else if (isInserting) {
      context.missing(_hashMeta);
    }
    if (data.containsKey('embedding')) {
      context.handle(
        _embeddingMeta,
        embedding.isAcceptableOrUnknown(data['embedding']!, _embeddingMeta),
      );
    }
    if (data.containsKey('embed_model')) {
      context.handle(
        _embedModelMeta,
        embedModel.isAcceptableOrUnknown(data['embed_model']!, _embedModelMeta),
      );
    }
    if (data.containsKey('excluded_from_answers')) {
      context.handle(
        _excludedFromAnswersMeta,
        excludedFromAnswers.isAcceptableOrUnknown(
          data['excluded_from_answers']!,
          _excludedFromAnswersMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_excludedFromAnswersMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {rid};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {id},
  ];
  @override
  KbUserChunk map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KbUserChunk(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      farmId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}farm_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      rid: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rid'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      ordinal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ordinal'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      heading: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}heading'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text'],
      )!,
      topics: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}topics'],
      )!,
      synonyms: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}synonyms'],
      )!,
      hash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hash'],
      )!,
      embedding: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}embedding'],
      ),
      embedModel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}embed_model'],
      ),
      excludedFromAnswers: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}excluded_from_answers'],
      )!,
    );
  }

  @override
  $KbUserChunksTable createAlias(String alias) {
    return $KbUserChunksTable(attachedDatabase, alias);
  }
}

class KbUserChunk extends DataClass implements Insertable<KbUserChunk> {
  final String id;
  final String farmId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  /// The row id of its entry in kb_user_fts, as kb_chunk.rid in the shipped
  /// base. Given by SQLite and kept through VACUUM and restore.
  final int rid;
  final String sourceId;
  final int ordinal;
  final String title;
  final String heading;
  final String body;
  final String topics;
  final String synonyms;
  final String hash;
  final Uint8List? embedding;
  final String? embedModel;
  final bool excludedFromAnswers;
  const KbUserChunk({
    required this.id,
    required this.farmId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.rid,
    required this.sourceId,
    required this.ordinal,
    required this.title,
    required this.heading,
    required this.body,
    required this.topics,
    required this.synonyms,
    required this.hash,
    this.embedding,
    this.embedModel,
    required this.excludedFromAnswers,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['farm_id'] = Variable<String>(farmId);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['rid'] = Variable<int>(rid);
    map['source_id'] = Variable<String>(sourceId);
    map['ordinal'] = Variable<int>(ordinal);
    map['title'] = Variable<String>(title);
    map['heading'] = Variable<String>(heading);
    map['text'] = Variable<String>(body);
    map['topics'] = Variable<String>(topics);
    map['synonyms'] = Variable<String>(synonyms);
    map['hash'] = Variable<String>(hash);
    if (!nullToAbsent || embedding != null) {
      map['embedding'] = Variable<Uint8List>(embedding);
    }
    if (!nullToAbsent || embedModel != null) {
      map['embed_model'] = Variable<String>(embedModel);
    }
    map['excluded_from_answers'] = Variable<bool>(excludedFromAnswers);
    return map;
  }

  KbUserChunksCompanion toCompanion(bool nullToAbsent) {
    return KbUserChunksCompanion(
      id: Value(id),
      farmId: Value(farmId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      rid: Value(rid),
      sourceId: Value(sourceId),
      ordinal: Value(ordinal),
      title: Value(title),
      heading: Value(heading),
      body: Value(body),
      topics: Value(topics),
      synonyms: Value(synonyms),
      hash: Value(hash),
      embedding: embedding == null && nullToAbsent
          ? const Value.absent()
          : Value(embedding),
      embedModel: embedModel == null && nullToAbsent
          ? const Value.absent()
          : Value(embedModel),
      excludedFromAnswers: Value(excludedFromAnswers),
    );
  }

  factory KbUserChunk.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KbUserChunk(
      id: serializer.fromJson<String>(json['id']),
      farmId: serializer.fromJson<String>(json['farmId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      rid: serializer.fromJson<int>(json['rid']),
      sourceId: serializer.fromJson<String>(json['sourceId']),
      ordinal: serializer.fromJson<int>(json['ordinal']),
      title: serializer.fromJson<String>(json['title']),
      heading: serializer.fromJson<String>(json['heading']),
      body: serializer.fromJson<String>(json['body']),
      topics: serializer.fromJson<String>(json['topics']),
      synonyms: serializer.fromJson<String>(json['synonyms']),
      hash: serializer.fromJson<String>(json['hash']),
      embedding: serializer.fromJson<Uint8List?>(json['embedding']),
      embedModel: serializer.fromJson<String?>(json['embedModel']),
      excludedFromAnswers: serializer.fromJson<bool>(
        json['excludedFromAnswers'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'farmId': serializer.toJson<String>(farmId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'rid': serializer.toJson<int>(rid),
      'sourceId': serializer.toJson<String>(sourceId),
      'ordinal': serializer.toJson<int>(ordinal),
      'title': serializer.toJson<String>(title),
      'heading': serializer.toJson<String>(heading),
      'body': serializer.toJson<String>(body),
      'topics': serializer.toJson<String>(topics),
      'synonyms': serializer.toJson<String>(synonyms),
      'hash': serializer.toJson<String>(hash),
      'embedding': serializer.toJson<Uint8List?>(embedding),
      'embedModel': serializer.toJson<String?>(embedModel),
      'excludedFromAnswers': serializer.toJson<bool>(excludedFromAnswers),
    };
  }

  KbUserChunk copyWith({
    String? id,
    String? farmId,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    int? rid,
    String? sourceId,
    int? ordinal,
    String? title,
    String? heading,
    String? body,
    String? topics,
    String? synonyms,
    String? hash,
    Value<Uint8List?> embedding = const Value.absent(),
    Value<String?> embedModel = const Value.absent(),
    bool? excludedFromAnswers,
  }) => KbUserChunk(
    id: id ?? this.id,
    farmId: farmId ?? this.farmId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    rid: rid ?? this.rid,
    sourceId: sourceId ?? this.sourceId,
    ordinal: ordinal ?? this.ordinal,
    title: title ?? this.title,
    heading: heading ?? this.heading,
    body: body ?? this.body,
    topics: topics ?? this.topics,
    synonyms: synonyms ?? this.synonyms,
    hash: hash ?? this.hash,
    embedding: embedding.present ? embedding.value : this.embedding,
    embedModel: embedModel.present ? embedModel.value : this.embedModel,
    excludedFromAnswers: excludedFromAnswers ?? this.excludedFromAnswers,
  );
  KbUserChunk copyWithCompanion(KbUserChunksCompanion data) {
    return KbUserChunk(
      id: data.id.present ? data.id.value : this.id,
      farmId: data.farmId.present ? data.farmId.value : this.farmId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      rid: data.rid.present ? data.rid.value : this.rid,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      ordinal: data.ordinal.present ? data.ordinal.value : this.ordinal,
      title: data.title.present ? data.title.value : this.title,
      heading: data.heading.present ? data.heading.value : this.heading,
      body: data.body.present ? data.body.value : this.body,
      topics: data.topics.present ? data.topics.value : this.topics,
      synonyms: data.synonyms.present ? data.synonyms.value : this.synonyms,
      hash: data.hash.present ? data.hash.value : this.hash,
      embedding: data.embedding.present ? data.embedding.value : this.embedding,
      embedModel: data.embedModel.present
          ? data.embedModel.value
          : this.embedModel,
      excludedFromAnswers: data.excludedFromAnswers.present
          ? data.excludedFromAnswers.value
          : this.excludedFromAnswers,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KbUserChunk(')
          ..write('id: $id, ')
          ..write('farmId: $farmId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rid: $rid, ')
          ..write('sourceId: $sourceId, ')
          ..write('ordinal: $ordinal, ')
          ..write('title: $title, ')
          ..write('heading: $heading, ')
          ..write('body: $body, ')
          ..write('topics: $topics, ')
          ..write('synonyms: $synonyms, ')
          ..write('hash: $hash, ')
          ..write('embedding: $embedding, ')
          ..write('embedModel: $embedModel, ')
          ..write('excludedFromAnswers: $excludedFromAnswers')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    farmId,
    createdAt,
    updatedAt,
    deletedAt,
    rid,
    sourceId,
    ordinal,
    title,
    heading,
    body,
    topics,
    synonyms,
    hash,
    $driftBlobEquality.hash(embedding),
    embedModel,
    excludedFromAnswers,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KbUserChunk &&
          other.id == this.id &&
          other.farmId == this.farmId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.rid == this.rid &&
          other.sourceId == this.sourceId &&
          other.ordinal == this.ordinal &&
          other.title == this.title &&
          other.heading == this.heading &&
          other.body == this.body &&
          other.topics == this.topics &&
          other.synonyms == this.synonyms &&
          other.hash == this.hash &&
          $driftBlobEquality.equals(other.embedding, this.embedding) &&
          other.embedModel == this.embedModel &&
          other.excludedFromAnswers == this.excludedFromAnswers);
}

class KbUserChunksCompanion extends UpdateCompanion<KbUserChunk> {
  final Value<String> id;
  final Value<String> farmId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rid;
  final Value<String> sourceId;
  final Value<int> ordinal;
  final Value<String> title;
  final Value<String> heading;
  final Value<String> body;
  final Value<String> topics;
  final Value<String> synonyms;
  final Value<String> hash;
  final Value<Uint8List?> embedding;
  final Value<String?> embedModel;
  final Value<bool> excludedFromAnswers;
  const KbUserChunksCompanion({
    this.id = const Value.absent(),
    this.farmId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rid = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.ordinal = const Value.absent(),
    this.title = const Value.absent(),
    this.heading = const Value.absent(),
    this.body = const Value.absent(),
    this.topics = const Value.absent(),
    this.synonyms = const Value.absent(),
    this.hash = const Value.absent(),
    this.embedding = const Value.absent(),
    this.embedModel = const Value.absent(),
    this.excludedFromAnswers = const Value.absent(),
  });
  KbUserChunksCompanion.insert({
    required String id,
    required String farmId,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rid = const Value.absent(),
    required String sourceId,
    required int ordinal,
    required String title,
    required String heading,
    required String body,
    required String topics,
    required String synonyms,
    required String hash,
    this.embedding = const Value.absent(),
    this.embedModel = const Value.absent(),
    required bool excludedFromAnswers,
  }) : id = Value(id),
       farmId = Value(farmId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       sourceId = Value(sourceId),
       ordinal = Value(ordinal),
       title = Value(title),
       heading = Value(heading),
       body = Value(body),
       topics = Value(topics),
       synonyms = Value(synonyms),
       hash = Value(hash),
       excludedFromAnswers = Value(excludedFromAnswers);
  static Insertable<KbUserChunk> custom({
    Expression<String>? id,
    Expression<String>? farmId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rid,
    Expression<String>? sourceId,
    Expression<int>? ordinal,
    Expression<String>? title,
    Expression<String>? heading,
    Expression<String>? body,
    Expression<String>? topics,
    Expression<String>? synonyms,
    Expression<String>? hash,
    Expression<Uint8List>? embedding,
    Expression<String>? embedModel,
    Expression<bool>? excludedFromAnswers,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (farmId != null) 'farm_id': farmId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rid != null) 'rid': rid,
      if (sourceId != null) 'source_id': sourceId,
      if (ordinal != null) 'ordinal': ordinal,
      if (title != null) 'title': title,
      if (heading != null) 'heading': heading,
      if (body != null) 'text': body,
      if (topics != null) 'topics': topics,
      if (synonyms != null) 'synonyms': synonyms,
      if (hash != null) 'hash': hash,
      if (embedding != null) 'embedding': embedding,
      if (embedModel != null) 'embed_model': embedModel,
      if (excludedFromAnswers != null)
        'excluded_from_answers': excludedFromAnswers,
    });
  }

  KbUserChunksCompanion copyWith({
    Value<String>? id,
    Value<String>? farmId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rid,
    Value<String>? sourceId,
    Value<int>? ordinal,
    Value<String>? title,
    Value<String>? heading,
    Value<String>? body,
    Value<String>? topics,
    Value<String>? synonyms,
    Value<String>? hash,
    Value<Uint8List?>? embedding,
    Value<String?>? embedModel,
    Value<bool>? excludedFromAnswers,
  }) {
    return KbUserChunksCompanion(
      id: id ?? this.id,
      farmId: farmId ?? this.farmId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rid: rid ?? this.rid,
      sourceId: sourceId ?? this.sourceId,
      ordinal: ordinal ?? this.ordinal,
      title: title ?? this.title,
      heading: heading ?? this.heading,
      body: body ?? this.body,
      topics: topics ?? this.topics,
      synonyms: synonyms ?? this.synonyms,
      hash: hash ?? this.hash,
      embedding: embedding ?? this.embedding,
      embedModel: embedModel ?? this.embedModel,
      excludedFromAnswers: excludedFromAnswers ?? this.excludedFromAnswers,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (farmId.present) {
      map['farm_id'] = Variable<String>(farmId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rid.present) {
      map['rid'] = Variable<int>(rid.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (ordinal.present) {
      map['ordinal'] = Variable<int>(ordinal.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (heading.present) {
      map['heading'] = Variable<String>(heading.value);
    }
    if (body.present) {
      map['text'] = Variable<String>(body.value);
    }
    if (topics.present) {
      map['topics'] = Variable<String>(topics.value);
    }
    if (synonyms.present) {
      map['synonyms'] = Variable<String>(synonyms.value);
    }
    if (hash.present) {
      map['hash'] = Variable<String>(hash.value);
    }
    if (embedding.present) {
      map['embedding'] = Variable<Uint8List>(embedding.value);
    }
    if (embedModel.present) {
      map['embed_model'] = Variable<String>(embedModel.value);
    }
    if (excludedFromAnswers.present) {
      map['excluded_from_answers'] = Variable<bool>(excludedFromAnswers.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KbUserChunksCompanion(')
          ..write('id: $id, ')
          ..write('farmId: $farmId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rid: $rid, ')
          ..write('sourceId: $sourceId, ')
          ..write('ordinal: $ordinal, ')
          ..write('title: $title, ')
          ..write('heading: $heading, ')
          ..write('body: $body, ')
          ..write('topics: $topics, ')
          ..write('synonyms: $synonyms, ')
          ..write('hash: $hash, ')
          ..write('embedding: $embedding, ')
          ..write('embedModel: $embedModel, ')
          ..write('excludedFromAnswers: $excludedFromAnswers')
          ..write(')'))
        .toString();
  }
}

class $BreedProfilesTable extends BreedProfiles
    with TableInfo<$BreedProfilesTable, BreedProfile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BreedProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _farmIdMeta = const VerificationMeta('farmId');
  @override
  late final GeneratedColumn<String> farmId = GeneratedColumn<String>(
    'farm_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES farm (id)',
    ),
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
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
  static const VerificationMeta _curveJsonMeta = const VerificationMeta(
    'curveJson',
  );
  @override
  late final GeneratedColumn<String> curveJson = GeneratedColumn<String>(
    'curve_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _calibrationKMeta = const VerificationMeta(
    'calibrationK',
  );
  @override
  late final GeneratedColumn<double> calibrationK = GeneratedColumn<double>(
    'calibration_k',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    farmId,
    createdAt,
    updatedAt,
    deletedAt,
    name,
    curveJson,
    calibrationK,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'breed_profile';
  @override
  VerificationContext validateIntegrity(
    Insertable<BreedProfile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('farm_id')) {
      context.handle(
        _farmIdMeta,
        farmId.isAcceptableOrUnknown(data['farm_id']!, _farmIdMeta),
      );
    } else if (isInserting) {
      context.missing(_farmIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('curve_json')) {
      context.handle(
        _curveJsonMeta,
        curveJson.isAcceptableOrUnknown(data['curve_json']!, _curveJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_curveJsonMeta);
    }
    if (data.containsKey('calibration_k')) {
      context.handle(
        _calibrationKMeta,
        calibrationK.isAcceptableOrUnknown(
          data['calibration_k']!,
          _calibrationKMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BreedProfile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BreedProfile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      farmId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}farm_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      curveJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}curve_json'],
      )!,
      calibrationK: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}calibration_k'],
      ),
    );
  }

  @override
  $BreedProfilesTable createAlias(String alias) {
    return $BreedProfilesTable(attachedDatabase, alias);
  }
}

class BreedProfile extends DataClass implements Insertable<BreedProfile> {
  final String id;
  final String farmId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String name;
  final String curveJson;
  final double? calibrationK;
  const BreedProfile({
    required this.id,
    required this.farmId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.name,
    required this.curveJson,
    this.calibrationK,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['farm_id'] = Variable<String>(farmId);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['name'] = Variable<String>(name);
    map['curve_json'] = Variable<String>(curveJson);
    if (!nullToAbsent || calibrationK != null) {
      map['calibration_k'] = Variable<double>(calibrationK);
    }
    return map;
  }

  BreedProfilesCompanion toCompanion(bool nullToAbsent) {
    return BreedProfilesCompanion(
      id: Value(id),
      farmId: Value(farmId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      name: Value(name),
      curveJson: Value(curveJson),
      calibrationK: calibrationK == null && nullToAbsent
          ? const Value.absent()
          : Value(calibrationK),
    );
  }

  factory BreedProfile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BreedProfile(
      id: serializer.fromJson<String>(json['id']),
      farmId: serializer.fromJson<String>(json['farmId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      name: serializer.fromJson<String>(json['name']),
      curveJson: serializer.fromJson<String>(json['curveJson']),
      calibrationK: serializer.fromJson<double?>(json['calibrationK']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'farmId': serializer.toJson<String>(farmId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'name': serializer.toJson<String>(name),
      'curveJson': serializer.toJson<String>(curveJson),
      'calibrationK': serializer.toJson<double?>(calibrationK),
    };
  }

  BreedProfile copyWith({
    String? id,
    String? farmId,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? name,
    String? curveJson,
    Value<double?> calibrationK = const Value.absent(),
  }) => BreedProfile(
    id: id ?? this.id,
    farmId: farmId ?? this.farmId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    name: name ?? this.name,
    curveJson: curveJson ?? this.curveJson,
    calibrationK: calibrationK.present ? calibrationK.value : this.calibrationK,
  );
  BreedProfile copyWithCompanion(BreedProfilesCompanion data) {
    return BreedProfile(
      id: data.id.present ? data.id.value : this.id,
      farmId: data.farmId.present ? data.farmId.value : this.farmId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      name: data.name.present ? data.name.value : this.name,
      curveJson: data.curveJson.present ? data.curveJson.value : this.curveJson,
      calibrationK: data.calibrationK.present
          ? data.calibrationK.value
          : this.calibrationK,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BreedProfile(')
          ..write('id: $id, ')
          ..write('farmId: $farmId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('name: $name, ')
          ..write('curveJson: $curveJson, ')
          ..write('calibrationK: $calibrationK')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    farmId,
    createdAt,
    updatedAt,
    deletedAt,
    name,
    curveJson,
    calibrationK,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BreedProfile &&
          other.id == this.id &&
          other.farmId == this.farmId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.name == this.name &&
          other.curveJson == this.curveJson &&
          other.calibrationK == this.calibrationK);
}

class BreedProfilesCompanion extends UpdateCompanion<BreedProfile> {
  final Value<String> id;
  final Value<String> farmId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> name;
  final Value<String> curveJson;
  final Value<double?> calibrationK;
  final Value<int> rowid;
  const BreedProfilesCompanion({
    this.id = const Value.absent(),
    this.farmId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.name = const Value.absent(),
    this.curveJson = const Value.absent(),
    this.calibrationK = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BreedProfilesCompanion.insert({
    required String id,
    required String farmId,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    required String name,
    required String curveJson,
    this.calibrationK = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       farmId = Value(farmId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       name = Value(name),
       curveJson = Value(curveJson);
  static Insertable<BreedProfile> custom({
    Expression<String>? id,
    Expression<String>? farmId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? name,
    Expression<String>? curveJson,
    Expression<double>? calibrationK,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (farmId != null) 'farm_id': farmId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (name != null) 'name': name,
      if (curveJson != null) 'curve_json': curveJson,
      if (calibrationK != null) 'calibration_k': calibrationK,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BreedProfilesCompanion copyWith({
    Value<String>? id,
    Value<String>? farmId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? name,
    Value<String>? curveJson,
    Value<double?>? calibrationK,
    Value<int>? rowid,
  }) {
    return BreedProfilesCompanion(
      id: id ?? this.id,
      farmId: farmId ?? this.farmId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      name: name ?? this.name,
      curveJson: curveJson ?? this.curveJson,
      calibrationK: calibrationK ?? this.calibrationK,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (farmId.present) {
      map['farm_id'] = Variable<String>(farmId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (curveJson.present) {
      map['curve_json'] = Variable<String>(curveJson.value);
    }
    if (calibrationK.present) {
      map['calibration_k'] = Variable<double>(calibrationK.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BreedProfilesCompanion(')
          ..write('id: $id, ')
          ..write('farmId: $farmId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('name: $name, ')
          ..write('curveJson: $curveJson, ')
          ..write('calibrationK: $calibrationK, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CohortsTable extends Cohorts with TableInfo<$CohortsTable, Cohort> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CohortsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _farmIdMeta = const VerificationMeta('farmId');
  @override
  late final GeneratedColumn<String> farmId = GeneratedColumn<String>(
    'farm_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES farm (id)',
    ),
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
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
  static const VerificationMeta _breedProfileIdMeta = const VerificationMeta(
    'breedProfileId',
  );
  @override
  late final GeneratedColumn<String> breedProfileId = GeneratedColumn<String>(
    'breed_profile_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES breed_profile (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> arrivalDate =
      GeneratedColumn<String>(
        'arrival_date',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($CohortsTable.$converterarrivalDate);
  static const VerificationMeta _ageAtArrivalWkMeta = const VerificationMeta(
    'ageAtArrivalWk',
  );
  @override
  late final GeneratedColumn<int> ageAtArrivalWk = GeneratedColumn<int>(
    'age_at_arrival_wk',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startCountMeta = const VerificationMeta(
    'startCount',
  );
  @override
  late final GeneratedColumn<int> startCount = GeneratedColumn<int>(
    'start_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, DateTime> closedAt =
      GeneratedColumn<DateTime>(
        'closed_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($CohortsTable.$converterclosedAtn);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    farmId,
    createdAt,
    updatedAt,
    deletedAt,
    name,
    breedProfileId,
    arrivalDate,
    ageAtArrivalWk,
    startCount,
    closedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cohort';
  @override
  VerificationContext validateIntegrity(
    Insertable<Cohort> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('farm_id')) {
      context.handle(
        _farmIdMeta,
        farmId.isAcceptableOrUnknown(data['farm_id']!, _farmIdMeta),
      );
    } else if (isInserting) {
      context.missing(_farmIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('breed_profile_id')) {
      context.handle(
        _breedProfileIdMeta,
        breedProfileId.isAcceptableOrUnknown(
          data['breed_profile_id']!,
          _breedProfileIdMeta,
        ),
      );
    }
    if (data.containsKey('age_at_arrival_wk')) {
      context.handle(
        _ageAtArrivalWkMeta,
        ageAtArrivalWk.isAcceptableOrUnknown(
          data['age_at_arrival_wk']!,
          _ageAtArrivalWkMeta,
        ),
      );
    }
    if (data.containsKey('start_count')) {
      context.handle(
        _startCountMeta,
        startCount.isAcceptableOrUnknown(data['start_count']!, _startCountMeta),
      );
    } else if (isInserting) {
      context.missing(_startCountMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Cohort map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Cohort(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      farmId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}farm_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      breedProfileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}breed_profile_id'],
      ),
      arrivalDate: $CohortsTable.$converterarrivalDate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}arrival_date'],
        )!,
      ),
      ageAtArrivalWk: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}age_at_arrival_wk'],
      ),
      startCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_count'],
      )!,
      closedAt: $CohortsTable.$converterclosedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime,
          data['${effectivePrefix}closed_at'],
        ),
      ),
    );
  }

  @override
  $CohortsTable createAlias(String alias) {
    return $CohortsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $converterarrivalDate =
      const LocalDateConverter();
  static TypeConverter<DateTime, DateTime> $converterclosedAt =
      const UtcConverter();
  static TypeConverter<DateTime?, DateTime?> $converterclosedAtn =
      NullAwareTypeConverter.wrap($converterclosedAt);
}

class Cohort extends DataClass implements Insertable<Cohort> {
  final String id;
  final String farmId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String name;
  final String? breedProfileId;
  final DateTime arrivalDate;
  final int? ageAtArrivalWk;
  final int startCount;
  final DateTime? closedAt;
  const Cohort({
    required this.id,
    required this.farmId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.name,
    this.breedProfileId,
    required this.arrivalDate,
    this.ageAtArrivalWk,
    required this.startCount,
    this.closedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['farm_id'] = Variable<String>(farmId);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || breedProfileId != null) {
      map['breed_profile_id'] = Variable<String>(breedProfileId);
    }
    {
      map['arrival_date'] = Variable<String>(
        $CohortsTable.$converterarrivalDate.toSql(arrivalDate),
      );
    }
    if (!nullToAbsent || ageAtArrivalWk != null) {
      map['age_at_arrival_wk'] = Variable<int>(ageAtArrivalWk);
    }
    map['start_count'] = Variable<int>(startCount);
    if (!nullToAbsent || closedAt != null) {
      map['closed_at'] = Variable<DateTime>(
        $CohortsTable.$converterclosedAtn.toSql(closedAt),
      );
    }
    return map;
  }

  CohortsCompanion toCompanion(bool nullToAbsent) {
    return CohortsCompanion(
      id: Value(id),
      farmId: Value(farmId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      name: Value(name),
      breedProfileId: breedProfileId == null && nullToAbsent
          ? const Value.absent()
          : Value(breedProfileId),
      arrivalDate: Value(arrivalDate),
      ageAtArrivalWk: ageAtArrivalWk == null && nullToAbsent
          ? const Value.absent()
          : Value(ageAtArrivalWk),
      startCount: Value(startCount),
      closedAt: closedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(closedAt),
    );
  }

  factory Cohort.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Cohort(
      id: serializer.fromJson<String>(json['id']),
      farmId: serializer.fromJson<String>(json['farmId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      name: serializer.fromJson<String>(json['name']),
      breedProfileId: serializer.fromJson<String?>(json['breedProfileId']),
      arrivalDate: serializer.fromJson<DateTime>(json['arrivalDate']),
      ageAtArrivalWk: serializer.fromJson<int?>(json['ageAtArrivalWk']),
      startCount: serializer.fromJson<int>(json['startCount']),
      closedAt: serializer.fromJson<DateTime?>(json['closedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'farmId': serializer.toJson<String>(farmId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'name': serializer.toJson<String>(name),
      'breedProfileId': serializer.toJson<String?>(breedProfileId),
      'arrivalDate': serializer.toJson<DateTime>(arrivalDate),
      'ageAtArrivalWk': serializer.toJson<int?>(ageAtArrivalWk),
      'startCount': serializer.toJson<int>(startCount),
      'closedAt': serializer.toJson<DateTime?>(closedAt),
    };
  }

  Cohort copyWith({
    String? id,
    String? farmId,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? name,
    Value<String?> breedProfileId = const Value.absent(),
    DateTime? arrivalDate,
    Value<int?> ageAtArrivalWk = const Value.absent(),
    int? startCount,
    Value<DateTime?> closedAt = const Value.absent(),
  }) => Cohort(
    id: id ?? this.id,
    farmId: farmId ?? this.farmId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    name: name ?? this.name,
    breedProfileId: breedProfileId.present
        ? breedProfileId.value
        : this.breedProfileId,
    arrivalDate: arrivalDate ?? this.arrivalDate,
    ageAtArrivalWk: ageAtArrivalWk.present
        ? ageAtArrivalWk.value
        : this.ageAtArrivalWk,
    startCount: startCount ?? this.startCount,
    closedAt: closedAt.present ? closedAt.value : this.closedAt,
  );
  Cohort copyWithCompanion(CohortsCompanion data) {
    return Cohort(
      id: data.id.present ? data.id.value : this.id,
      farmId: data.farmId.present ? data.farmId.value : this.farmId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      name: data.name.present ? data.name.value : this.name,
      breedProfileId: data.breedProfileId.present
          ? data.breedProfileId.value
          : this.breedProfileId,
      arrivalDate: data.arrivalDate.present
          ? data.arrivalDate.value
          : this.arrivalDate,
      ageAtArrivalWk: data.ageAtArrivalWk.present
          ? data.ageAtArrivalWk.value
          : this.ageAtArrivalWk,
      startCount: data.startCount.present
          ? data.startCount.value
          : this.startCount,
      closedAt: data.closedAt.present ? data.closedAt.value : this.closedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Cohort(')
          ..write('id: $id, ')
          ..write('farmId: $farmId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('name: $name, ')
          ..write('breedProfileId: $breedProfileId, ')
          ..write('arrivalDate: $arrivalDate, ')
          ..write('ageAtArrivalWk: $ageAtArrivalWk, ')
          ..write('startCount: $startCount, ')
          ..write('closedAt: $closedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    farmId,
    createdAt,
    updatedAt,
    deletedAt,
    name,
    breedProfileId,
    arrivalDate,
    ageAtArrivalWk,
    startCount,
    closedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Cohort &&
          other.id == this.id &&
          other.farmId == this.farmId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.name == this.name &&
          other.breedProfileId == this.breedProfileId &&
          other.arrivalDate == this.arrivalDate &&
          other.ageAtArrivalWk == this.ageAtArrivalWk &&
          other.startCount == this.startCount &&
          other.closedAt == this.closedAt);
}

class CohortsCompanion extends UpdateCompanion<Cohort> {
  final Value<String> id;
  final Value<String> farmId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> name;
  final Value<String?> breedProfileId;
  final Value<DateTime> arrivalDate;
  final Value<int?> ageAtArrivalWk;
  final Value<int> startCount;
  final Value<DateTime?> closedAt;
  final Value<int> rowid;
  const CohortsCompanion({
    this.id = const Value.absent(),
    this.farmId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.name = const Value.absent(),
    this.breedProfileId = const Value.absent(),
    this.arrivalDate = const Value.absent(),
    this.ageAtArrivalWk = const Value.absent(),
    this.startCount = const Value.absent(),
    this.closedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CohortsCompanion.insert({
    required String id,
    required String farmId,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    required String name,
    this.breedProfileId = const Value.absent(),
    required DateTime arrivalDate,
    this.ageAtArrivalWk = const Value.absent(),
    required int startCount,
    this.closedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       farmId = Value(farmId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       name = Value(name),
       arrivalDate = Value(arrivalDate),
       startCount = Value(startCount);
  static Insertable<Cohort> custom({
    Expression<String>? id,
    Expression<String>? farmId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? name,
    Expression<String>? breedProfileId,
    Expression<String>? arrivalDate,
    Expression<int>? ageAtArrivalWk,
    Expression<int>? startCount,
    Expression<DateTime>? closedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (farmId != null) 'farm_id': farmId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (name != null) 'name': name,
      if (breedProfileId != null) 'breed_profile_id': breedProfileId,
      if (arrivalDate != null) 'arrival_date': arrivalDate,
      if (ageAtArrivalWk != null) 'age_at_arrival_wk': ageAtArrivalWk,
      if (startCount != null) 'start_count': startCount,
      if (closedAt != null) 'closed_at': closedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CohortsCompanion copyWith({
    Value<String>? id,
    Value<String>? farmId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? name,
    Value<String?>? breedProfileId,
    Value<DateTime>? arrivalDate,
    Value<int?>? ageAtArrivalWk,
    Value<int>? startCount,
    Value<DateTime?>? closedAt,
    Value<int>? rowid,
  }) {
    return CohortsCompanion(
      id: id ?? this.id,
      farmId: farmId ?? this.farmId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      name: name ?? this.name,
      breedProfileId: breedProfileId ?? this.breedProfileId,
      arrivalDate: arrivalDate ?? this.arrivalDate,
      ageAtArrivalWk: ageAtArrivalWk ?? this.ageAtArrivalWk,
      startCount: startCount ?? this.startCount,
      closedAt: closedAt ?? this.closedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (farmId.present) {
      map['farm_id'] = Variable<String>(farmId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (breedProfileId.present) {
      map['breed_profile_id'] = Variable<String>(breedProfileId.value);
    }
    if (arrivalDate.present) {
      map['arrival_date'] = Variable<String>(
        $CohortsTable.$converterarrivalDate.toSql(arrivalDate.value),
      );
    }
    if (ageAtArrivalWk.present) {
      map['age_at_arrival_wk'] = Variable<int>(ageAtArrivalWk.value);
    }
    if (startCount.present) {
      map['start_count'] = Variable<int>(startCount.value);
    }
    if (closedAt.present) {
      map['closed_at'] = Variable<DateTime>(
        $CohortsTable.$converterclosedAtn.toSql(closedAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CohortsCompanion(')
          ..write('id: $id, ')
          ..write('farmId: $farmId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('name: $name, ')
          ..write('breedProfileId: $breedProfileId, ')
          ..write('arrivalDate: $arrivalDate, ')
          ..write('ageAtArrivalWk: $ageAtArrivalWk, ')
          ..write('startCount: $startCount, ')
          ..write('closedAt: $closedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DailyRecordsTable extends DailyRecords
    with TableInfo<$DailyRecordsTable, DailyRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _farmIdMeta = const VerificationMeta('farmId');
  @override
  late final GeneratedColumn<String> farmId = GeneratedColumn<String>(
    'farm_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES farm (id)',
    ),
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cohortIdMeta = const VerificationMeta(
    'cohortId',
  );
  @override
  late final GeneratedColumn<String> cohortId = GeneratedColumn<String>(
    'cohort_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cohort (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> date =
      GeneratedColumn<String>(
        'date',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($DailyRecordsTable.$converterdate);
  static const VerificationMeta _liveStartMeta = const VerificationMeta(
    'liveStart',
  );
  @override
  late final GeneratedColumn<int> liveStart = GeneratedColumn<int>(
    'live_start',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eggsWholeMeta = const VerificationMeta(
    'eggsWhole',
  );
  @override
  late final GeneratedColumn<int> eggsWhole = GeneratedColumn<int>(
    'eggs_whole',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _eggsCrackedMeta = const VerificationMeta(
    'eggsCracked',
  );
  @override
  late final GeneratedColumn<int> eggsCracked = GeneratedColumn<int>(
    'eggs_cracked',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _feedKgMeta = const VerificationMeta('feedKg');
  @override
  late final GeneratedColumn<double> feedKg = GeneratedColumn<double>(
    'feed_kg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deathsMeta = const VerificationMeta('deaths');
  @override
  late final GeneratedColumn<int> deaths = GeneratedColumn<int>(
    'deaths',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cullsMeta = const VerificationMeta('culls');
  @override
  late final GeneratedColumn<int> culls = GeneratedColumn<int>(
    'culls',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _addedMeta = const VerificationMeta('added');
  @override
  late final GeneratedColumn<int> added = GeneratedColumn<int>(
    'added',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _flagsMeta = const VerificationMeta('flags');
  @override
  late final GeneratedColumn<String> flags = GeneratedColumn<String>(
    'flags',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    farmId,
    createdAt,
    updatedAt,
    deletedAt,
    cohortId,
    date,
    liveStart,
    eggsWhole,
    eggsCracked,
    feedKg,
    deaths,
    culls,
    added,
    note,
    flags,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_record';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('farm_id')) {
      context.handle(
        _farmIdMeta,
        farmId.isAcceptableOrUnknown(data['farm_id']!, _farmIdMeta),
      );
    } else if (isInserting) {
      context.missing(_farmIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('cohort_id')) {
      context.handle(
        _cohortIdMeta,
        cohortId.isAcceptableOrUnknown(data['cohort_id']!, _cohortIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cohortIdMeta);
    }
    if (data.containsKey('live_start')) {
      context.handle(
        _liveStartMeta,
        liveStart.isAcceptableOrUnknown(data['live_start']!, _liveStartMeta),
      );
    } else if (isInserting) {
      context.missing(_liveStartMeta);
    }
    if (data.containsKey('eggs_whole')) {
      context.handle(
        _eggsWholeMeta,
        eggsWhole.isAcceptableOrUnknown(data['eggs_whole']!, _eggsWholeMeta),
      );
    }
    if (data.containsKey('eggs_cracked')) {
      context.handle(
        _eggsCrackedMeta,
        eggsCracked.isAcceptableOrUnknown(
          data['eggs_cracked']!,
          _eggsCrackedMeta,
        ),
      );
    }
    if (data.containsKey('feed_kg')) {
      context.handle(
        _feedKgMeta,
        feedKg.isAcceptableOrUnknown(data['feed_kg']!, _feedKgMeta),
      );
    }
    if (data.containsKey('deaths')) {
      context.handle(
        _deathsMeta,
        deaths.isAcceptableOrUnknown(data['deaths']!, _deathsMeta),
      );
    }
    if (data.containsKey('culls')) {
      context.handle(
        _cullsMeta,
        culls.isAcceptableOrUnknown(data['culls']!, _cullsMeta),
      );
    }
    if (data.containsKey('added')) {
      context.handle(
        _addedMeta,
        added.isAcceptableOrUnknown(data['added']!, _addedMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('flags')) {
      context.handle(
        _flagsMeta,
        flags.isAcceptableOrUnknown(data['flags']!, _flagsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DailyRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      farmId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}farm_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      cohortId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cohort_id'],
      )!,
      date: $DailyRecordsTable.$converterdate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}date'],
        )!,
      ),
      liveStart: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}live_start'],
      )!,
      eggsWhole: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}eggs_whole'],
      ),
      eggsCracked: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}eggs_cracked'],
      ),
      feedKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}feed_kg'],
      ),
      deaths: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deaths'],
      ),
      culls: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}culls'],
      ),
      added: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}added'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      flags: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}flags'],
      )!,
    );
  }

  @override
  $DailyRecordsTable createAlias(String alias) {
    return $DailyRecordsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $converterdate =
      const LocalDateConverter();
}

class DailyRecord extends DataClass implements Insertable<DailyRecord> {
  final String id;
  final String farmId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String cohortId;
  final DateTime date;
  final int liveStart;
  final int? eggsWhole;
  final int? eggsCracked;
  final double? feedKg;
  final int? deaths;
  final int? culls;
  final int? added;
  final String? note;
  final String flags;
  const DailyRecord({
    required this.id,
    required this.farmId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.cohortId,
    required this.date,
    required this.liveStart,
    this.eggsWhole,
    this.eggsCracked,
    this.feedKg,
    this.deaths,
    this.culls,
    this.added,
    this.note,
    required this.flags,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['farm_id'] = Variable<String>(farmId);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['cohort_id'] = Variable<String>(cohortId);
    {
      map['date'] = Variable<String>(
        $DailyRecordsTable.$converterdate.toSql(date),
      );
    }
    map['live_start'] = Variable<int>(liveStart);
    if (!nullToAbsent || eggsWhole != null) {
      map['eggs_whole'] = Variable<int>(eggsWhole);
    }
    if (!nullToAbsent || eggsCracked != null) {
      map['eggs_cracked'] = Variable<int>(eggsCracked);
    }
    if (!nullToAbsent || feedKg != null) {
      map['feed_kg'] = Variable<double>(feedKg);
    }
    if (!nullToAbsent || deaths != null) {
      map['deaths'] = Variable<int>(deaths);
    }
    if (!nullToAbsent || culls != null) {
      map['culls'] = Variable<int>(culls);
    }
    if (!nullToAbsent || added != null) {
      map['added'] = Variable<int>(added);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['flags'] = Variable<String>(flags);
    return map;
  }

  DailyRecordsCompanion toCompanion(bool nullToAbsent) {
    return DailyRecordsCompanion(
      id: Value(id),
      farmId: Value(farmId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      cohortId: Value(cohortId),
      date: Value(date),
      liveStart: Value(liveStart),
      eggsWhole: eggsWhole == null && nullToAbsent
          ? const Value.absent()
          : Value(eggsWhole),
      eggsCracked: eggsCracked == null && nullToAbsent
          ? const Value.absent()
          : Value(eggsCracked),
      feedKg: feedKg == null && nullToAbsent
          ? const Value.absent()
          : Value(feedKg),
      deaths: deaths == null && nullToAbsent
          ? const Value.absent()
          : Value(deaths),
      culls: culls == null && nullToAbsent
          ? const Value.absent()
          : Value(culls),
      added: added == null && nullToAbsent
          ? const Value.absent()
          : Value(added),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      flags: Value(flags),
    );
  }

  factory DailyRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyRecord(
      id: serializer.fromJson<String>(json['id']),
      farmId: serializer.fromJson<String>(json['farmId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      cohortId: serializer.fromJson<String>(json['cohortId']),
      date: serializer.fromJson<DateTime>(json['date']),
      liveStart: serializer.fromJson<int>(json['liveStart']),
      eggsWhole: serializer.fromJson<int?>(json['eggsWhole']),
      eggsCracked: serializer.fromJson<int?>(json['eggsCracked']),
      feedKg: serializer.fromJson<double?>(json['feedKg']),
      deaths: serializer.fromJson<int?>(json['deaths']),
      culls: serializer.fromJson<int?>(json['culls']),
      added: serializer.fromJson<int?>(json['added']),
      note: serializer.fromJson<String?>(json['note']),
      flags: serializer.fromJson<String>(json['flags']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'farmId': serializer.toJson<String>(farmId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'cohortId': serializer.toJson<String>(cohortId),
      'date': serializer.toJson<DateTime>(date),
      'liveStart': serializer.toJson<int>(liveStart),
      'eggsWhole': serializer.toJson<int?>(eggsWhole),
      'eggsCracked': serializer.toJson<int?>(eggsCracked),
      'feedKg': serializer.toJson<double?>(feedKg),
      'deaths': serializer.toJson<int?>(deaths),
      'culls': serializer.toJson<int?>(culls),
      'added': serializer.toJson<int?>(added),
      'note': serializer.toJson<String?>(note),
      'flags': serializer.toJson<String>(flags),
    };
  }

  DailyRecord copyWith({
    String? id,
    String? farmId,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? cohortId,
    DateTime? date,
    int? liveStart,
    Value<int?> eggsWhole = const Value.absent(),
    Value<int?> eggsCracked = const Value.absent(),
    Value<double?> feedKg = const Value.absent(),
    Value<int?> deaths = const Value.absent(),
    Value<int?> culls = const Value.absent(),
    Value<int?> added = const Value.absent(),
    Value<String?> note = const Value.absent(),
    String? flags,
  }) => DailyRecord(
    id: id ?? this.id,
    farmId: farmId ?? this.farmId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    cohortId: cohortId ?? this.cohortId,
    date: date ?? this.date,
    liveStart: liveStart ?? this.liveStart,
    eggsWhole: eggsWhole.present ? eggsWhole.value : this.eggsWhole,
    eggsCracked: eggsCracked.present ? eggsCracked.value : this.eggsCracked,
    feedKg: feedKg.present ? feedKg.value : this.feedKg,
    deaths: deaths.present ? deaths.value : this.deaths,
    culls: culls.present ? culls.value : this.culls,
    added: added.present ? added.value : this.added,
    note: note.present ? note.value : this.note,
    flags: flags ?? this.flags,
  );
  DailyRecord copyWithCompanion(DailyRecordsCompanion data) {
    return DailyRecord(
      id: data.id.present ? data.id.value : this.id,
      farmId: data.farmId.present ? data.farmId.value : this.farmId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      cohortId: data.cohortId.present ? data.cohortId.value : this.cohortId,
      date: data.date.present ? data.date.value : this.date,
      liveStart: data.liveStart.present ? data.liveStart.value : this.liveStart,
      eggsWhole: data.eggsWhole.present ? data.eggsWhole.value : this.eggsWhole,
      eggsCracked: data.eggsCracked.present
          ? data.eggsCracked.value
          : this.eggsCracked,
      feedKg: data.feedKg.present ? data.feedKg.value : this.feedKg,
      deaths: data.deaths.present ? data.deaths.value : this.deaths,
      culls: data.culls.present ? data.culls.value : this.culls,
      added: data.added.present ? data.added.value : this.added,
      note: data.note.present ? data.note.value : this.note,
      flags: data.flags.present ? data.flags.value : this.flags,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyRecord(')
          ..write('id: $id, ')
          ..write('farmId: $farmId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('cohortId: $cohortId, ')
          ..write('date: $date, ')
          ..write('liveStart: $liveStart, ')
          ..write('eggsWhole: $eggsWhole, ')
          ..write('eggsCracked: $eggsCracked, ')
          ..write('feedKg: $feedKg, ')
          ..write('deaths: $deaths, ')
          ..write('culls: $culls, ')
          ..write('added: $added, ')
          ..write('note: $note, ')
          ..write('flags: $flags')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    farmId,
    createdAt,
    updatedAt,
    deletedAt,
    cohortId,
    date,
    liveStart,
    eggsWhole,
    eggsCracked,
    feedKg,
    deaths,
    culls,
    added,
    note,
    flags,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyRecord &&
          other.id == this.id &&
          other.farmId == this.farmId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.cohortId == this.cohortId &&
          other.date == this.date &&
          other.liveStart == this.liveStart &&
          other.eggsWhole == this.eggsWhole &&
          other.eggsCracked == this.eggsCracked &&
          other.feedKg == this.feedKg &&
          other.deaths == this.deaths &&
          other.culls == this.culls &&
          other.added == this.added &&
          other.note == this.note &&
          other.flags == this.flags);
}

class DailyRecordsCompanion extends UpdateCompanion<DailyRecord> {
  final Value<String> id;
  final Value<String> farmId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> cohortId;
  final Value<DateTime> date;
  final Value<int> liveStart;
  final Value<int?> eggsWhole;
  final Value<int?> eggsCracked;
  final Value<double?> feedKg;
  final Value<int?> deaths;
  final Value<int?> culls;
  final Value<int?> added;
  final Value<String?> note;
  final Value<String> flags;
  final Value<int> rowid;
  const DailyRecordsCompanion({
    this.id = const Value.absent(),
    this.farmId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.cohortId = const Value.absent(),
    this.date = const Value.absent(),
    this.liveStart = const Value.absent(),
    this.eggsWhole = const Value.absent(),
    this.eggsCracked = const Value.absent(),
    this.feedKg = const Value.absent(),
    this.deaths = const Value.absent(),
    this.culls = const Value.absent(),
    this.added = const Value.absent(),
    this.note = const Value.absent(),
    this.flags = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailyRecordsCompanion.insert({
    required String id,
    required String farmId,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    required String cohortId,
    required DateTime date,
    required int liveStart,
    this.eggsWhole = const Value.absent(),
    this.eggsCracked = const Value.absent(),
    this.feedKg = const Value.absent(),
    this.deaths = const Value.absent(),
    this.culls = const Value.absent(),
    this.added = const Value.absent(),
    this.note = const Value.absent(),
    this.flags = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       farmId = Value(farmId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       cohortId = Value(cohortId),
       date = Value(date),
       liveStart = Value(liveStart);
  static Insertable<DailyRecord> custom({
    Expression<String>? id,
    Expression<String>? farmId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? cohortId,
    Expression<String>? date,
    Expression<int>? liveStart,
    Expression<int>? eggsWhole,
    Expression<int>? eggsCracked,
    Expression<double>? feedKg,
    Expression<int>? deaths,
    Expression<int>? culls,
    Expression<int>? added,
    Expression<String>? note,
    Expression<String>? flags,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (farmId != null) 'farm_id': farmId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (cohortId != null) 'cohort_id': cohortId,
      if (date != null) 'date': date,
      if (liveStart != null) 'live_start': liveStart,
      if (eggsWhole != null) 'eggs_whole': eggsWhole,
      if (eggsCracked != null) 'eggs_cracked': eggsCracked,
      if (feedKg != null) 'feed_kg': feedKg,
      if (deaths != null) 'deaths': deaths,
      if (culls != null) 'culls': culls,
      if (added != null) 'added': added,
      if (note != null) 'note': note,
      if (flags != null) 'flags': flags,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailyRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? farmId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? cohortId,
    Value<DateTime>? date,
    Value<int>? liveStart,
    Value<int?>? eggsWhole,
    Value<int?>? eggsCracked,
    Value<double?>? feedKg,
    Value<int?>? deaths,
    Value<int?>? culls,
    Value<int?>? added,
    Value<String?>? note,
    Value<String>? flags,
    Value<int>? rowid,
  }) {
    return DailyRecordsCompanion(
      id: id ?? this.id,
      farmId: farmId ?? this.farmId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      cohortId: cohortId ?? this.cohortId,
      date: date ?? this.date,
      liveStart: liveStart ?? this.liveStart,
      eggsWhole: eggsWhole ?? this.eggsWhole,
      eggsCracked: eggsCracked ?? this.eggsCracked,
      feedKg: feedKg ?? this.feedKg,
      deaths: deaths ?? this.deaths,
      culls: culls ?? this.culls,
      added: added ?? this.added,
      note: note ?? this.note,
      flags: flags ?? this.flags,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (farmId.present) {
      map['farm_id'] = Variable<String>(farmId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (cohortId.present) {
      map['cohort_id'] = Variable<String>(cohortId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(
        $DailyRecordsTable.$converterdate.toSql(date.value),
      );
    }
    if (liveStart.present) {
      map['live_start'] = Variable<int>(liveStart.value);
    }
    if (eggsWhole.present) {
      map['eggs_whole'] = Variable<int>(eggsWhole.value);
    }
    if (eggsCracked.present) {
      map['eggs_cracked'] = Variable<int>(eggsCracked.value);
    }
    if (feedKg.present) {
      map['feed_kg'] = Variable<double>(feedKg.value);
    }
    if (deaths.present) {
      map['deaths'] = Variable<int>(deaths.value);
    }
    if (culls.present) {
      map['culls'] = Variable<int>(culls.value);
    }
    if (added.present) {
      map['added'] = Variable<int>(added.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (flags.present) {
      map['flags'] = Variable<String>(flags.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyRecordsCompanion(')
          ..write('id: $id, ')
          ..write('farmId: $farmId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('cohortId: $cohortId, ')
          ..write('date: $date, ')
          ..write('liveStart: $liveStart, ')
          ..write('eggsWhole: $eggsWhole, ')
          ..write('eggsCracked: $eggsCracked, ')
          ..write('feedKg: $feedKg, ')
          ..write('deaths: $deaths, ')
          ..write('culls: $culls, ')
          ..write('added: $added, ')
          ..write('note: $note, ')
          ..write('flags: $flags, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EventsTable extends Events with TableInfo<$EventsTable, FarmEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _farmIdMeta = const VerificationMeta('farmId');
  @override
  late final GeneratedColumn<String> farmId = GeneratedColumn<String>(
    'farm_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES farm (id)',
    ),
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cohortIdMeta = const VerificationMeta(
    'cohortId',
  );
  @override
  late final GeneratedColumn<String> cohortId = GeneratedColumn<String>(
    'cohort_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cohort (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> date =
      GeneratedColumn<String>(
        'date',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($EventsTable.$converterdate);
  @override
  late final GeneratedColumnWithTypeConverter<EventType, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<EventType>($EventsTable.$convertertype);
  static const VerificationMeta _detailsJsonMeta = const VerificationMeta(
    'detailsJson',
  );
  @override
  late final GeneratedColumn<String> detailsJson = GeneratedColumn<String>(
    'details_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    farmId,
    createdAt,
    updatedAt,
    deletedAt,
    cohortId,
    date,
    type,
    detailsJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'event';
  @override
  VerificationContext validateIntegrity(
    Insertable<FarmEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('farm_id')) {
      context.handle(
        _farmIdMeta,
        farmId.isAcceptableOrUnknown(data['farm_id']!, _farmIdMeta),
      );
    } else if (isInserting) {
      context.missing(_farmIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('cohort_id')) {
      context.handle(
        _cohortIdMeta,
        cohortId.isAcceptableOrUnknown(data['cohort_id']!, _cohortIdMeta),
      );
    }
    if (data.containsKey('details_json')) {
      context.handle(
        _detailsJsonMeta,
        detailsJson.isAcceptableOrUnknown(
          data['details_json']!,
          _detailsJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FarmEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FarmEvent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      farmId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}farm_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      cohortId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cohort_id'],
      ),
      date: $EventsTable.$converterdate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}date'],
        )!,
      ),
      type: $EventsTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      detailsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}details_json'],
      ),
    );
  }

  @override
  $EventsTable createAlias(String alias) {
    return $EventsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $converterdate =
      const LocalDateConverter();
  static TypeConverter<EventType, String> $convertertype = const CodedConverter(
    EventType.values,
  );
}

class FarmEvent extends DataClass implements Insertable<FarmEvent> {
  final String id;
  final String farmId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String? cohortId;
  final DateTime date;
  final EventType type;
  final String? detailsJson;
  const FarmEvent({
    required this.id,
    required this.farmId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    this.cohortId,
    required this.date,
    required this.type,
    this.detailsJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['farm_id'] = Variable<String>(farmId);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    if (!nullToAbsent || cohortId != null) {
      map['cohort_id'] = Variable<String>(cohortId);
    }
    {
      map['date'] = Variable<String>($EventsTable.$converterdate.toSql(date));
    }
    {
      map['type'] = Variable<String>($EventsTable.$convertertype.toSql(type));
    }
    if (!nullToAbsent || detailsJson != null) {
      map['details_json'] = Variable<String>(detailsJson);
    }
    return map;
  }

  EventsCompanion toCompanion(bool nullToAbsent) {
    return EventsCompanion(
      id: Value(id),
      farmId: Value(farmId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      cohortId: cohortId == null && nullToAbsent
          ? const Value.absent()
          : Value(cohortId),
      date: Value(date),
      type: Value(type),
      detailsJson: detailsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(detailsJson),
    );
  }

  factory FarmEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FarmEvent(
      id: serializer.fromJson<String>(json['id']),
      farmId: serializer.fromJson<String>(json['farmId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      cohortId: serializer.fromJson<String?>(json['cohortId']),
      date: serializer.fromJson<DateTime>(json['date']),
      type: serializer.fromJson<EventType>(json['type']),
      detailsJson: serializer.fromJson<String?>(json['detailsJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'farmId': serializer.toJson<String>(farmId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'cohortId': serializer.toJson<String?>(cohortId),
      'date': serializer.toJson<DateTime>(date),
      'type': serializer.toJson<EventType>(type),
      'detailsJson': serializer.toJson<String?>(detailsJson),
    };
  }

  FarmEvent copyWith({
    String? id,
    String? farmId,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    Value<String?> cohortId = const Value.absent(),
    DateTime? date,
    EventType? type,
    Value<String?> detailsJson = const Value.absent(),
  }) => FarmEvent(
    id: id ?? this.id,
    farmId: farmId ?? this.farmId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    cohortId: cohortId.present ? cohortId.value : this.cohortId,
    date: date ?? this.date,
    type: type ?? this.type,
    detailsJson: detailsJson.present ? detailsJson.value : this.detailsJson,
  );
  FarmEvent copyWithCompanion(EventsCompanion data) {
    return FarmEvent(
      id: data.id.present ? data.id.value : this.id,
      farmId: data.farmId.present ? data.farmId.value : this.farmId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      cohortId: data.cohortId.present ? data.cohortId.value : this.cohortId,
      date: data.date.present ? data.date.value : this.date,
      type: data.type.present ? data.type.value : this.type,
      detailsJson: data.detailsJson.present
          ? data.detailsJson.value
          : this.detailsJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FarmEvent(')
          ..write('id: $id, ')
          ..write('farmId: $farmId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('cohortId: $cohortId, ')
          ..write('date: $date, ')
          ..write('type: $type, ')
          ..write('detailsJson: $detailsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    farmId,
    createdAt,
    updatedAt,
    deletedAt,
    cohortId,
    date,
    type,
    detailsJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FarmEvent &&
          other.id == this.id &&
          other.farmId == this.farmId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.cohortId == this.cohortId &&
          other.date == this.date &&
          other.type == this.type &&
          other.detailsJson == this.detailsJson);
}

class EventsCompanion extends UpdateCompanion<FarmEvent> {
  final Value<String> id;
  final Value<String> farmId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String?> cohortId;
  final Value<DateTime> date;
  final Value<EventType> type;
  final Value<String?> detailsJson;
  final Value<int> rowid;
  const EventsCompanion({
    this.id = const Value.absent(),
    this.farmId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.cohortId = const Value.absent(),
    this.date = const Value.absent(),
    this.type = const Value.absent(),
    this.detailsJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EventsCompanion.insert({
    required String id,
    required String farmId,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.cohortId = const Value.absent(),
    required DateTime date,
    required EventType type,
    this.detailsJson = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       farmId = Value(farmId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       date = Value(date),
       type = Value(type);
  static Insertable<FarmEvent> custom({
    Expression<String>? id,
    Expression<String>? farmId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? cohortId,
    Expression<String>? date,
    Expression<String>? type,
    Expression<String>? detailsJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (farmId != null) 'farm_id': farmId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (cohortId != null) 'cohort_id': cohortId,
      if (date != null) 'date': date,
      if (type != null) 'type': type,
      if (detailsJson != null) 'details_json': detailsJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EventsCompanion copyWith({
    Value<String>? id,
    Value<String>? farmId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String?>? cohortId,
    Value<DateTime>? date,
    Value<EventType>? type,
    Value<String?>? detailsJson,
    Value<int>? rowid,
  }) {
    return EventsCompanion(
      id: id ?? this.id,
      farmId: farmId ?? this.farmId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      cohortId: cohortId ?? this.cohortId,
      date: date ?? this.date,
      type: type ?? this.type,
      detailsJson: detailsJson ?? this.detailsJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (farmId.present) {
      map['farm_id'] = Variable<String>(farmId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (cohortId.present) {
      map['cohort_id'] = Variable<String>(cohortId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(
        $EventsTable.$converterdate.toSql(date.value),
      );
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $EventsTable.$convertertype.toSql(type.value),
      );
    }
    if (detailsJson.present) {
      map['details_json'] = Variable<String>(detailsJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EventsCompanion(')
          ..write('id: $id, ')
          ..write('farmId: $farmId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('cohortId: $cohortId, ')
          ..write('date: $date, ')
          ..write('type: $type, ')
          ..write('detailsJson: $detailsJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WeatherDaysTable extends WeatherDays
    with TableInfo<$WeatherDaysTable, WeatherDay> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WeatherDaysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _farmIdMeta = const VerificationMeta('farmId');
  @override
  late final GeneratedColumn<String> farmId = GeneratedColumn<String>(
    'farm_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES farm (id)',
    ),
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> date =
      GeneratedColumn<String>(
        'date',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($WeatherDaysTable.$converterdate);
  static const VerificationMeta _tMaxMeta = const VerificationMeta('tMax');
  @override
  late final GeneratedColumn<double> tMax = GeneratedColumn<double>(
    't_max',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rainMmMeta = const VerificationMeta('rainMm');
  @override
  late final GeneratedColumn<double> rainMm = GeneratedColumn<double>(
    'rain_mm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rhMeanMeta = const VerificationMeta('rhMean');
  @override
  late final GeneratedColumn<double> rhMean = GeneratedColumn<double>(
    'rh_mean',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<WeatherSource, String> source =
      GeneratedColumn<String>(
        'source',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<WeatherSource>($WeatherDaysTable.$convertersource);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, DateTime> fetchedAt =
      GeneratedColumn<DateTime>(
        'fetched_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($WeatherDaysTable.$converterfetchedAt);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    farmId,
    createdAt,
    updatedAt,
    deletedAt,
    date,
    tMax,
    rainMm,
    rhMean,
    source,
    fetchedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'weather_daily';
  @override
  VerificationContext validateIntegrity(
    Insertable<WeatherDay> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('farm_id')) {
      context.handle(
        _farmIdMeta,
        farmId.isAcceptableOrUnknown(data['farm_id']!, _farmIdMeta),
      );
    } else if (isInserting) {
      context.missing(_farmIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('t_max')) {
      context.handle(
        _tMaxMeta,
        tMax.isAcceptableOrUnknown(data['t_max']!, _tMaxMeta),
      );
    }
    if (data.containsKey('rain_mm')) {
      context.handle(
        _rainMmMeta,
        rainMm.isAcceptableOrUnknown(data['rain_mm']!, _rainMmMeta),
      );
    }
    if (data.containsKey('rh_mean')) {
      context.handle(
        _rhMeanMeta,
        rhMean.isAcceptableOrUnknown(data['rh_mean']!, _rhMeanMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WeatherDay map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WeatherDay(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      farmId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}farm_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      date: $WeatherDaysTable.$converterdate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}date'],
        )!,
      ),
      tMax: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}t_max'],
      ),
      rainMm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rain_mm'],
      ),
      rhMean: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rh_mean'],
      ),
      source: $WeatherDaysTable.$convertersource.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}source'],
        )!,
      ),
      fetchedAt: $WeatherDaysTable.$converterfetchedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime,
          data['${effectivePrefix}fetched_at'],
        )!,
      ),
    );
  }

  @override
  $WeatherDaysTable createAlias(String alias) {
    return $WeatherDaysTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $converterdate =
      const LocalDateConverter();
  static TypeConverter<WeatherSource, String> $convertersource =
      const CodedConverter(WeatherSource.values);
  static TypeConverter<DateTime, DateTime> $converterfetchedAt =
      const UtcConverter();
}

class WeatherDay extends DataClass implements Insertable<WeatherDay> {
  final String id;
  final String farmId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final DateTime date;
  final double? tMax;
  final double? rainMm;
  final double? rhMean;
  final WeatherSource source;
  final DateTime fetchedAt;
  const WeatherDay({
    required this.id,
    required this.farmId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.date,
    this.tMax,
    this.rainMm,
    this.rhMean,
    required this.source,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['farm_id'] = Variable<String>(farmId);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    {
      map['date'] = Variable<String>(
        $WeatherDaysTable.$converterdate.toSql(date),
      );
    }
    if (!nullToAbsent || tMax != null) {
      map['t_max'] = Variable<double>(tMax);
    }
    if (!nullToAbsent || rainMm != null) {
      map['rain_mm'] = Variable<double>(rainMm);
    }
    if (!nullToAbsent || rhMean != null) {
      map['rh_mean'] = Variable<double>(rhMean);
    }
    {
      map['source'] = Variable<String>(
        $WeatherDaysTable.$convertersource.toSql(source),
      );
    }
    {
      map['fetched_at'] = Variable<DateTime>(
        $WeatherDaysTable.$converterfetchedAt.toSql(fetchedAt),
      );
    }
    return map;
  }

  WeatherDaysCompanion toCompanion(bool nullToAbsent) {
    return WeatherDaysCompanion(
      id: Value(id),
      farmId: Value(farmId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      date: Value(date),
      tMax: tMax == null && nullToAbsent ? const Value.absent() : Value(tMax),
      rainMm: rainMm == null && nullToAbsent
          ? const Value.absent()
          : Value(rainMm),
      rhMean: rhMean == null && nullToAbsent
          ? const Value.absent()
          : Value(rhMean),
      source: Value(source),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory WeatherDay.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WeatherDay(
      id: serializer.fromJson<String>(json['id']),
      farmId: serializer.fromJson<String>(json['farmId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      date: serializer.fromJson<DateTime>(json['date']),
      tMax: serializer.fromJson<double?>(json['tMax']),
      rainMm: serializer.fromJson<double?>(json['rainMm']),
      rhMean: serializer.fromJson<double?>(json['rhMean']),
      source: serializer.fromJson<WeatherSource>(json['source']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'farmId': serializer.toJson<String>(farmId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'date': serializer.toJson<DateTime>(date),
      'tMax': serializer.toJson<double?>(tMax),
      'rainMm': serializer.toJson<double?>(rainMm),
      'rhMean': serializer.toJson<double?>(rhMean),
      'source': serializer.toJson<WeatherSource>(source),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
    };
  }

  WeatherDay copyWith({
    String? id,
    String? farmId,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    DateTime? date,
    Value<double?> tMax = const Value.absent(),
    Value<double?> rainMm = const Value.absent(),
    Value<double?> rhMean = const Value.absent(),
    WeatherSource? source,
    DateTime? fetchedAt,
  }) => WeatherDay(
    id: id ?? this.id,
    farmId: farmId ?? this.farmId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    date: date ?? this.date,
    tMax: tMax.present ? tMax.value : this.tMax,
    rainMm: rainMm.present ? rainMm.value : this.rainMm,
    rhMean: rhMean.present ? rhMean.value : this.rhMean,
    source: source ?? this.source,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
  WeatherDay copyWithCompanion(WeatherDaysCompanion data) {
    return WeatherDay(
      id: data.id.present ? data.id.value : this.id,
      farmId: data.farmId.present ? data.farmId.value : this.farmId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      date: data.date.present ? data.date.value : this.date,
      tMax: data.tMax.present ? data.tMax.value : this.tMax,
      rainMm: data.rainMm.present ? data.rainMm.value : this.rainMm,
      rhMean: data.rhMean.present ? data.rhMean.value : this.rhMean,
      source: data.source.present ? data.source.value : this.source,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WeatherDay(')
          ..write('id: $id, ')
          ..write('farmId: $farmId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('date: $date, ')
          ..write('tMax: $tMax, ')
          ..write('rainMm: $rainMm, ')
          ..write('rhMean: $rhMean, ')
          ..write('source: $source, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    farmId,
    createdAt,
    updatedAt,
    deletedAt,
    date,
    tMax,
    rainMm,
    rhMean,
    source,
    fetchedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WeatherDay &&
          other.id == this.id &&
          other.farmId == this.farmId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.date == this.date &&
          other.tMax == this.tMax &&
          other.rainMm == this.rainMm &&
          other.rhMean == this.rhMean &&
          other.source == this.source &&
          other.fetchedAt == this.fetchedAt);
}

class WeatherDaysCompanion extends UpdateCompanion<WeatherDay> {
  final Value<String> id;
  final Value<String> farmId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<DateTime> date;
  final Value<double?> tMax;
  final Value<double?> rainMm;
  final Value<double?> rhMean;
  final Value<WeatherSource> source;
  final Value<DateTime> fetchedAt;
  final Value<int> rowid;
  const WeatherDaysCompanion({
    this.id = const Value.absent(),
    this.farmId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.date = const Value.absent(),
    this.tMax = const Value.absent(),
    this.rainMm = const Value.absent(),
    this.rhMean = const Value.absent(),
    this.source = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WeatherDaysCompanion.insert({
    required String id,
    required String farmId,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    required DateTime date,
    this.tMax = const Value.absent(),
    this.rainMm = const Value.absent(),
    this.rhMean = const Value.absent(),
    required WeatherSource source,
    required DateTime fetchedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       farmId = Value(farmId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       date = Value(date),
       source = Value(source),
       fetchedAt = Value(fetchedAt);
  static Insertable<WeatherDay> custom({
    Expression<String>? id,
    Expression<String>? farmId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? date,
    Expression<double>? tMax,
    Expression<double>? rainMm,
    Expression<double>? rhMean,
    Expression<String>? source,
    Expression<DateTime>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (farmId != null) 'farm_id': farmId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (date != null) 'date': date,
      if (tMax != null) 't_max': tMax,
      if (rainMm != null) 'rain_mm': rainMm,
      if (rhMean != null) 'rh_mean': rhMean,
      if (source != null) 'source': source,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WeatherDaysCompanion copyWith({
    Value<String>? id,
    Value<String>? farmId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<DateTime>? date,
    Value<double?>? tMax,
    Value<double?>? rainMm,
    Value<double?>? rhMean,
    Value<WeatherSource>? source,
    Value<DateTime>? fetchedAt,
    Value<int>? rowid,
  }) {
    return WeatherDaysCompanion(
      id: id ?? this.id,
      farmId: farmId ?? this.farmId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      date: date ?? this.date,
      tMax: tMax ?? this.tMax,
      rainMm: rainMm ?? this.rainMm,
      rhMean: rhMean ?? this.rhMean,
      source: source ?? this.source,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (farmId.present) {
      map['farm_id'] = Variable<String>(farmId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(
        $WeatherDaysTable.$converterdate.toSql(date.value),
      );
    }
    if (tMax.present) {
      map['t_max'] = Variable<double>(tMax.value);
    }
    if (rainMm.present) {
      map['rain_mm'] = Variable<double>(rainMm.value);
    }
    if (rhMean.present) {
      map['rh_mean'] = Variable<double>(rhMean.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(
        $WeatherDaysTable.$convertersource.toSql(source.value),
      );
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(
        $WeatherDaysTable.$converterfetchedAt.toSql(fetchedAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WeatherDaysCompanion(')
          ..write('id: $id, ')
          ..write('farmId: $farmId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('date: $date, ')
          ..write('tMax: $tMax, ')
          ..write('rainMm: $rainMm, ')
          ..write('rhMean: $rhMean, ')
          ..write('source: $source, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $IndicatorDaysTable extends IndicatorDays
    with TableInfo<$IndicatorDaysTable, IndicatorDay> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $IndicatorDaysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _farmIdMeta = const VerificationMeta('farmId');
  @override
  late final GeneratedColumn<String> farmId = GeneratedColumn<String>(
    'farm_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES farm (id)',
    ),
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cohortIdMeta = const VerificationMeta(
    'cohortId',
  );
  @override
  late final GeneratedColumn<String> cohortId = GeneratedColumn<String>(
    'cohort_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cohort (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> date =
      GeneratedColumn<String>(
        'date',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($IndicatorDaysTable.$converterdate);
  static const VerificationMeta _hdpMeta = const VerificationMeta('hdp');
  @override
  late final GeneratedColumn<double> hdp = GeneratedColumn<double>(
    'hdp',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hdp7Meta = const VerificationMeta('hdp7');
  @override
  late final GeneratedColumn<double> hdp7 = GeneratedColumn<double>(
    'hdp7',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dHdp7Meta = const VerificationMeta('dHdp7');
  @override
  late final GeneratedColumn<double> dHdp7 = GeneratedColumn<double>(
    'd_hdp7',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _crackPct7Meta = const VerificationMeta(
    'crackPct7',
  );
  @override
  late final GeneratedColumn<double> crackPct7 = GeneratedColumn<double>(
    'crack_pct7',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _feedGMeta = const VerificationMeta('feedG');
  @override
  late final GeneratedColumn<double> feedG = GeneratedColumn<double>(
    'feed_g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mort7Meta = const VerificationMeta('mort7');
  @override
  late final GeneratedColumn<double> mort7 = GeneratedColumn<double>(
    'mort7',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ageWkMeta = const VerificationMeta('ageWk');
  @override
  late final GeneratedColumn<int> ageWk = GeneratedColumn<int>(
    'age_wk',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _expectedMeta = const VerificationMeta(
    'expected',
  );
  @override
  late final GeneratedColumn<double> expected = GeneratedColumn<double>(
    'expected',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _residualMeta = const VerificationMeta(
    'residual',
  );
  @override
  late final GeneratedColumn<double> residual = GeneratedColumn<double>(
    'residual',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ewmaMeta = const VerificationMeta('ewma');
  @override
  late final GeneratedColumn<double> ewma = GeneratedColumn<double>(
    'ewma',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<CohortStatus?, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<CohortStatus?>($IndicatorDaysTable.$converterstatusn);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    farmId,
    createdAt,
    updatedAt,
    deletedAt,
    cohortId,
    date,
    hdp,
    hdp7,
    dHdp7,
    crackPct7,
    feedG,
    mort7,
    ageWk,
    expected,
    residual,
    ewma,
    status,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'indicator_daily';
  @override
  VerificationContext validateIntegrity(
    Insertable<IndicatorDay> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('farm_id')) {
      context.handle(
        _farmIdMeta,
        farmId.isAcceptableOrUnknown(data['farm_id']!, _farmIdMeta),
      );
    } else if (isInserting) {
      context.missing(_farmIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('cohort_id')) {
      context.handle(
        _cohortIdMeta,
        cohortId.isAcceptableOrUnknown(data['cohort_id']!, _cohortIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cohortIdMeta);
    }
    if (data.containsKey('hdp')) {
      context.handle(
        _hdpMeta,
        hdp.isAcceptableOrUnknown(data['hdp']!, _hdpMeta),
      );
    }
    if (data.containsKey('hdp7')) {
      context.handle(
        _hdp7Meta,
        hdp7.isAcceptableOrUnknown(data['hdp7']!, _hdp7Meta),
      );
    }
    if (data.containsKey('d_hdp7')) {
      context.handle(
        _dHdp7Meta,
        dHdp7.isAcceptableOrUnknown(data['d_hdp7']!, _dHdp7Meta),
      );
    }
    if (data.containsKey('crack_pct7')) {
      context.handle(
        _crackPct7Meta,
        crackPct7.isAcceptableOrUnknown(data['crack_pct7']!, _crackPct7Meta),
      );
    }
    if (data.containsKey('feed_g')) {
      context.handle(
        _feedGMeta,
        feedG.isAcceptableOrUnknown(data['feed_g']!, _feedGMeta),
      );
    }
    if (data.containsKey('mort7')) {
      context.handle(
        _mort7Meta,
        mort7.isAcceptableOrUnknown(data['mort7']!, _mort7Meta),
      );
    }
    if (data.containsKey('age_wk')) {
      context.handle(
        _ageWkMeta,
        ageWk.isAcceptableOrUnknown(data['age_wk']!, _ageWkMeta),
      );
    }
    if (data.containsKey('expected')) {
      context.handle(
        _expectedMeta,
        expected.isAcceptableOrUnknown(data['expected']!, _expectedMeta),
      );
    }
    if (data.containsKey('residual')) {
      context.handle(
        _residualMeta,
        residual.isAcceptableOrUnknown(data['residual']!, _residualMeta),
      );
    }
    if (data.containsKey('ewma')) {
      context.handle(
        _ewmaMeta,
        ewma.isAcceptableOrUnknown(data['ewma']!, _ewmaMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  IndicatorDay map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return IndicatorDay(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      farmId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}farm_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      cohortId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cohort_id'],
      )!,
      date: $IndicatorDaysTable.$converterdate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}date'],
        )!,
      ),
      hdp: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}hdp'],
      ),
      hdp7: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}hdp7'],
      ),
      dHdp7: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}d_hdp7'],
      ),
      crackPct7: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}crack_pct7'],
      ),
      feedG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}feed_g'],
      ),
      mort7: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}mort7'],
      ),
      ageWk: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}age_wk'],
      ),
      expected: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}expected'],
      ),
      residual: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}residual'],
      ),
      ewma: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}ewma'],
      ),
      status: $IndicatorDaysTable.$converterstatusn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        ),
      ),
    );
  }

  @override
  $IndicatorDaysTable createAlias(String alias) {
    return $IndicatorDaysTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $converterdate =
      const LocalDateConverter();
  static TypeConverter<CohortStatus, String> $converterstatus =
      const CodedConverter(CohortStatus.values);
  static TypeConverter<CohortStatus?, String?> $converterstatusn =
      NullAwareTypeConverter.wrap($converterstatus);
}

class IndicatorDay extends DataClass implements Insertable<IndicatorDay> {
  final String id;
  final String farmId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String cohortId;
  final DateTime date;
  final double? hdp;
  final double? hdp7;
  final double? dHdp7;
  final double? crackPct7;
  final double? feedG;
  final double? mort7;
  final int? ageWk;
  final double? expected;
  final double? residual;
  final double? ewma;
  final CohortStatus? status;
  const IndicatorDay({
    required this.id,
    required this.farmId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.cohortId,
    required this.date,
    this.hdp,
    this.hdp7,
    this.dHdp7,
    this.crackPct7,
    this.feedG,
    this.mort7,
    this.ageWk,
    this.expected,
    this.residual,
    this.ewma,
    this.status,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['farm_id'] = Variable<String>(farmId);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['cohort_id'] = Variable<String>(cohortId);
    {
      map['date'] = Variable<String>(
        $IndicatorDaysTable.$converterdate.toSql(date),
      );
    }
    if (!nullToAbsent || hdp != null) {
      map['hdp'] = Variable<double>(hdp);
    }
    if (!nullToAbsent || hdp7 != null) {
      map['hdp7'] = Variable<double>(hdp7);
    }
    if (!nullToAbsent || dHdp7 != null) {
      map['d_hdp7'] = Variable<double>(dHdp7);
    }
    if (!nullToAbsent || crackPct7 != null) {
      map['crack_pct7'] = Variable<double>(crackPct7);
    }
    if (!nullToAbsent || feedG != null) {
      map['feed_g'] = Variable<double>(feedG);
    }
    if (!nullToAbsent || mort7 != null) {
      map['mort7'] = Variable<double>(mort7);
    }
    if (!nullToAbsent || ageWk != null) {
      map['age_wk'] = Variable<int>(ageWk);
    }
    if (!nullToAbsent || expected != null) {
      map['expected'] = Variable<double>(expected);
    }
    if (!nullToAbsent || residual != null) {
      map['residual'] = Variable<double>(residual);
    }
    if (!nullToAbsent || ewma != null) {
      map['ewma'] = Variable<double>(ewma);
    }
    if (!nullToAbsent || status != null) {
      map['status'] = Variable<String>(
        $IndicatorDaysTable.$converterstatusn.toSql(status),
      );
    }
    return map;
  }

  IndicatorDaysCompanion toCompanion(bool nullToAbsent) {
    return IndicatorDaysCompanion(
      id: Value(id),
      farmId: Value(farmId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      cohortId: Value(cohortId),
      date: Value(date),
      hdp: hdp == null && nullToAbsent ? const Value.absent() : Value(hdp),
      hdp7: hdp7 == null && nullToAbsent ? const Value.absent() : Value(hdp7),
      dHdp7: dHdp7 == null && nullToAbsent
          ? const Value.absent()
          : Value(dHdp7),
      crackPct7: crackPct7 == null && nullToAbsent
          ? const Value.absent()
          : Value(crackPct7),
      feedG: feedG == null && nullToAbsent
          ? const Value.absent()
          : Value(feedG),
      mort7: mort7 == null && nullToAbsent
          ? const Value.absent()
          : Value(mort7),
      ageWk: ageWk == null && nullToAbsent
          ? const Value.absent()
          : Value(ageWk),
      expected: expected == null && nullToAbsent
          ? const Value.absent()
          : Value(expected),
      residual: residual == null && nullToAbsent
          ? const Value.absent()
          : Value(residual),
      ewma: ewma == null && nullToAbsent ? const Value.absent() : Value(ewma),
      status: status == null && nullToAbsent
          ? const Value.absent()
          : Value(status),
    );
  }

  factory IndicatorDay.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return IndicatorDay(
      id: serializer.fromJson<String>(json['id']),
      farmId: serializer.fromJson<String>(json['farmId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      cohortId: serializer.fromJson<String>(json['cohortId']),
      date: serializer.fromJson<DateTime>(json['date']),
      hdp: serializer.fromJson<double?>(json['hdp']),
      hdp7: serializer.fromJson<double?>(json['hdp7']),
      dHdp7: serializer.fromJson<double?>(json['dHdp7']),
      crackPct7: serializer.fromJson<double?>(json['crackPct7']),
      feedG: serializer.fromJson<double?>(json['feedG']),
      mort7: serializer.fromJson<double?>(json['mort7']),
      ageWk: serializer.fromJson<int?>(json['ageWk']),
      expected: serializer.fromJson<double?>(json['expected']),
      residual: serializer.fromJson<double?>(json['residual']),
      ewma: serializer.fromJson<double?>(json['ewma']),
      status: serializer.fromJson<CohortStatus?>(json['status']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'farmId': serializer.toJson<String>(farmId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'cohortId': serializer.toJson<String>(cohortId),
      'date': serializer.toJson<DateTime>(date),
      'hdp': serializer.toJson<double?>(hdp),
      'hdp7': serializer.toJson<double?>(hdp7),
      'dHdp7': serializer.toJson<double?>(dHdp7),
      'crackPct7': serializer.toJson<double?>(crackPct7),
      'feedG': serializer.toJson<double?>(feedG),
      'mort7': serializer.toJson<double?>(mort7),
      'ageWk': serializer.toJson<int?>(ageWk),
      'expected': serializer.toJson<double?>(expected),
      'residual': serializer.toJson<double?>(residual),
      'ewma': serializer.toJson<double?>(ewma),
      'status': serializer.toJson<CohortStatus?>(status),
    };
  }

  IndicatorDay copyWith({
    String? id,
    String? farmId,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? cohortId,
    DateTime? date,
    Value<double?> hdp = const Value.absent(),
    Value<double?> hdp7 = const Value.absent(),
    Value<double?> dHdp7 = const Value.absent(),
    Value<double?> crackPct7 = const Value.absent(),
    Value<double?> feedG = const Value.absent(),
    Value<double?> mort7 = const Value.absent(),
    Value<int?> ageWk = const Value.absent(),
    Value<double?> expected = const Value.absent(),
    Value<double?> residual = const Value.absent(),
    Value<double?> ewma = const Value.absent(),
    Value<CohortStatus?> status = const Value.absent(),
  }) => IndicatorDay(
    id: id ?? this.id,
    farmId: farmId ?? this.farmId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    cohortId: cohortId ?? this.cohortId,
    date: date ?? this.date,
    hdp: hdp.present ? hdp.value : this.hdp,
    hdp7: hdp7.present ? hdp7.value : this.hdp7,
    dHdp7: dHdp7.present ? dHdp7.value : this.dHdp7,
    crackPct7: crackPct7.present ? crackPct7.value : this.crackPct7,
    feedG: feedG.present ? feedG.value : this.feedG,
    mort7: mort7.present ? mort7.value : this.mort7,
    ageWk: ageWk.present ? ageWk.value : this.ageWk,
    expected: expected.present ? expected.value : this.expected,
    residual: residual.present ? residual.value : this.residual,
    ewma: ewma.present ? ewma.value : this.ewma,
    status: status.present ? status.value : this.status,
  );
  IndicatorDay copyWithCompanion(IndicatorDaysCompanion data) {
    return IndicatorDay(
      id: data.id.present ? data.id.value : this.id,
      farmId: data.farmId.present ? data.farmId.value : this.farmId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      cohortId: data.cohortId.present ? data.cohortId.value : this.cohortId,
      date: data.date.present ? data.date.value : this.date,
      hdp: data.hdp.present ? data.hdp.value : this.hdp,
      hdp7: data.hdp7.present ? data.hdp7.value : this.hdp7,
      dHdp7: data.dHdp7.present ? data.dHdp7.value : this.dHdp7,
      crackPct7: data.crackPct7.present ? data.crackPct7.value : this.crackPct7,
      feedG: data.feedG.present ? data.feedG.value : this.feedG,
      mort7: data.mort7.present ? data.mort7.value : this.mort7,
      ageWk: data.ageWk.present ? data.ageWk.value : this.ageWk,
      expected: data.expected.present ? data.expected.value : this.expected,
      residual: data.residual.present ? data.residual.value : this.residual,
      ewma: data.ewma.present ? data.ewma.value : this.ewma,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('IndicatorDay(')
          ..write('id: $id, ')
          ..write('farmId: $farmId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('cohortId: $cohortId, ')
          ..write('date: $date, ')
          ..write('hdp: $hdp, ')
          ..write('hdp7: $hdp7, ')
          ..write('dHdp7: $dHdp7, ')
          ..write('crackPct7: $crackPct7, ')
          ..write('feedG: $feedG, ')
          ..write('mort7: $mort7, ')
          ..write('ageWk: $ageWk, ')
          ..write('expected: $expected, ')
          ..write('residual: $residual, ')
          ..write('ewma: $ewma, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    farmId,
    createdAt,
    updatedAt,
    deletedAt,
    cohortId,
    date,
    hdp,
    hdp7,
    dHdp7,
    crackPct7,
    feedG,
    mort7,
    ageWk,
    expected,
    residual,
    ewma,
    status,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is IndicatorDay &&
          other.id == this.id &&
          other.farmId == this.farmId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.cohortId == this.cohortId &&
          other.date == this.date &&
          other.hdp == this.hdp &&
          other.hdp7 == this.hdp7 &&
          other.dHdp7 == this.dHdp7 &&
          other.crackPct7 == this.crackPct7 &&
          other.feedG == this.feedG &&
          other.mort7 == this.mort7 &&
          other.ageWk == this.ageWk &&
          other.expected == this.expected &&
          other.residual == this.residual &&
          other.ewma == this.ewma &&
          other.status == this.status);
}

class IndicatorDaysCompanion extends UpdateCompanion<IndicatorDay> {
  final Value<String> id;
  final Value<String> farmId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> cohortId;
  final Value<DateTime> date;
  final Value<double?> hdp;
  final Value<double?> hdp7;
  final Value<double?> dHdp7;
  final Value<double?> crackPct7;
  final Value<double?> feedG;
  final Value<double?> mort7;
  final Value<int?> ageWk;
  final Value<double?> expected;
  final Value<double?> residual;
  final Value<double?> ewma;
  final Value<CohortStatus?> status;
  final Value<int> rowid;
  const IndicatorDaysCompanion({
    this.id = const Value.absent(),
    this.farmId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.cohortId = const Value.absent(),
    this.date = const Value.absent(),
    this.hdp = const Value.absent(),
    this.hdp7 = const Value.absent(),
    this.dHdp7 = const Value.absent(),
    this.crackPct7 = const Value.absent(),
    this.feedG = const Value.absent(),
    this.mort7 = const Value.absent(),
    this.ageWk = const Value.absent(),
    this.expected = const Value.absent(),
    this.residual = const Value.absent(),
    this.ewma = const Value.absent(),
    this.status = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  IndicatorDaysCompanion.insert({
    required String id,
    required String farmId,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    required String cohortId,
    required DateTime date,
    this.hdp = const Value.absent(),
    this.hdp7 = const Value.absent(),
    this.dHdp7 = const Value.absent(),
    this.crackPct7 = const Value.absent(),
    this.feedG = const Value.absent(),
    this.mort7 = const Value.absent(),
    this.ageWk = const Value.absent(),
    this.expected = const Value.absent(),
    this.residual = const Value.absent(),
    this.ewma = const Value.absent(),
    this.status = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       farmId = Value(farmId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       cohortId = Value(cohortId),
       date = Value(date);
  static Insertable<IndicatorDay> custom({
    Expression<String>? id,
    Expression<String>? farmId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? cohortId,
    Expression<String>? date,
    Expression<double>? hdp,
    Expression<double>? hdp7,
    Expression<double>? dHdp7,
    Expression<double>? crackPct7,
    Expression<double>? feedG,
    Expression<double>? mort7,
    Expression<int>? ageWk,
    Expression<double>? expected,
    Expression<double>? residual,
    Expression<double>? ewma,
    Expression<String>? status,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (farmId != null) 'farm_id': farmId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (cohortId != null) 'cohort_id': cohortId,
      if (date != null) 'date': date,
      if (hdp != null) 'hdp': hdp,
      if (hdp7 != null) 'hdp7': hdp7,
      if (dHdp7 != null) 'd_hdp7': dHdp7,
      if (crackPct7 != null) 'crack_pct7': crackPct7,
      if (feedG != null) 'feed_g': feedG,
      if (mort7 != null) 'mort7': mort7,
      if (ageWk != null) 'age_wk': ageWk,
      if (expected != null) 'expected': expected,
      if (residual != null) 'residual': residual,
      if (ewma != null) 'ewma': ewma,
      if (status != null) 'status': status,
      if (rowid != null) 'rowid': rowid,
    });
  }

  IndicatorDaysCompanion copyWith({
    Value<String>? id,
    Value<String>? farmId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? cohortId,
    Value<DateTime>? date,
    Value<double?>? hdp,
    Value<double?>? hdp7,
    Value<double?>? dHdp7,
    Value<double?>? crackPct7,
    Value<double?>? feedG,
    Value<double?>? mort7,
    Value<int?>? ageWk,
    Value<double?>? expected,
    Value<double?>? residual,
    Value<double?>? ewma,
    Value<CohortStatus?>? status,
    Value<int>? rowid,
  }) {
    return IndicatorDaysCompanion(
      id: id ?? this.id,
      farmId: farmId ?? this.farmId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      cohortId: cohortId ?? this.cohortId,
      date: date ?? this.date,
      hdp: hdp ?? this.hdp,
      hdp7: hdp7 ?? this.hdp7,
      dHdp7: dHdp7 ?? this.dHdp7,
      crackPct7: crackPct7 ?? this.crackPct7,
      feedG: feedG ?? this.feedG,
      mort7: mort7 ?? this.mort7,
      ageWk: ageWk ?? this.ageWk,
      expected: expected ?? this.expected,
      residual: residual ?? this.residual,
      ewma: ewma ?? this.ewma,
      status: status ?? this.status,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (farmId.present) {
      map['farm_id'] = Variable<String>(farmId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (cohortId.present) {
      map['cohort_id'] = Variable<String>(cohortId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(
        $IndicatorDaysTable.$converterdate.toSql(date.value),
      );
    }
    if (hdp.present) {
      map['hdp'] = Variable<double>(hdp.value);
    }
    if (hdp7.present) {
      map['hdp7'] = Variable<double>(hdp7.value);
    }
    if (dHdp7.present) {
      map['d_hdp7'] = Variable<double>(dHdp7.value);
    }
    if (crackPct7.present) {
      map['crack_pct7'] = Variable<double>(crackPct7.value);
    }
    if (feedG.present) {
      map['feed_g'] = Variable<double>(feedG.value);
    }
    if (mort7.present) {
      map['mort7'] = Variable<double>(mort7.value);
    }
    if (ageWk.present) {
      map['age_wk'] = Variable<int>(ageWk.value);
    }
    if (expected.present) {
      map['expected'] = Variable<double>(expected.value);
    }
    if (residual.present) {
      map['residual'] = Variable<double>(residual.value);
    }
    if (ewma.present) {
      map['ewma'] = Variable<double>(ewma.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $IndicatorDaysTable.$converterstatusn.toSql(status.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('IndicatorDaysCompanion(')
          ..write('id: $id, ')
          ..write('farmId: $farmId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('cohortId: $cohortId, ')
          ..write('date: $date, ')
          ..write('hdp: $hdp, ')
          ..write('hdp7: $hdp7, ')
          ..write('dHdp7: $dHdp7, ')
          ..write('crackPct7: $crackPct7, ')
          ..write('feedG: $feedG, ')
          ..write('mort7: $mort7, ')
          ..write('ageWk: $ageWk, ')
          ..write('expected: $expected, ')
          ..write('residual: $residual, ')
          ..write('ewma: $ewma, ')
          ..write('status: $status, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ParamSetsTable extends ParamSets
    with TableInfo<$ParamSetsTable, ParamSet> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ParamSetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _farmIdMeta = const VerificationMeta('farmId');
  @override
  late final GeneratedColumn<String> farmId = GeneratedColumn<String>(
    'farm_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES farm (id)',
    ),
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ParamKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ParamKind>($ParamSetsTable.$converterkind);
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jsonMeta = const VerificationMeta('json');
  @override
  late final GeneratedColumn<String> json = GeneratedColumn<String>(
    'json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<bool> active = GeneratedColumn<bool>(
    'active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("active" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _changedByMeta = const VerificationMeta(
    'changedBy',
  );
  @override
  late final GeneratedColumn<String> changedBy = GeneratedColumn<String>(
    'changed_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    farmId,
    createdAt,
    updatedAt,
    deletedAt,
    kind,
    version,
    json,
    active,
    changedBy,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'param_set';
  @override
  VerificationContext validateIntegrity(
    Insertable<ParamSet> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('farm_id')) {
      context.handle(
        _farmIdMeta,
        farmId.isAcceptableOrUnknown(data['farm_id']!, _farmIdMeta),
      );
    } else if (isInserting) {
      context.missing(_farmIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('json')) {
      context.handle(
        _jsonMeta,
        json.isAcceptableOrUnknown(data['json']!, _jsonMeta),
      );
    } else if (isInserting) {
      context.missing(_jsonMeta);
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    }
    if (data.containsKey('changed_by')) {
      context.handle(
        _changedByMeta,
        changedBy.isAcceptableOrUnknown(data['changed_by']!, _changedByMeta),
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
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {farmId, kind, version},
  ];
  @override
  ParamSet map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ParamSet(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      farmId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}farm_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      kind: $ParamSetsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      json: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}json'],
      )!,
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active'],
      )!,
      changedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}changed_by'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $ParamSetsTable createAlias(String alias) {
    return $ParamSetsTable(attachedDatabase, alias);
  }

  static TypeConverter<ParamKind, String> $converterkind = const CodedConverter(
    ParamKind.values,
  );
}

class ParamSet extends DataClass implements Insertable<ParamSet> {
  final String id;
  final String farmId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final ParamKind kind;
  final int version;
  final String json;
  final bool active;
  final String? changedBy;
  final String? note;
  const ParamSet({
    required this.id,
    required this.farmId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.kind,
    required this.version,
    required this.json,
    required this.active,
    this.changedBy,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['farm_id'] = Variable<String>(farmId);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    {
      map['kind'] = Variable<String>(
        $ParamSetsTable.$converterkind.toSql(kind),
      );
    }
    map['version'] = Variable<int>(version);
    map['json'] = Variable<String>(json);
    map['active'] = Variable<bool>(active);
    if (!nullToAbsent || changedBy != null) {
      map['changed_by'] = Variable<String>(changedBy);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  ParamSetsCompanion toCompanion(bool nullToAbsent) {
    return ParamSetsCompanion(
      id: Value(id),
      farmId: Value(farmId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      kind: Value(kind),
      version: Value(version),
      json: Value(json),
      active: Value(active),
      changedBy: changedBy == null && nullToAbsent
          ? const Value.absent()
          : Value(changedBy),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory ParamSet.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ParamSet(
      id: serializer.fromJson<String>(json['id']),
      farmId: serializer.fromJson<String>(json['farmId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      kind: serializer.fromJson<ParamKind>(json['kind']),
      version: serializer.fromJson<int>(json['version']),
      json: serializer.fromJson<String>(json['json']),
      active: serializer.fromJson<bool>(json['active']),
      changedBy: serializer.fromJson<String?>(json['changedBy']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'farmId': serializer.toJson<String>(farmId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'kind': serializer.toJson<ParamKind>(kind),
      'version': serializer.toJson<int>(version),
      'json': serializer.toJson<String>(json),
      'active': serializer.toJson<bool>(active),
      'changedBy': serializer.toJson<String?>(changedBy),
      'note': serializer.toJson<String?>(note),
    };
  }

  ParamSet copyWith({
    String? id,
    String? farmId,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    ParamKind? kind,
    int? version,
    String? json,
    bool? active,
    Value<String?> changedBy = const Value.absent(),
    Value<String?> note = const Value.absent(),
  }) => ParamSet(
    id: id ?? this.id,
    farmId: farmId ?? this.farmId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    kind: kind ?? this.kind,
    version: version ?? this.version,
    json: json ?? this.json,
    active: active ?? this.active,
    changedBy: changedBy.present ? changedBy.value : this.changedBy,
    note: note.present ? note.value : this.note,
  );
  ParamSet copyWithCompanion(ParamSetsCompanion data) {
    return ParamSet(
      id: data.id.present ? data.id.value : this.id,
      farmId: data.farmId.present ? data.farmId.value : this.farmId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      kind: data.kind.present ? data.kind.value : this.kind,
      version: data.version.present ? data.version.value : this.version,
      json: data.json.present ? data.json.value : this.json,
      active: data.active.present ? data.active.value : this.active,
      changedBy: data.changedBy.present ? data.changedBy.value : this.changedBy,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ParamSet(')
          ..write('id: $id, ')
          ..write('farmId: $farmId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('kind: $kind, ')
          ..write('version: $version, ')
          ..write('json: $json, ')
          ..write('active: $active, ')
          ..write('changedBy: $changedBy, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    farmId,
    createdAt,
    updatedAt,
    deletedAt,
    kind,
    version,
    json,
    active,
    changedBy,
    note,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ParamSet &&
          other.id == this.id &&
          other.farmId == this.farmId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.kind == this.kind &&
          other.version == this.version &&
          other.json == this.json &&
          other.active == this.active &&
          other.changedBy == this.changedBy &&
          other.note == this.note);
}

class ParamSetsCompanion extends UpdateCompanion<ParamSet> {
  final Value<String> id;
  final Value<String> farmId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<ParamKind> kind;
  final Value<int> version;
  final Value<String> json;
  final Value<bool> active;
  final Value<String?> changedBy;
  final Value<String?> note;
  final Value<int> rowid;
  const ParamSetsCompanion({
    this.id = const Value.absent(),
    this.farmId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.kind = const Value.absent(),
    this.version = const Value.absent(),
    this.json = const Value.absent(),
    this.active = const Value.absent(),
    this.changedBy = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ParamSetsCompanion.insert({
    required String id,
    required String farmId,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    required ParamKind kind,
    required int version,
    required String json,
    this.active = const Value.absent(),
    this.changedBy = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       farmId = Value(farmId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       kind = Value(kind),
       version = Value(version),
       json = Value(json);
  static Insertable<ParamSet> custom({
    Expression<String>? id,
    Expression<String>? farmId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? kind,
    Expression<int>? version,
    Expression<String>? json,
    Expression<bool>? active,
    Expression<String>? changedBy,
    Expression<String>? note,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (farmId != null) 'farm_id': farmId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (kind != null) 'kind': kind,
      if (version != null) 'version': version,
      if (json != null) 'json': json,
      if (active != null) 'active': active,
      if (changedBy != null) 'changed_by': changedBy,
      if (note != null) 'note': note,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ParamSetsCompanion copyWith({
    Value<String>? id,
    Value<String>? farmId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<ParamKind>? kind,
    Value<int>? version,
    Value<String>? json,
    Value<bool>? active,
    Value<String?>? changedBy,
    Value<String?>? note,
    Value<int>? rowid,
  }) {
    return ParamSetsCompanion(
      id: id ?? this.id,
      farmId: farmId ?? this.farmId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      kind: kind ?? this.kind,
      version: version ?? this.version,
      json: json ?? this.json,
      active: active ?? this.active,
      changedBy: changedBy ?? this.changedBy,
      note: note ?? this.note,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (farmId.present) {
      map['farm_id'] = Variable<String>(farmId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $ParamSetsTable.$converterkind.toSql(kind.value),
      );
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (json.present) {
      map['json'] = Variable<String>(json.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    if (changedBy.present) {
      map['changed_by'] = Variable<String>(changedBy.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ParamSetsCompanion(')
          ..write('id: $id, ')
          ..write('farmId: $farmId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('kind: $kind, ')
          ..write('version: $version, ')
          ..write('json: $json, ')
          ..write('active: $active, ')
          ..write('changedBy: $changedBy, ')
          ..write('note: $note, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AuditEntriesTable extends AuditEntries
    with TableInfo<$AuditEntriesTable, AuditEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AuditEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _farmIdMeta = const VerificationMeta('farmId');
  @override
  late final GeneratedColumn<String> farmId = GeneratedColumn<String>(
    'farm_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES farm (id)',
    ),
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, DateTime> ts =
      GeneratedColumn<DateTime>(
        'ts',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($AuditEntriesTable.$converterts);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _refIdMeta = const VerificationMeta('refId');
  @override
  late final GeneratedColumn<String> refId = GeneratedColumn<String>(
    'ref_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _payloadHashMeta = const VerificationMeta(
    'payloadHash',
  );
  @override
  late final GeneratedColumn<String> payloadHash = GeneratedColumn<String>(
    'payload_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modelMeta = const VerificationMeta('model');
  @override
  late final GeneratedColumn<String> model = GeneratedColumn<String>(
    'model',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _paramVersionMeta = const VerificationMeta(
    'paramVersion',
  );
  @override
  late final GeneratedColumn<String> paramVersion = GeneratedColumn<String>(
    'param_version',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    farmId,
    createdAt,
    updatedAt,
    deletedAt,
    ts,
    kind,
    refId,
    payloadHash,
    model,
    paramVersion,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'audit_log';
  @override
  VerificationContext validateIntegrity(
    Insertable<AuditEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('farm_id')) {
      context.handle(
        _farmIdMeta,
        farmId.isAcceptableOrUnknown(data['farm_id']!, _farmIdMeta),
      );
    } else if (isInserting) {
      context.missing(_farmIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('ref_id')) {
      context.handle(
        _refIdMeta,
        refId.isAcceptableOrUnknown(data['ref_id']!, _refIdMeta),
      );
    }
    if (data.containsKey('payload_hash')) {
      context.handle(
        _payloadHashMeta,
        payloadHash.isAcceptableOrUnknown(
          data['payload_hash']!,
          _payloadHashMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadHashMeta);
    }
    if (data.containsKey('model')) {
      context.handle(
        _modelMeta,
        model.isAcceptableOrUnknown(data['model']!, _modelMeta),
      );
    }
    if (data.containsKey('param_version')) {
      context.handle(
        _paramVersionMeta,
        paramVersion.isAcceptableOrUnknown(
          data['param_version']!,
          _paramVersionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AuditEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AuditEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      farmId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}farm_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      ts: $AuditEntriesTable.$converterts.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime,
          data['${effectivePrefix}ts'],
        )!,
      ),
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      refId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ref_id'],
      ),
      payloadHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_hash'],
      )!,
      model: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model'],
      ),
      paramVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}param_version'],
      ),
    );
  }

  @override
  $AuditEntriesTable createAlias(String alias) {
    return $AuditEntriesTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, DateTime> $converterts = const UtcConverter();
}

class AuditEntry extends DataClass implements Insertable<AuditEntry> {
  final String id;
  final String farmId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final DateTime ts;
  final String kind;
  final String? refId;
  final String payloadHash;
  final String? model;
  final String? paramVersion;
  const AuditEntry({
    required this.id,
    required this.farmId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.ts,
    required this.kind,
    this.refId,
    required this.payloadHash,
    this.model,
    this.paramVersion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['farm_id'] = Variable<String>(farmId);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    {
      map['ts'] = Variable<DateTime>($AuditEntriesTable.$converterts.toSql(ts));
    }
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || refId != null) {
      map['ref_id'] = Variable<String>(refId);
    }
    map['payload_hash'] = Variable<String>(payloadHash);
    if (!nullToAbsent || model != null) {
      map['model'] = Variable<String>(model);
    }
    if (!nullToAbsent || paramVersion != null) {
      map['param_version'] = Variable<String>(paramVersion);
    }
    return map;
  }

  AuditEntriesCompanion toCompanion(bool nullToAbsent) {
    return AuditEntriesCompanion(
      id: Value(id),
      farmId: Value(farmId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      ts: Value(ts),
      kind: Value(kind),
      refId: refId == null && nullToAbsent
          ? const Value.absent()
          : Value(refId),
      payloadHash: Value(payloadHash),
      model: model == null && nullToAbsent
          ? const Value.absent()
          : Value(model),
      paramVersion: paramVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(paramVersion),
    );
  }

  factory AuditEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AuditEntry(
      id: serializer.fromJson<String>(json['id']),
      farmId: serializer.fromJson<String>(json['farmId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      ts: serializer.fromJson<DateTime>(json['ts']),
      kind: serializer.fromJson<String>(json['kind']),
      refId: serializer.fromJson<String?>(json['refId']),
      payloadHash: serializer.fromJson<String>(json['payloadHash']),
      model: serializer.fromJson<String?>(json['model']),
      paramVersion: serializer.fromJson<String?>(json['paramVersion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'farmId': serializer.toJson<String>(farmId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'ts': serializer.toJson<DateTime>(ts),
      'kind': serializer.toJson<String>(kind),
      'refId': serializer.toJson<String?>(refId),
      'payloadHash': serializer.toJson<String>(payloadHash),
      'model': serializer.toJson<String?>(model),
      'paramVersion': serializer.toJson<String?>(paramVersion),
    };
  }

  AuditEntry copyWith({
    String? id,
    String? farmId,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    DateTime? ts,
    String? kind,
    Value<String?> refId = const Value.absent(),
    String? payloadHash,
    Value<String?> model = const Value.absent(),
    Value<String?> paramVersion = const Value.absent(),
  }) => AuditEntry(
    id: id ?? this.id,
    farmId: farmId ?? this.farmId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    ts: ts ?? this.ts,
    kind: kind ?? this.kind,
    refId: refId.present ? refId.value : this.refId,
    payloadHash: payloadHash ?? this.payloadHash,
    model: model.present ? model.value : this.model,
    paramVersion: paramVersion.present ? paramVersion.value : this.paramVersion,
  );
  AuditEntry copyWithCompanion(AuditEntriesCompanion data) {
    return AuditEntry(
      id: data.id.present ? data.id.value : this.id,
      farmId: data.farmId.present ? data.farmId.value : this.farmId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      ts: data.ts.present ? data.ts.value : this.ts,
      kind: data.kind.present ? data.kind.value : this.kind,
      refId: data.refId.present ? data.refId.value : this.refId,
      payloadHash: data.payloadHash.present
          ? data.payloadHash.value
          : this.payloadHash,
      model: data.model.present ? data.model.value : this.model,
      paramVersion: data.paramVersion.present
          ? data.paramVersion.value
          : this.paramVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AuditEntry(')
          ..write('id: $id, ')
          ..write('farmId: $farmId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('ts: $ts, ')
          ..write('kind: $kind, ')
          ..write('refId: $refId, ')
          ..write('payloadHash: $payloadHash, ')
          ..write('model: $model, ')
          ..write('paramVersion: $paramVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    farmId,
    createdAt,
    updatedAt,
    deletedAt,
    ts,
    kind,
    refId,
    payloadHash,
    model,
    paramVersion,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AuditEntry &&
          other.id == this.id &&
          other.farmId == this.farmId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.ts == this.ts &&
          other.kind == this.kind &&
          other.refId == this.refId &&
          other.payloadHash == this.payloadHash &&
          other.model == this.model &&
          other.paramVersion == this.paramVersion);
}

class AuditEntriesCompanion extends UpdateCompanion<AuditEntry> {
  final Value<String> id;
  final Value<String> farmId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<DateTime> ts;
  final Value<String> kind;
  final Value<String?> refId;
  final Value<String> payloadHash;
  final Value<String?> model;
  final Value<String?> paramVersion;
  final Value<int> rowid;
  const AuditEntriesCompanion({
    this.id = const Value.absent(),
    this.farmId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.ts = const Value.absent(),
    this.kind = const Value.absent(),
    this.refId = const Value.absent(),
    this.payloadHash = const Value.absent(),
    this.model = const Value.absent(),
    this.paramVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AuditEntriesCompanion.insert({
    required String id,
    required String farmId,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    required DateTime ts,
    required String kind,
    this.refId = const Value.absent(),
    required String payloadHash,
    this.model = const Value.absent(),
    this.paramVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       farmId = Value(farmId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       ts = Value(ts),
       kind = Value(kind),
       payloadHash = Value(payloadHash);
  static Insertable<AuditEntry> custom({
    Expression<String>? id,
    Expression<String>? farmId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<DateTime>? ts,
    Expression<String>? kind,
    Expression<String>? refId,
    Expression<String>? payloadHash,
    Expression<String>? model,
    Expression<String>? paramVersion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (farmId != null) 'farm_id': farmId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (ts != null) 'ts': ts,
      if (kind != null) 'kind': kind,
      if (refId != null) 'ref_id': refId,
      if (payloadHash != null) 'payload_hash': payloadHash,
      if (model != null) 'model': model,
      if (paramVersion != null) 'param_version': paramVersion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AuditEntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? farmId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<DateTime>? ts,
    Value<String>? kind,
    Value<String?>? refId,
    Value<String>? payloadHash,
    Value<String?>? model,
    Value<String?>? paramVersion,
    Value<int>? rowid,
  }) {
    return AuditEntriesCompanion(
      id: id ?? this.id,
      farmId: farmId ?? this.farmId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      ts: ts ?? this.ts,
      kind: kind ?? this.kind,
      refId: refId ?? this.refId,
      payloadHash: payloadHash ?? this.payloadHash,
      model: model ?? this.model,
      paramVersion: paramVersion ?? this.paramVersion,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (farmId.present) {
      map['farm_id'] = Variable<String>(farmId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (ts.present) {
      map['ts'] = Variable<DateTime>(
        $AuditEntriesTable.$converterts.toSql(ts.value),
      );
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (refId.present) {
      map['ref_id'] = Variable<String>(refId.value);
    }
    if (payloadHash.present) {
      map['payload_hash'] = Variable<String>(payloadHash.value);
    }
    if (model.present) {
      map['model'] = Variable<String>(model.value);
    }
    if (paramVersion.present) {
      map['param_version'] = Variable<String>(paramVersion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AuditEntriesCompanion(')
          ..write('id: $id, ')
          ..write('farmId: $farmId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('ts: $ts, ')
          ..write('kind: $kind, ')
          ..write('refId: $refId, ')
          ..write('payloadHash: $payloadHash, ')
          ..write('model: $model, ')
          ..write('paramVersion: $paramVersion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CasesTable extends Cases with TableInfo<$CasesTable, CaseRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CasesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _farmIdMeta = const VerificationMeta('farmId');
  @override
  late final GeneratedColumn<String> farmId = GeneratedColumn<String>(
    'farm_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES farm (id)',
    ),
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cohortIdMeta = const VerificationMeta(
    'cohortId',
  );
  @override
  late final GeneratedColumn<String> cohortId = GeneratedColumn<String>(
    'cohort_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cohort (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, DateTime> openedAt =
      GeneratedColumn<DateTime>(
        'opened_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($CasesTable.$converteropenedAt);
  @override
  late final GeneratedColumnWithTypeConverter<CaseTrigger, String> trigger =
      GeneratedColumn<String>(
        'trigger',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<CaseTrigger>($CasesTable.$convertertrigger);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> alertDate =
      GeneratedColumn<String>(
        'alert_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($CasesTable.$converteralertDaten);
  @override
  late final GeneratedColumnWithTypeConverter<CaseStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<CaseStatus>($CasesTable.$converterstatus);
  static const VerificationMeta _evidenceJsonMeta = const VerificationMeta(
    'evidenceJson',
  );
  @override
  late final GeneratedColumn<String> evidenceJson = GeneratedColumn<String>(
    'evidence_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _inputsJsonMeta = const VerificationMeta(
    'inputsJson',
  );
  @override
  late final GeneratedColumn<String> inputsJson = GeneratedColumn<String>(
    'inputs_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _posteriorJsonMeta = const VerificationMeta(
    'posteriorJson',
  );
  @override
  late final GeneratedColumn<String> posteriorJson = GeneratedColumn<String>(
    'posterior_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _paramVersionMeta = const VerificationMeta(
    'paramVersion',
  );
  @override
  late final GeneratedColumn<String> paramVersion = GeneratedColumn<String>(
    'param_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _signsJsonMeta = const VerificationMeta(
    'signsJson',
  );
  @override
  late final GeneratedColumn<String> signsJson = GeneratedColumn<String>(
    'signs_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _engineVersionMeta = const VerificationMeta(
    'engineVersion',
  );
  @override
  late final GeneratedColumn<int> engineVersion = GeneratedColumn<int>(
    'engine_version',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    farmId,
    createdAt,
    updatedAt,
    deletedAt,
    cohortId,
    openedAt,
    trigger,
    alertDate,
    status,
    evidenceJson,
    inputsJson,
    posteriorJson,
    paramVersion,
    signsJson,
    engineVersion,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cases';
  @override
  VerificationContext validateIntegrity(
    Insertable<CaseRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('farm_id')) {
      context.handle(
        _farmIdMeta,
        farmId.isAcceptableOrUnknown(data['farm_id']!, _farmIdMeta),
      );
    } else if (isInserting) {
      context.missing(_farmIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('cohort_id')) {
      context.handle(
        _cohortIdMeta,
        cohortId.isAcceptableOrUnknown(data['cohort_id']!, _cohortIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cohortIdMeta);
    }
    if (data.containsKey('evidence_json')) {
      context.handle(
        _evidenceJsonMeta,
        evidenceJson.isAcceptableOrUnknown(
          data['evidence_json']!,
          _evidenceJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_evidenceJsonMeta);
    }
    if (data.containsKey('inputs_json')) {
      context.handle(
        _inputsJsonMeta,
        inputsJson.isAcceptableOrUnknown(data['inputs_json']!, _inputsJsonMeta),
      );
    }
    if (data.containsKey('posterior_json')) {
      context.handle(
        _posteriorJsonMeta,
        posteriorJson.isAcceptableOrUnknown(
          data['posterior_json']!,
          _posteriorJsonMeta,
        ),
      );
    }
    if (data.containsKey('param_version')) {
      context.handle(
        _paramVersionMeta,
        paramVersion.isAcceptableOrUnknown(
          data['param_version']!,
          _paramVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_paramVersionMeta);
    }
    if (data.containsKey('signs_json')) {
      context.handle(
        _signsJsonMeta,
        signsJson.isAcceptableOrUnknown(data['signs_json']!, _signsJsonMeta),
      );
    }
    if (data.containsKey('engine_version')) {
      context.handle(
        _engineVersionMeta,
        engineVersion.isAcceptableOrUnknown(
          data['engine_version']!,
          _engineVersionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CaseRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CaseRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      farmId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}farm_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      cohortId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cohort_id'],
      )!,
      openedAt: $CasesTable.$converteropenedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime,
          data['${effectivePrefix}opened_at'],
        )!,
      ),
      trigger: $CasesTable.$convertertrigger.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}trigger'],
        )!,
      ),
      alertDate: $CasesTable.$converteralertDaten.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}alert_date'],
        ),
      ),
      status: $CasesTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      evidenceJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}evidence_json'],
      )!,
      inputsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}inputs_json'],
      ),
      posteriorJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}posterior_json'],
      ),
      paramVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}param_version'],
      )!,
      signsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}signs_json'],
      ),
      engineVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}engine_version'],
      ),
    );
  }

  @override
  $CasesTable createAlias(String alias) {
    return $CasesTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, DateTime> $converteropenedAt =
      const UtcConverter();
  static TypeConverter<CaseTrigger, String> $convertertrigger =
      const CodedConverter(CaseTrigger.values);
  static TypeConverter<DateTime, String> $converteralertDate =
      const LocalDateConverter();
  static TypeConverter<DateTime?, String?> $converteralertDaten =
      NullAwareTypeConverter.wrap($converteralertDate);
  static TypeConverter<CaseStatus, String> $converterstatus =
      const CodedConverter(CaseStatus.values);
}

class CaseRecord extends DataClass implements Insertable<CaseRecord> {
  final String id;
  final String farmId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String cohortId;
  final DateTime openedAt;
  final CaseTrigger trigger;
  final DateTime? alertDate;
  final CaseStatus status;
  final String evidenceJson;
  final String? inputsJson;
  final String? posteriorJson;
  final String paramVersion;
  final String? signsJson;
  final int? engineVersion;
  const CaseRecord({
    required this.id,
    required this.farmId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.cohortId,
    required this.openedAt,
    required this.trigger,
    this.alertDate,
    required this.status,
    required this.evidenceJson,
    this.inputsJson,
    this.posteriorJson,
    required this.paramVersion,
    this.signsJson,
    this.engineVersion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['farm_id'] = Variable<String>(farmId);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['cohort_id'] = Variable<String>(cohortId);
    {
      map['opened_at'] = Variable<DateTime>(
        $CasesTable.$converteropenedAt.toSql(openedAt),
      );
    }
    {
      map['trigger'] = Variable<String>(
        $CasesTable.$convertertrigger.toSql(trigger),
      );
    }
    if (!nullToAbsent || alertDate != null) {
      map['alert_date'] = Variable<String>(
        $CasesTable.$converteralertDaten.toSql(alertDate),
      );
    }
    {
      map['status'] = Variable<String>(
        $CasesTable.$converterstatus.toSql(status),
      );
    }
    map['evidence_json'] = Variable<String>(evidenceJson);
    if (!nullToAbsent || inputsJson != null) {
      map['inputs_json'] = Variable<String>(inputsJson);
    }
    if (!nullToAbsent || posteriorJson != null) {
      map['posterior_json'] = Variable<String>(posteriorJson);
    }
    map['param_version'] = Variable<String>(paramVersion);
    if (!nullToAbsent || signsJson != null) {
      map['signs_json'] = Variable<String>(signsJson);
    }
    if (!nullToAbsent || engineVersion != null) {
      map['engine_version'] = Variable<int>(engineVersion);
    }
    return map;
  }

  CasesCompanion toCompanion(bool nullToAbsent) {
    return CasesCompanion(
      id: Value(id),
      farmId: Value(farmId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      cohortId: Value(cohortId),
      openedAt: Value(openedAt),
      trigger: Value(trigger),
      alertDate: alertDate == null && nullToAbsent
          ? const Value.absent()
          : Value(alertDate),
      status: Value(status),
      evidenceJson: Value(evidenceJson),
      inputsJson: inputsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(inputsJson),
      posteriorJson: posteriorJson == null && nullToAbsent
          ? const Value.absent()
          : Value(posteriorJson),
      paramVersion: Value(paramVersion),
      signsJson: signsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(signsJson),
      engineVersion: engineVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(engineVersion),
    );
  }

  factory CaseRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CaseRecord(
      id: serializer.fromJson<String>(json['id']),
      farmId: serializer.fromJson<String>(json['farmId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      cohortId: serializer.fromJson<String>(json['cohortId']),
      openedAt: serializer.fromJson<DateTime>(json['openedAt']),
      trigger: serializer.fromJson<CaseTrigger>(json['trigger']),
      alertDate: serializer.fromJson<DateTime?>(json['alertDate']),
      status: serializer.fromJson<CaseStatus>(json['status']),
      evidenceJson: serializer.fromJson<String>(json['evidenceJson']),
      inputsJson: serializer.fromJson<String?>(json['inputsJson']),
      posteriorJson: serializer.fromJson<String?>(json['posteriorJson']),
      paramVersion: serializer.fromJson<String>(json['paramVersion']),
      signsJson: serializer.fromJson<String?>(json['signsJson']),
      engineVersion: serializer.fromJson<int?>(json['engineVersion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'farmId': serializer.toJson<String>(farmId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'cohortId': serializer.toJson<String>(cohortId),
      'openedAt': serializer.toJson<DateTime>(openedAt),
      'trigger': serializer.toJson<CaseTrigger>(trigger),
      'alertDate': serializer.toJson<DateTime?>(alertDate),
      'status': serializer.toJson<CaseStatus>(status),
      'evidenceJson': serializer.toJson<String>(evidenceJson),
      'inputsJson': serializer.toJson<String?>(inputsJson),
      'posteriorJson': serializer.toJson<String?>(posteriorJson),
      'paramVersion': serializer.toJson<String>(paramVersion),
      'signsJson': serializer.toJson<String?>(signsJson),
      'engineVersion': serializer.toJson<int?>(engineVersion),
    };
  }

  CaseRecord copyWith({
    String? id,
    String? farmId,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? cohortId,
    DateTime? openedAt,
    CaseTrigger? trigger,
    Value<DateTime?> alertDate = const Value.absent(),
    CaseStatus? status,
    String? evidenceJson,
    Value<String?> inputsJson = const Value.absent(),
    Value<String?> posteriorJson = const Value.absent(),
    String? paramVersion,
    Value<String?> signsJson = const Value.absent(),
    Value<int?> engineVersion = const Value.absent(),
  }) => CaseRecord(
    id: id ?? this.id,
    farmId: farmId ?? this.farmId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    cohortId: cohortId ?? this.cohortId,
    openedAt: openedAt ?? this.openedAt,
    trigger: trigger ?? this.trigger,
    alertDate: alertDate.present ? alertDate.value : this.alertDate,
    status: status ?? this.status,
    evidenceJson: evidenceJson ?? this.evidenceJson,
    inputsJson: inputsJson.present ? inputsJson.value : this.inputsJson,
    posteriorJson: posteriorJson.present
        ? posteriorJson.value
        : this.posteriorJson,
    paramVersion: paramVersion ?? this.paramVersion,
    signsJson: signsJson.present ? signsJson.value : this.signsJson,
    engineVersion: engineVersion.present
        ? engineVersion.value
        : this.engineVersion,
  );
  CaseRecord copyWithCompanion(CasesCompanion data) {
    return CaseRecord(
      id: data.id.present ? data.id.value : this.id,
      farmId: data.farmId.present ? data.farmId.value : this.farmId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      cohortId: data.cohortId.present ? data.cohortId.value : this.cohortId,
      openedAt: data.openedAt.present ? data.openedAt.value : this.openedAt,
      trigger: data.trigger.present ? data.trigger.value : this.trigger,
      alertDate: data.alertDate.present ? data.alertDate.value : this.alertDate,
      status: data.status.present ? data.status.value : this.status,
      evidenceJson: data.evidenceJson.present
          ? data.evidenceJson.value
          : this.evidenceJson,
      inputsJson: data.inputsJson.present
          ? data.inputsJson.value
          : this.inputsJson,
      posteriorJson: data.posteriorJson.present
          ? data.posteriorJson.value
          : this.posteriorJson,
      paramVersion: data.paramVersion.present
          ? data.paramVersion.value
          : this.paramVersion,
      signsJson: data.signsJson.present ? data.signsJson.value : this.signsJson,
      engineVersion: data.engineVersion.present
          ? data.engineVersion.value
          : this.engineVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CaseRecord(')
          ..write('id: $id, ')
          ..write('farmId: $farmId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('cohortId: $cohortId, ')
          ..write('openedAt: $openedAt, ')
          ..write('trigger: $trigger, ')
          ..write('alertDate: $alertDate, ')
          ..write('status: $status, ')
          ..write('evidenceJson: $evidenceJson, ')
          ..write('inputsJson: $inputsJson, ')
          ..write('posteriorJson: $posteriorJson, ')
          ..write('paramVersion: $paramVersion, ')
          ..write('signsJson: $signsJson, ')
          ..write('engineVersion: $engineVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    farmId,
    createdAt,
    updatedAt,
    deletedAt,
    cohortId,
    openedAt,
    trigger,
    alertDate,
    status,
    evidenceJson,
    inputsJson,
    posteriorJson,
    paramVersion,
    signsJson,
    engineVersion,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CaseRecord &&
          other.id == this.id &&
          other.farmId == this.farmId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.cohortId == this.cohortId &&
          other.openedAt == this.openedAt &&
          other.trigger == this.trigger &&
          other.alertDate == this.alertDate &&
          other.status == this.status &&
          other.evidenceJson == this.evidenceJson &&
          other.inputsJson == this.inputsJson &&
          other.posteriorJson == this.posteriorJson &&
          other.paramVersion == this.paramVersion &&
          other.signsJson == this.signsJson &&
          other.engineVersion == this.engineVersion);
}

class CasesCompanion extends UpdateCompanion<CaseRecord> {
  final Value<String> id;
  final Value<String> farmId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> cohortId;
  final Value<DateTime> openedAt;
  final Value<CaseTrigger> trigger;
  final Value<DateTime?> alertDate;
  final Value<CaseStatus> status;
  final Value<String> evidenceJson;
  final Value<String?> inputsJson;
  final Value<String?> posteriorJson;
  final Value<String> paramVersion;
  final Value<String?> signsJson;
  final Value<int?> engineVersion;
  final Value<int> rowid;
  const CasesCompanion({
    this.id = const Value.absent(),
    this.farmId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.cohortId = const Value.absent(),
    this.openedAt = const Value.absent(),
    this.trigger = const Value.absent(),
    this.alertDate = const Value.absent(),
    this.status = const Value.absent(),
    this.evidenceJson = const Value.absent(),
    this.inputsJson = const Value.absent(),
    this.posteriorJson = const Value.absent(),
    this.paramVersion = const Value.absent(),
    this.signsJson = const Value.absent(),
    this.engineVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CasesCompanion.insert({
    required String id,
    required String farmId,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    required String cohortId,
    required DateTime openedAt,
    required CaseTrigger trigger,
    this.alertDate = const Value.absent(),
    required CaseStatus status,
    required String evidenceJson,
    this.inputsJson = const Value.absent(),
    this.posteriorJson = const Value.absent(),
    required String paramVersion,
    this.signsJson = const Value.absent(),
    this.engineVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       farmId = Value(farmId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       cohortId = Value(cohortId),
       openedAt = Value(openedAt),
       trigger = Value(trigger),
       status = Value(status),
       evidenceJson = Value(evidenceJson),
       paramVersion = Value(paramVersion);
  static Insertable<CaseRecord> custom({
    Expression<String>? id,
    Expression<String>? farmId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? cohortId,
    Expression<DateTime>? openedAt,
    Expression<String>? trigger,
    Expression<String>? alertDate,
    Expression<String>? status,
    Expression<String>? evidenceJson,
    Expression<String>? inputsJson,
    Expression<String>? posteriorJson,
    Expression<String>? paramVersion,
    Expression<String>? signsJson,
    Expression<int>? engineVersion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (farmId != null) 'farm_id': farmId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (cohortId != null) 'cohort_id': cohortId,
      if (openedAt != null) 'opened_at': openedAt,
      if (trigger != null) 'trigger': trigger,
      if (alertDate != null) 'alert_date': alertDate,
      if (status != null) 'status': status,
      if (evidenceJson != null) 'evidence_json': evidenceJson,
      if (inputsJson != null) 'inputs_json': inputsJson,
      if (posteriorJson != null) 'posterior_json': posteriorJson,
      if (paramVersion != null) 'param_version': paramVersion,
      if (signsJson != null) 'signs_json': signsJson,
      if (engineVersion != null) 'engine_version': engineVersion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CasesCompanion copyWith({
    Value<String>? id,
    Value<String>? farmId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? cohortId,
    Value<DateTime>? openedAt,
    Value<CaseTrigger>? trigger,
    Value<DateTime?>? alertDate,
    Value<CaseStatus>? status,
    Value<String>? evidenceJson,
    Value<String?>? inputsJson,
    Value<String?>? posteriorJson,
    Value<String>? paramVersion,
    Value<String?>? signsJson,
    Value<int?>? engineVersion,
    Value<int>? rowid,
  }) {
    return CasesCompanion(
      id: id ?? this.id,
      farmId: farmId ?? this.farmId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      cohortId: cohortId ?? this.cohortId,
      openedAt: openedAt ?? this.openedAt,
      trigger: trigger ?? this.trigger,
      alertDate: alertDate ?? this.alertDate,
      status: status ?? this.status,
      evidenceJson: evidenceJson ?? this.evidenceJson,
      inputsJson: inputsJson ?? this.inputsJson,
      posteriorJson: posteriorJson ?? this.posteriorJson,
      paramVersion: paramVersion ?? this.paramVersion,
      signsJson: signsJson ?? this.signsJson,
      engineVersion: engineVersion ?? this.engineVersion,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (farmId.present) {
      map['farm_id'] = Variable<String>(farmId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (cohortId.present) {
      map['cohort_id'] = Variable<String>(cohortId.value);
    }
    if (openedAt.present) {
      map['opened_at'] = Variable<DateTime>(
        $CasesTable.$converteropenedAt.toSql(openedAt.value),
      );
    }
    if (trigger.present) {
      map['trigger'] = Variable<String>(
        $CasesTable.$convertertrigger.toSql(trigger.value),
      );
    }
    if (alertDate.present) {
      map['alert_date'] = Variable<String>(
        $CasesTable.$converteralertDaten.toSql(alertDate.value),
      );
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $CasesTable.$converterstatus.toSql(status.value),
      );
    }
    if (evidenceJson.present) {
      map['evidence_json'] = Variable<String>(evidenceJson.value);
    }
    if (inputsJson.present) {
      map['inputs_json'] = Variable<String>(inputsJson.value);
    }
    if (posteriorJson.present) {
      map['posterior_json'] = Variable<String>(posteriorJson.value);
    }
    if (paramVersion.present) {
      map['param_version'] = Variable<String>(paramVersion.value);
    }
    if (signsJson.present) {
      map['signs_json'] = Variable<String>(signsJson.value);
    }
    if (engineVersion.present) {
      map['engine_version'] = Variable<int>(engineVersion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CasesCompanion(')
          ..write('id: $id, ')
          ..write('farmId: $farmId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('cohortId: $cohortId, ')
          ..write('openedAt: $openedAt, ')
          ..write('trigger: $trigger, ')
          ..write('alertDate: $alertDate, ')
          ..write('status: $status, ')
          ..write('evidenceJson: $evidenceJson, ')
          ..write('inputsJson: $inputsJson, ')
          ..write('posteriorJson: $posteriorJson, ')
          ..write('paramVersion: $paramVersion, ')
          ..write('signsJson: $signsJson, ')
          ..write('engineVersion: $engineVersion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CaseRevisionsTable extends CaseRevisions
    with TableInfo<$CaseRevisionsTable, CaseRevision> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CaseRevisionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _farmIdMeta = const VerificationMeta('farmId');
  @override
  late final GeneratedColumn<String> farmId = GeneratedColumn<String>(
    'farm_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES farm (id)',
    ),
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _caseIdMeta = const VerificationMeta('caseId');
  @override
  late final GeneratedColumn<String> caseId = GeneratedColumn<String>(
    'case_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cases (id)',
    ),
  );
  static const VerificationMeta _inputsJsonMeta = const VerificationMeta(
    'inputsJson',
  );
  @override
  late final GeneratedColumn<String> inputsJson = GeneratedColumn<String>(
    'inputs_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _posteriorJsonMeta = const VerificationMeta(
    'posteriorJson',
  );
  @override
  late final GeneratedColumn<String> posteriorJson = GeneratedColumn<String>(
    'posterior_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _paramVersionMeta = const VerificationMeta(
    'paramVersion',
  );
  @override
  late final GeneratedColumn<String> paramVersion = GeneratedColumn<String>(
    'param_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _engineVersionMeta = const VerificationMeta(
    'engineVersion',
  );
  @override
  late final GeneratedColumn<int> engineVersion = GeneratedColumn<int>(
    'engine_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    farmId,
    createdAt,
    updatedAt,
    deletedAt,
    caseId,
    inputsJson,
    posteriorJson,
    paramVersion,
    engineVersion,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'case_revision';
  @override
  VerificationContext validateIntegrity(
    Insertable<CaseRevision> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('farm_id')) {
      context.handle(
        _farmIdMeta,
        farmId.isAcceptableOrUnknown(data['farm_id']!, _farmIdMeta),
      );
    } else if (isInserting) {
      context.missing(_farmIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('case_id')) {
      context.handle(
        _caseIdMeta,
        caseId.isAcceptableOrUnknown(data['case_id']!, _caseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_caseIdMeta);
    }
    if (data.containsKey('inputs_json')) {
      context.handle(
        _inputsJsonMeta,
        inputsJson.isAcceptableOrUnknown(data['inputs_json']!, _inputsJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_inputsJsonMeta);
    }
    if (data.containsKey('posterior_json')) {
      context.handle(
        _posteriorJsonMeta,
        posteriorJson.isAcceptableOrUnknown(
          data['posterior_json']!,
          _posteriorJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_posteriorJsonMeta);
    }
    if (data.containsKey('param_version')) {
      context.handle(
        _paramVersionMeta,
        paramVersion.isAcceptableOrUnknown(
          data['param_version']!,
          _paramVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_paramVersionMeta);
    }
    if (data.containsKey('engine_version')) {
      context.handle(
        _engineVersionMeta,
        engineVersion.isAcceptableOrUnknown(
          data['engine_version']!,
          _engineVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_engineVersionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CaseRevision map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CaseRevision(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      farmId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}farm_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      caseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}case_id'],
      )!,
      inputsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}inputs_json'],
      )!,
      posteriorJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}posterior_json'],
      )!,
      paramVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}param_version'],
      )!,
      engineVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}engine_version'],
      )!,
    );
  }

  @override
  $CaseRevisionsTable createAlias(String alias) {
    return $CaseRevisionsTable(attachedDatabase, alias);
  }
}

class CaseRevision extends DataClass implements Insertable<CaseRevision> {
  final String id;
  final String farmId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String caseId;
  final String inputsJson;
  final String posteriorJson;
  final String paramVersion;
  final int engineVersion;
  const CaseRevision({
    required this.id,
    required this.farmId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.caseId,
    required this.inputsJson,
    required this.posteriorJson,
    required this.paramVersion,
    required this.engineVersion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['farm_id'] = Variable<String>(farmId);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['case_id'] = Variable<String>(caseId);
    map['inputs_json'] = Variable<String>(inputsJson);
    map['posterior_json'] = Variable<String>(posteriorJson);
    map['param_version'] = Variable<String>(paramVersion);
    map['engine_version'] = Variable<int>(engineVersion);
    return map;
  }

  CaseRevisionsCompanion toCompanion(bool nullToAbsent) {
    return CaseRevisionsCompanion(
      id: Value(id),
      farmId: Value(farmId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      caseId: Value(caseId),
      inputsJson: Value(inputsJson),
      posteriorJson: Value(posteriorJson),
      paramVersion: Value(paramVersion),
      engineVersion: Value(engineVersion),
    );
  }

  factory CaseRevision.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CaseRevision(
      id: serializer.fromJson<String>(json['id']),
      farmId: serializer.fromJson<String>(json['farmId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      caseId: serializer.fromJson<String>(json['caseId']),
      inputsJson: serializer.fromJson<String>(json['inputsJson']),
      posteriorJson: serializer.fromJson<String>(json['posteriorJson']),
      paramVersion: serializer.fromJson<String>(json['paramVersion']),
      engineVersion: serializer.fromJson<int>(json['engineVersion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'farmId': serializer.toJson<String>(farmId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'caseId': serializer.toJson<String>(caseId),
      'inputsJson': serializer.toJson<String>(inputsJson),
      'posteriorJson': serializer.toJson<String>(posteriorJson),
      'paramVersion': serializer.toJson<String>(paramVersion),
      'engineVersion': serializer.toJson<int>(engineVersion),
    };
  }

  CaseRevision copyWith({
    String? id,
    String? farmId,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? caseId,
    String? inputsJson,
    String? posteriorJson,
    String? paramVersion,
    int? engineVersion,
  }) => CaseRevision(
    id: id ?? this.id,
    farmId: farmId ?? this.farmId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    caseId: caseId ?? this.caseId,
    inputsJson: inputsJson ?? this.inputsJson,
    posteriorJson: posteriorJson ?? this.posteriorJson,
    paramVersion: paramVersion ?? this.paramVersion,
    engineVersion: engineVersion ?? this.engineVersion,
  );
  CaseRevision copyWithCompanion(CaseRevisionsCompanion data) {
    return CaseRevision(
      id: data.id.present ? data.id.value : this.id,
      farmId: data.farmId.present ? data.farmId.value : this.farmId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      caseId: data.caseId.present ? data.caseId.value : this.caseId,
      inputsJson: data.inputsJson.present
          ? data.inputsJson.value
          : this.inputsJson,
      posteriorJson: data.posteriorJson.present
          ? data.posteriorJson.value
          : this.posteriorJson,
      paramVersion: data.paramVersion.present
          ? data.paramVersion.value
          : this.paramVersion,
      engineVersion: data.engineVersion.present
          ? data.engineVersion.value
          : this.engineVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CaseRevision(')
          ..write('id: $id, ')
          ..write('farmId: $farmId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('caseId: $caseId, ')
          ..write('inputsJson: $inputsJson, ')
          ..write('posteriorJson: $posteriorJson, ')
          ..write('paramVersion: $paramVersion, ')
          ..write('engineVersion: $engineVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    farmId,
    createdAt,
    updatedAt,
    deletedAt,
    caseId,
    inputsJson,
    posteriorJson,
    paramVersion,
    engineVersion,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CaseRevision &&
          other.id == this.id &&
          other.farmId == this.farmId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.caseId == this.caseId &&
          other.inputsJson == this.inputsJson &&
          other.posteriorJson == this.posteriorJson &&
          other.paramVersion == this.paramVersion &&
          other.engineVersion == this.engineVersion);
}

class CaseRevisionsCompanion extends UpdateCompanion<CaseRevision> {
  final Value<String> id;
  final Value<String> farmId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> caseId;
  final Value<String> inputsJson;
  final Value<String> posteriorJson;
  final Value<String> paramVersion;
  final Value<int> engineVersion;
  final Value<int> rowid;
  const CaseRevisionsCompanion({
    this.id = const Value.absent(),
    this.farmId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.caseId = const Value.absent(),
    this.inputsJson = const Value.absent(),
    this.posteriorJson = const Value.absent(),
    this.paramVersion = const Value.absent(),
    this.engineVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CaseRevisionsCompanion.insert({
    required String id,
    required String farmId,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    required String caseId,
    required String inputsJson,
    required String posteriorJson,
    required String paramVersion,
    required int engineVersion,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       farmId = Value(farmId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       caseId = Value(caseId),
       inputsJson = Value(inputsJson),
       posteriorJson = Value(posteriorJson),
       paramVersion = Value(paramVersion),
       engineVersion = Value(engineVersion);
  static Insertable<CaseRevision> custom({
    Expression<String>? id,
    Expression<String>? farmId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? caseId,
    Expression<String>? inputsJson,
    Expression<String>? posteriorJson,
    Expression<String>? paramVersion,
    Expression<int>? engineVersion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (farmId != null) 'farm_id': farmId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (caseId != null) 'case_id': caseId,
      if (inputsJson != null) 'inputs_json': inputsJson,
      if (posteriorJson != null) 'posterior_json': posteriorJson,
      if (paramVersion != null) 'param_version': paramVersion,
      if (engineVersion != null) 'engine_version': engineVersion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CaseRevisionsCompanion copyWith({
    Value<String>? id,
    Value<String>? farmId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? caseId,
    Value<String>? inputsJson,
    Value<String>? posteriorJson,
    Value<String>? paramVersion,
    Value<int>? engineVersion,
    Value<int>? rowid,
  }) {
    return CaseRevisionsCompanion(
      id: id ?? this.id,
      farmId: farmId ?? this.farmId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      caseId: caseId ?? this.caseId,
      inputsJson: inputsJson ?? this.inputsJson,
      posteriorJson: posteriorJson ?? this.posteriorJson,
      paramVersion: paramVersion ?? this.paramVersion,
      engineVersion: engineVersion ?? this.engineVersion,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (farmId.present) {
      map['farm_id'] = Variable<String>(farmId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (caseId.present) {
      map['case_id'] = Variable<String>(caseId.value);
    }
    if (inputsJson.present) {
      map['inputs_json'] = Variable<String>(inputsJson.value);
    }
    if (posteriorJson.present) {
      map['posterior_json'] = Variable<String>(posteriorJson.value);
    }
    if (paramVersion.present) {
      map['param_version'] = Variable<String>(paramVersion.value);
    }
    if (engineVersion.present) {
      map['engine_version'] = Variable<int>(engineVersion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CaseRevisionsCompanion(')
          ..write('id: $id, ')
          ..write('farmId: $farmId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('caseId: $caseId, ')
          ..write('inputsJson: $inputsJson, ')
          ..write('posteriorJson: $posteriorJson, ')
          ..write('paramVersion: $paramVersion, ')
          ..write('engineVersion: $engineVersion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecommendationsTable extends Recommendations
    with TableInfo<$RecommendationsTable, Recommendation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecommendationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _farmIdMeta = const VerificationMeta('farmId');
  @override
  late final GeneratedColumn<String> farmId = GeneratedColumn<String>(
    'farm_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES farm (id)',
    ),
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _caseIdMeta = const VerificationMeta('caseId');
  @override
  late final GeneratedColumn<String> caseId = GeneratedColumn<String>(
    'case_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cases (id)',
    ),
  );
  static const VerificationMeta _rankMeta = const VerificationMeta('rank');
  @override
  late final GeneratedColumn<int> rank = GeneratedColumn<int>(
    'rank',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ActionId, String> actionId =
      GeneratedColumn<String>(
        'action_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ActionId>($RecommendationsTable.$converteractionId);
  static const VerificationMeta _euMeta = const VerificationMeta('eu');
  @override
  late final GeneratedColumn<double> eu = GeneratedColumn<double>(
    'eu',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Confidence?, String> confidence =
      GeneratedColumn<String>(
        'confidence',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Confidence?>($RecommendationsTable.$converterconfidencen);
  static const VerificationMeta _planJsonMeta = const VerificationMeta(
    'planJson',
  );
  @override
  late final GeneratedColumn<String> planJson = GeneratedColumn<String>(
    'plan_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    farmId,
    createdAt,
    updatedAt,
    deletedAt,
    caseId,
    rank,
    actionId,
    eu,
    confidence,
    planJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recommendation';
  @override
  VerificationContext validateIntegrity(
    Insertable<Recommendation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('farm_id')) {
      context.handle(
        _farmIdMeta,
        farmId.isAcceptableOrUnknown(data['farm_id']!, _farmIdMeta),
      );
    } else if (isInserting) {
      context.missing(_farmIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('case_id')) {
      context.handle(
        _caseIdMeta,
        caseId.isAcceptableOrUnknown(data['case_id']!, _caseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_caseIdMeta);
    }
    if (data.containsKey('rank')) {
      context.handle(
        _rankMeta,
        rank.isAcceptableOrUnknown(data['rank']!, _rankMeta),
      );
    } else if (isInserting) {
      context.missing(_rankMeta);
    }
    if (data.containsKey('eu')) {
      context.handle(_euMeta, eu.isAcceptableOrUnknown(data['eu']!, _euMeta));
    }
    if (data.containsKey('plan_json')) {
      context.handle(
        _planJsonMeta,
        planJson.isAcceptableOrUnknown(data['plan_json']!, _planJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_planJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Recommendation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Recommendation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      farmId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}farm_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      caseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}case_id'],
      )!,
      rank: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rank'],
      )!,
      actionId: $RecommendationsTable.$converteractionId.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}action_id'],
        )!,
      ),
      eu: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}eu'],
      ),
      confidence: $RecommendationsTable.$converterconfidencen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}confidence'],
        ),
      ),
      planJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_json'],
      )!,
    );
  }

  @override
  $RecommendationsTable createAlias(String alias) {
    return $RecommendationsTable(attachedDatabase, alias);
  }

  static TypeConverter<ActionId, String> $converteractionId =
      const CodedConverter(ActionId.values);
  static TypeConverter<Confidence, String> $converterconfidence =
      const CodedConverter(Confidence.values);
  static TypeConverter<Confidence?, String?> $converterconfidencen =
      NullAwareTypeConverter.wrap($converterconfidence);
}

class Recommendation extends DataClass implements Insertable<Recommendation> {
  final String id;
  final String farmId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String caseId;
  final int rank;
  final ActionId actionId;
  final double? eu;
  final Confidence? confidence;
  final String planJson;
  const Recommendation({
    required this.id,
    required this.farmId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.caseId,
    required this.rank,
    required this.actionId,
    this.eu,
    this.confidence,
    required this.planJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['farm_id'] = Variable<String>(farmId);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['case_id'] = Variable<String>(caseId);
    map['rank'] = Variable<int>(rank);
    {
      map['action_id'] = Variable<String>(
        $RecommendationsTable.$converteractionId.toSql(actionId),
      );
    }
    if (!nullToAbsent || eu != null) {
      map['eu'] = Variable<double>(eu);
    }
    if (!nullToAbsent || confidence != null) {
      map['confidence'] = Variable<String>(
        $RecommendationsTable.$converterconfidencen.toSql(confidence),
      );
    }
    map['plan_json'] = Variable<String>(planJson);
    return map;
  }

  RecommendationsCompanion toCompanion(bool nullToAbsent) {
    return RecommendationsCompanion(
      id: Value(id),
      farmId: Value(farmId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      caseId: Value(caseId),
      rank: Value(rank),
      actionId: Value(actionId),
      eu: eu == null && nullToAbsent ? const Value.absent() : Value(eu),
      confidence: confidence == null && nullToAbsent
          ? const Value.absent()
          : Value(confidence),
      planJson: Value(planJson),
    );
  }

  factory Recommendation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Recommendation(
      id: serializer.fromJson<String>(json['id']),
      farmId: serializer.fromJson<String>(json['farmId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      caseId: serializer.fromJson<String>(json['caseId']),
      rank: serializer.fromJson<int>(json['rank']),
      actionId: serializer.fromJson<ActionId>(json['actionId']),
      eu: serializer.fromJson<double?>(json['eu']),
      confidence: serializer.fromJson<Confidence?>(json['confidence']),
      planJson: serializer.fromJson<String>(json['planJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'farmId': serializer.toJson<String>(farmId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'caseId': serializer.toJson<String>(caseId),
      'rank': serializer.toJson<int>(rank),
      'actionId': serializer.toJson<ActionId>(actionId),
      'eu': serializer.toJson<double?>(eu),
      'confidence': serializer.toJson<Confidence?>(confidence),
      'planJson': serializer.toJson<String>(planJson),
    };
  }

  Recommendation copyWith({
    String? id,
    String? farmId,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? caseId,
    int? rank,
    ActionId? actionId,
    Value<double?> eu = const Value.absent(),
    Value<Confidence?> confidence = const Value.absent(),
    String? planJson,
  }) => Recommendation(
    id: id ?? this.id,
    farmId: farmId ?? this.farmId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    caseId: caseId ?? this.caseId,
    rank: rank ?? this.rank,
    actionId: actionId ?? this.actionId,
    eu: eu.present ? eu.value : this.eu,
    confidence: confidence.present ? confidence.value : this.confidence,
    planJson: planJson ?? this.planJson,
  );
  Recommendation copyWithCompanion(RecommendationsCompanion data) {
    return Recommendation(
      id: data.id.present ? data.id.value : this.id,
      farmId: data.farmId.present ? data.farmId.value : this.farmId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      caseId: data.caseId.present ? data.caseId.value : this.caseId,
      rank: data.rank.present ? data.rank.value : this.rank,
      actionId: data.actionId.present ? data.actionId.value : this.actionId,
      eu: data.eu.present ? data.eu.value : this.eu,
      confidence: data.confidence.present
          ? data.confidence.value
          : this.confidence,
      planJson: data.planJson.present ? data.planJson.value : this.planJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Recommendation(')
          ..write('id: $id, ')
          ..write('farmId: $farmId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('caseId: $caseId, ')
          ..write('rank: $rank, ')
          ..write('actionId: $actionId, ')
          ..write('eu: $eu, ')
          ..write('confidence: $confidence, ')
          ..write('planJson: $planJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    farmId,
    createdAt,
    updatedAt,
    deletedAt,
    caseId,
    rank,
    actionId,
    eu,
    confidence,
    planJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Recommendation &&
          other.id == this.id &&
          other.farmId == this.farmId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.caseId == this.caseId &&
          other.rank == this.rank &&
          other.actionId == this.actionId &&
          other.eu == this.eu &&
          other.confidence == this.confidence &&
          other.planJson == this.planJson);
}

class RecommendationsCompanion extends UpdateCompanion<Recommendation> {
  final Value<String> id;
  final Value<String> farmId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> caseId;
  final Value<int> rank;
  final Value<ActionId> actionId;
  final Value<double?> eu;
  final Value<Confidence?> confidence;
  final Value<String> planJson;
  final Value<int> rowid;
  const RecommendationsCompanion({
    this.id = const Value.absent(),
    this.farmId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.caseId = const Value.absent(),
    this.rank = const Value.absent(),
    this.actionId = const Value.absent(),
    this.eu = const Value.absent(),
    this.confidence = const Value.absent(),
    this.planJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecommendationsCompanion.insert({
    required String id,
    required String farmId,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    required String caseId,
    required int rank,
    required ActionId actionId,
    this.eu = const Value.absent(),
    this.confidence = const Value.absent(),
    required String planJson,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       farmId = Value(farmId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       caseId = Value(caseId),
       rank = Value(rank),
       actionId = Value(actionId),
       planJson = Value(planJson);
  static Insertable<Recommendation> custom({
    Expression<String>? id,
    Expression<String>? farmId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? caseId,
    Expression<int>? rank,
    Expression<String>? actionId,
    Expression<double>? eu,
    Expression<String>? confidence,
    Expression<String>? planJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (farmId != null) 'farm_id': farmId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (caseId != null) 'case_id': caseId,
      if (rank != null) 'rank': rank,
      if (actionId != null) 'action_id': actionId,
      if (eu != null) 'eu': eu,
      if (confidence != null) 'confidence': confidence,
      if (planJson != null) 'plan_json': planJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecommendationsCompanion copyWith({
    Value<String>? id,
    Value<String>? farmId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? caseId,
    Value<int>? rank,
    Value<ActionId>? actionId,
    Value<double?>? eu,
    Value<Confidence?>? confidence,
    Value<String>? planJson,
    Value<int>? rowid,
  }) {
    return RecommendationsCompanion(
      id: id ?? this.id,
      farmId: farmId ?? this.farmId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      caseId: caseId ?? this.caseId,
      rank: rank ?? this.rank,
      actionId: actionId ?? this.actionId,
      eu: eu ?? this.eu,
      confidence: confidence ?? this.confidence,
      planJson: planJson ?? this.planJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (farmId.present) {
      map['farm_id'] = Variable<String>(farmId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (caseId.present) {
      map['case_id'] = Variable<String>(caseId.value);
    }
    if (rank.present) {
      map['rank'] = Variable<int>(rank.value);
    }
    if (actionId.present) {
      map['action_id'] = Variable<String>(
        $RecommendationsTable.$converteractionId.toSql(actionId.value),
      );
    }
    if (eu.present) {
      map['eu'] = Variable<double>(eu.value);
    }
    if (confidence.present) {
      map['confidence'] = Variable<String>(
        $RecommendationsTable.$converterconfidencen.toSql(confidence.value),
      );
    }
    if (planJson.present) {
      map['plan_json'] = Variable<String>(planJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecommendationsCompanion(')
          ..write('id: $id, ')
          ..write('farmId: $farmId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('caseId: $caseId, ')
          ..write('rank: $rank, ')
          ..write('actionId: $actionId, ')
          ..write('eu: $eu, ')
          ..write('confidence: $confidence, ')
          ..write('planJson: $planJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReferralsTable extends Referrals
    with TableInfo<$ReferralsTable, ReferralRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReferralsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _farmIdMeta = const VerificationMeta('farmId');
  @override
  late final GeneratedColumn<String> farmId = GeneratedColumn<String>(
    'farm_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES farm (id)',
    ),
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _caseIdMeta = const VerificationMeta('caseId');
  @override
  late final GeneratedColumn<String> caseId = GeneratedColumn<String>(
    'case_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cases (id)',
    ),
  );
  static const VerificationMeta _ruleIdsMeta = const VerificationMeta(
    'ruleIds',
  );
  @override
  late final GeneratedColumn<String> ruleIds = GeneratedColumn<String>(
    'rule_ids',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pdfPathMeta = const VerificationMeta(
    'pdfPath',
  );
  @override
  late final GeneratedColumn<String> pdfPath = GeneratedColumn<String>(
    'pdf_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, DateTime> sharedAt =
      GeneratedColumn<DateTime>(
        'shared_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($ReferralsTable.$convertersharedAtn);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    farmId,
    createdAt,
    updatedAt,
    deletedAt,
    caseId,
    ruleIds,
    pdfPath,
    sharedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'referral';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReferralRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('farm_id')) {
      context.handle(
        _farmIdMeta,
        farmId.isAcceptableOrUnknown(data['farm_id']!, _farmIdMeta),
      );
    } else if (isInserting) {
      context.missing(_farmIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('case_id')) {
      context.handle(
        _caseIdMeta,
        caseId.isAcceptableOrUnknown(data['case_id']!, _caseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_caseIdMeta);
    }
    if (data.containsKey('rule_ids')) {
      context.handle(
        _ruleIdsMeta,
        ruleIds.isAcceptableOrUnknown(data['rule_ids']!, _ruleIdsMeta),
      );
    } else if (isInserting) {
      context.missing(_ruleIdsMeta);
    }
    if (data.containsKey('pdf_path')) {
      context.handle(
        _pdfPathMeta,
        pdfPath.isAcceptableOrUnknown(data['pdf_path']!, _pdfPathMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReferralRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReferralRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      farmId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}farm_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      caseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}case_id'],
      )!,
      ruleIds: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rule_ids'],
      )!,
      pdfPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pdf_path'],
      ),
      sharedAt: $ReferralsTable.$convertersharedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime,
          data['${effectivePrefix}shared_at'],
        ),
      ),
    );
  }

  @override
  $ReferralsTable createAlias(String alias) {
    return $ReferralsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, DateTime> $convertersharedAt =
      const UtcConverter();
  static TypeConverter<DateTime?, DateTime?> $convertersharedAtn =
      NullAwareTypeConverter.wrap($convertersharedAt);
}

class ReferralRow extends DataClass implements Insertable<ReferralRow> {
  final String id;
  final String farmId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String caseId;
  final String ruleIds;
  final String? pdfPath;
  final DateTime? sharedAt;
  const ReferralRow({
    required this.id,
    required this.farmId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.caseId,
    required this.ruleIds,
    this.pdfPath,
    this.sharedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['farm_id'] = Variable<String>(farmId);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['case_id'] = Variable<String>(caseId);
    map['rule_ids'] = Variable<String>(ruleIds);
    if (!nullToAbsent || pdfPath != null) {
      map['pdf_path'] = Variable<String>(pdfPath);
    }
    if (!nullToAbsent || sharedAt != null) {
      map['shared_at'] = Variable<DateTime>(
        $ReferralsTable.$convertersharedAtn.toSql(sharedAt),
      );
    }
    return map;
  }

  ReferralsCompanion toCompanion(bool nullToAbsent) {
    return ReferralsCompanion(
      id: Value(id),
      farmId: Value(farmId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      caseId: Value(caseId),
      ruleIds: Value(ruleIds),
      pdfPath: pdfPath == null && nullToAbsent
          ? const Value.absent()
          : Value(pdfPath),
      sharedAt: sharedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(sharedAt),
    );
  }

  factory ReferralRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReferralRow(
      id: serializer.fromJson<String>(json['id']),
      farmId: serializer.fromJson<String>(json['farmId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      caseId: serializer.fromJson<String>(json['caseId']),
      ruleIds: serializer.fromJson<String>(json['ruleIds']),
      pdfPath: serializer.fromJson<String?>(json['pdfPath']),
      sharedAt: serializer.fromJson<DateTime?>(json['sharedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'farmId': serializer.toJson<String>(farmId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'caseId': serializer.toJson<String>(caseId),
      'ruleIds': serializer.toJson<String>(ruleIds),
      'pdfPath': serializer.toJson<String?>(pdfPath),
      'sharedAt': serializer.toJson<DateTime?>(sharedAt),
    };
  }

  ReferralRow copyWith({
    String? id,
    String? farmId,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? caseId,
    String? ruleIds,
    Value<String?> pdfPath = const Value.absent(),
    Value<DateTime?> sharedAt = const Value.absent(),
  }) => ReferralRow(
    id: id ?? this.id,
    farmId: farmId ?? this.farmId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    caseId: caseId ?? this.caseId,
    ruleIds: ruleIds ?? this.ruleIds,
    pdfPath: pdfPath.present ? pdfPath.value : this.pdfPath,
    sharedAt: sharedAt.present ? sharedAt.value : this.sharedAt,
  );
  ReferralRow copyWithCompanion(ReferralsCompanion data) {
    return ReferralRow(
      id: data.id.present ? data.id.value : this.id,
      farmId: data.farmId.present ? data.farmId.value : this.farmId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      caseId: data.caseId.present ? data.caseId.value : this.caseId,
      ruleIds: data.ruleIds.present ? data.ruleIds.value : this.ruleIds,
      pdfPath: data.pdfPath.present ? data.pdfPath.value : this.pdfPath,
      sharedAt: data.sharedAt.present ? data.sharedAt.value : this.sharedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReferralRow(')
          ..write('id: $id, ')
          ..write('farmId: $farmId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('caseId: $caseId, ')
          ..write('ruleIds: $ruleIds, ')
          ..write('pdfPath: $pdfPath, ')
          ..write('sharedAt: $sharedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    farmId,
    createdAt,
    updatedAt,
    deletedAt,
    caseId,
    ruleIds,
    pdfPath,
    sharedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReferralRow &&
          other.id == this.id &&
          other.farmId == this.farmId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.caseId == this.caseId &&
          other.ruleIds == this.ruleIds &&
          other.pdfPath == this.pdfPath &&
          other.sharedAt == this.sharedAt);
}

class ReferralsCompanion extends UpdateCompanion<ReferralRow> {
  final Value<String> id;
  final Value<String> farmId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> caseId;
  final Value<String> ruleIds;
  final Value<String?> pdfPath;
  final Value<DateTime?> sharedAt;
  final Value<int> rowid;
  const ReferralsCompanion({
    this.id = const Value.absent(),
    this.farmId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.caseId = const Value.absent(),
    this.ruleIds = const Value.absent(),
    this.pdfPath = const Value.absent(),
    this.sharedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReferralsCompanion.insert({
    required String id,
    required String farmId,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    required String caseId,
    required String ruleIds,
    this.pdfPath = const Value.absent(),
    this.sharedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       farmId = Value(farmId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       caseId = Value(caseId),
       ruleIds = Value(ruleIds);
  static Insertable<ReferralRow> custom({
    Expression<String>? id,
    Expression<String>? farmId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? caseId,
    Expression<String>? ruleIds,
    Expression<String>? pdfPath,
    Expression<DateTime>? sharedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (farmId != null) 'farm_id': farmId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (caseId != null) 'case_id': caseId,
      if (ruleIds != null) 'rule_ids': ruleIds,
      if (pdfPath != null) 'pdf_path': pdfPath,
      if (sharedAt != null) 'shared_at': sharedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReferralsCompanion copyWith({
    Value<String>? id,
    Value<String>? farmId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? caseId,
    Value<String>? ruleIds,
    Value<String?>? pdfPath,
    Value<DateTime?>? sharedAt,
    Value<int>? rowid,
  }) {
    return ReferralsCompanion(
      id: id ?? this.id,
      farmId: farmId ?? this.farmId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      caseId: caseId ?? this.caseId,
      ruleIds: ruleIds ?? this.ruleIds,
      pdfPath: pdfPath ?? this.pdfPath,
      sharedAt: sharedAt ?? this.sharedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (farmId.present) {
      map['farm_id'] = Variable<String>(farmId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (caseId.present) {
      map['case_id'] = Variable<String>(caseId.value);
    }
    if (ruleIds.present) {
      map['rule_ids'] = Variable<String>(ruleIds.value);
    }
    if (pdfPath.present) {
      map['pdf_path'] = Variable<String>(pdfPath.value);
    }
    if (sharedAt.present) {
      map['shared_at'] = Variable<DateTime>(
        $ReferralsTable.$convertersharedAtn.toSql(sharedAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReferralsCompanion(')
          ..write('id: $id, ')
          ..write('farmId: $farmId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('caseId: $caseId, ')
          ..write('ruleIds: $ruleIds, ')
          ..write('pdfPath: $pdfPath, ')
          ..write('sharedAt: $sharedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DecisionsTable extends Decisions
    with TableInfo<$DecisionsTable, Decision> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DecisionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _farmIdMeta = const VerificationMeta('farmId');
  @override
  late final GeneratedColumn<String> farmId = GeneratedColumn<String>(
    'farm_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES farm (id)',
    ),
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _caseIdMeta = const VerificationMeta('caseId');
  @override
  late final GeneratedColumn<String> caseId = GeneratedColumn<String>(
    'case_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cases (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DecisionChoice, String> choice =
      GeneratedColumn<String>(
        'choice',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DecisionChoice>($DecisionsTable.$converterchoice);
  @override
  late final GeneratedColumnWithTypeConverter<ActionId?, String> actionId =
      GeneratedColumn<String>(
        'action_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<ActionId?>($DecisionsTable.$converteractionIdn);
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, DateTime> decidedAt =
      GeneratedColumn<DateTime>(
        'decided_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($DecisionsTable.$converterdecidedAt);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    farmId,
    createdAt,
    updatedAt,
    deletedAt,
    caseId,
    choice,
    actionId,
    reason,
    decidedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'decision';
  @override
  VerificationContext validateIntegrity(
    Insertable<Decision> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('farm_id')) {
      context.handle(
        _farmIdMeta,
        farmId.isAcceptableOrUnknown(data['farm_id']!, _farmIdMeta),
      );
    } else if (isInserting) {
      context.missing(_farmIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('case_id')) {
      context.handle(
        _caseIdMeta,
        caseId.isAcceptableOrUnknown(data['case_id']!, _caseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_caseIdMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Decision map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Decision(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      farmId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}farm_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      caseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}case_id'],
      )!,
      choice: $DecisionsTable.$converterchoice.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}choice'],
        )!,
      ),
      actionId: $DecisionsTable.$converteractionIdn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}action_id'],
        ),
      ),
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      ),
      decidedAt: $DecisionsTable.$converterdecidedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime,
          data['${effectivePrefix}decided_at'],
        )!,
      ),
    );
  }

  @override
  $DecisionsTable createAlias(String alias) {
    return $DecisionsTable(attachedDatabase, alias);
  }

  static TypeConverter<DecisionChoice, String> $converterchoice =
      const CodedConverter(DecisionChoice.values);
  static TypeConverter<ActionId, String> $converteractionId =
      const CodedConverter(ActionId.values);
  static TypeConverter<ActionId?, String?> $converteractionIdn =
      NullAwareTypeConverter.wrap($converteractionId);
  static TypeConverter<DateTime, DateTime> $converterdecidedAt =
      const UtcConverter();
}

class Decision extends DataClass implements Insertable<Decision> {
  final String id;
  final String farmId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String caseId;
  final DecisionChoice choice;
  final ActionId? actionId;
  final String? reason;
  final DateTime decidedAt;
  const Decision({
    required this.id,
    required this.farmId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.caseId,
    required this.choice,
    this.actionId,
    this.reason,
    required this.decidedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['farm_id'] = Variable<String>(farmId);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['case_id'] = Variable<String>(caseId);
    {
      map['choice'] = Variable<String>(
        $DecisionsTable.$converterchoice.toSql(choice),
      );
    }
    if (!nullToAbsent || actionId != null) {
      map['action_id'] = Variable<String>(
        $DecisionsTable.$converteractionIdn.toSql(actionId),
      );
    }
    if (!nullToAbsent || reason != null) {
      map['reason'] = Variable<String>(reason);
    }
    {
      map['decided_at'] = Variable<DateTime>(
        $DecisionsTable.$converterdecidedAt.toSql(decidedAt),
      );
    }
    return map;
  }

  DecisionsCompanion toCompanion(bool nullToAbsent) {
    return DecisionsCompanion(
      id: Value(id),
      farmId: Value(farmId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      caseId: Value(caseId),
      choice: Value(choice),
      actionId: actionId == null && nullToAbsent
          ? const Value.absent()
          : Value(actionId),
      reason: reason == null && nullToAbsent
          ? const Value.absent()
          : Value(reason),
      decidedAt: Value(decidedAt),
    );
  }

  factory Decision.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Decision(
      id: serializer.fromJson<String>(json['id']),
      farmId: serializer.fromJson<String>(json['farmId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      caseId: serializer.fromJson<String>(json['caseId']),
      choice: serializer.fromJson<DecisionChoice>(json['choice']),
      actionId: serializer.fromJson<ActionId?>(json['actionId']),
      reason: serializer.fromJson<String?>(json['reason']),
      decidedAt: serializer.fromJson<DateTime>(json['decidedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'farmId': serializer.toJson<String>(farmId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'caseId': serializer.toJson<String>(caseId),
      'choice': serializer.toJson<DecisionChoice>(choice),
      'actionId': serializer.toJson<ActionId?>(actionId),
      'reason': serializer.toJson<String?>(reason),
      'decidedAt': serializer.toJson<DateTime>(decidedAt),
    };
  }

  Decision copyWith({
    String? id,
    String? farmId,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? caseId,
    DecisionChoice? choice,
    Value<ActionId?> actionId = const Value.absent(),
    Value<String?> reason = const Value.absent(),
    DateTime? decidedAt,
  }) => Decision(
    id: id ?? this.id,
    farmId: farmId ?? this.farmId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    caseId: caseId ?? this.caseId,
    choice: choice ?? this.choice,
    actionId: actionId.present ? actionId.value : this.actionId,
    reason: reason.present ? reason.value : this.reason,
    decidedAt: decidedAt ?? this.decidedAt,
  );
  Decision copyWithCompanion(DecisionsCompanion data) {
    return Decision(
      id: data.id.present ? data.id.value : this.id,
      farmId: data.farmId.present ? data.farmId.value : this.farmId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      caseId: data.caseId.present ? data.caseId.value : this.caseId,
      choice: data.choice.present ? data.choice.value : this.choice,
      actionId: data.actionId.present ? data.actionId.value : this.actionId,
      reason: data.reason.present ? data.reason.value : this.reason,
      decidedAt: data.decidedAt.present ? data.decidedAt.value : this.decidedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Decision(')
          ..write('id: $id, ')
          ..write('farmId: $farmId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('caseId: $caseId, ')
          ..write('choice: $choice, ')
          ..write('actionId: $actionId, ')
          ..write('reason: $reason, ')
          ..write('decidedAt: $decidedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    farmId,
    createdAt,
    updatedAt,
    deletedAt,
    caseId,
    choice,
    actionId,
    reason,
    decidedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Decision &&
          other.id == this.id &&
          other.farmId == this.farmId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.caseId == this.caseId &&
          other.choice == this.choice &&
          other.actionId == this.actionId &&
          other.reason == this.reason &&
          other.decidedAt == this.decidedAt);
}

class DecisionsCompanion extends UpdateCompanion<Decision> {
  final Value<String> id;
  final Value<String> farmId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> caseId;
  final Value<DecisionChoice> choice;
  final Value<ActionId?> actionId;
  final Value<String?> reason;
  final Value<DateTime> decidedAt;
  final Value<int> rowid;
  const DecisionsCompanion({
    this.id = const Value.absent(),
    this.farmId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.caseId = const Value.absent(),
    this.choice = const Value.absent(),
    this.actionId = const Value.absent(),
    this.reason = const Value.absent(),
    this.decidedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DecisionsCompanion.insert({
    required String id,
    required String farmId,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    required String caseId,
    required DecisionChoice choice,
    this.actionId = const Value.absent(),
    this.reason = const Value.absent(),
    required DateTime decidedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       farmId = Value(farmId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       caseId = Value(caseId),
       choice = Value(choice),
       decidedAt = Value(decidedAt);
  static Insertable<Decision> custom({
    Expression<String>? id,
    Expression<String>? farmId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? caseId,
    Expression<String>? choice,
    Expression<String>? actionId,
    Expression<String>? reason,
    Expression<DateTime>? decidedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (farmId != null) 'farm_id': farmId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (caseId != null) 'case_id': caseId,
      if (choice != null) 'choice': choice,
      if (actionId != null) 'action_id': actionId,
      if (reason != null) 'reason': reason,
      if (decidedAt != null) 'decided_at': decidedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DecisionsCompanion copyWith({
    Value<String>? id,
    Value<String>? farmId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? caseId,
    Value<DecisionChoice>? choice,
    Value<ActionId?>? actionId,
    Value<String?>? reason,
    Value<DateTime>? decidedAt,
    Value<int>? rowid,
  }) {
    return DecisionsCompanion(
      id: id ?? this.id,
      farmId: farmId ?? this.farmId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      caseId: caseId ?? this.caseId,
      choice: choice ?? this.choice,
      actionId: actionId ?? this.actionId,
      reason: reason ?? this.reason,
      decidedAt: decidedAt ?? this.decidedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (farmId.present) {
      map['farm_id'] = Variable<String>(farmId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (caseId.present) {
      map['case_id'] = Variable<String>(caseId.value);
    }
    if (choice.present) {
      map['choice'] = Variable<String>(
        $DecisionsTable.$converterchoice.toSql(choice.value),
      );
    }
    if (actionId.present) {
      map['action_id'] = Variable<String>(
        $DecisionsTable.$converteractionIdn.toSql(actionId.value),
      );
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (decidedAt.present) {
      map['decided_at'] = Variable<DateTime>(
        $DecisionsTable.$converterdecidedAt.toSql(decidedAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DecisionsCompanion(')
          ..write('id: $id, ')
          ..write('farmId: $farmId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('caseId: $caseId, ')
          ..write('choice: $choice, ')
          ..write('actionId: $actionId, ')
          ..write('reason: $reason, ')
          ..write('decidedAt: $decidedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutcomesTable extends Outcomes with TableInfo<$OutcomesTable, Outcome> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutcomesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _farmIdMeta = const VerificationMeta('farmId');
  @override
  late final GeneratedColumn<String> farmId = GeneratedColumn<String>(
    'farm_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES farm (id)',
    ),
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _decisionIdMeta = const VerificationMeta(
    'decisionId',
  );
  @override
  late final GeneratedColumn<String> decisionId = GeneratedColumn<String>(
    'decision_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES decision (id)',
    ),
  );
  static const VerificationMeta _checkDayMeta = const VerificationMeta(
    'checkDay',
  );
  @override
  late final GeneratedColumn<int> checkDay = GeneratedColumn<int>(
    'check_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hdp7BeforeMeta = const VerificationMeta(
    'hdp7Before',
  );
  @override
  late final GeneratedColumn<double> hdp7Before = GeneratedColumn<double>(
    'hdp7_before',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hdp7AfterMeta = const VerificationMeta(
    'hdp7After',
  );
  @override
  late final GeneratedColumn<double> hdp7After = GeneratedColumn<double>(
    'hdp7_after',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _residualDeltaMeta = const VerificationMeta(
    'residualDelta',
  );
  @override
  late final GeneratedColumn<double> residualDelta = GeneratedColumn<double>(
    'residual_delta',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _recoveredMeta = const VerificationMeta(
    'recovered',
  );
  @override
  late final GeneratedColumn<bool> recovered = GeneratedColumn<bool>(
    'recovered',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("recovered" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    farmId,
    createdAt,
    updatedAt,
    deletedAt,
    decisionId,
    checkDay,
    hdp7Before,
    hdp7After,
    residualDelta,
    recovered,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outcome';
  @override
  VerificationContext validateIntegrity(
    Insertable<Outcome> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('farm_id')) {
      context.handle(
        _farmIdMeta,
        farmId.isAcceptableOrUnknown(data['farm_id']!, _farmIdMeta),
      );
    } else if (isInserting) {
      context.missing(_farmIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('decision_id')) {
      context.handle(
        _decisionIdMeta,
        decisionId.isAcceptableOrUnknown(data['decision_id']!, _decisionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_decisionIdMeta);
    }
    if (data.containsKey('check_day')) {
      context.handle(
        _checkDayMeta,
        checkDay.isAcceptableOrUnknown(data['check_day']!, _checkDayMeta),
      );
    } else if (isInserting) {
      context.missing(_checkDayMeta);
    }
    if (data.containsKey('hdp7_before')) {
      context.handle(
        _hdp7BeforeMeta,
        hdp7Before.isAcceptableOrUnknown(data['hdp7_before']!, _hdp7BeforeMeta),
      );
    }
    if (data.containsKey('hdp7_after')) {
      context.handle(
        _hdp7AfterMeta,
        hdp7After.isAcceptableOrUnknown(data['hdp7_after']!, _hdp7AfterMeta),
      );
    }
    if (data.containsKey('residual_delta')) {
      context.handle(
        _residualDeltaMeta,
        residualDelta.isAcceptableOrUnknown(
          data['residual_delta']!,
          _residualDeltaMeta,
        ),
      );
    }
    if (data.containsKey('recovered')) {
      context.handle(
        _recoveredMeta,
        recovered.isAcceptableOrUnknown(data['recovered']!, _recoveredMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Outcome map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Outcome(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      farmId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}farm_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      decisionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}decision_id'],
      )!,
      checkDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}check_day'],
      )!,
      hdp7Before: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}hdp7_before'],
      ),
      hdp7After: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}hdp7_after'],
      ),
      residualDelta: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}residual_delta'],
      ),
      recovered: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}recovered'],
      ),
    );
  }

  @override
  $OutcomesTable createAlias(String alias) {
    return $OutcomesTable(attachedDatabase, alias);
  }
}

class Outcome extends DataClass implements Insertable<Outcome> {
  final String id;
  final String farmId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String decisionId;
  final int checkDay;
  final double? hdp7Before;
  final double? hdp7After;
  final double? residualDelta;
  final bool? recovered;
  const Outcome({
    required this.id,
    required this.farmId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.decisionId,
    required this.checkDay,
    this.hdp7Before,
    this.hdp7After,
    this.residualDelta,
    this.recovered,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['farm_id'] = Variable<String>(farmId);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['decision_id'] = Variable<String>(decisionId);
    map['check_day'] = Variable<int>(checkDay);
    if (!nullToAbsent || hdp7Before != null) {
      map['hdp7_before'] = Variable<double>(hdp7Before);
    }
    if (!nullToAbsent || hdp7After != null) {
      map['hdp7_after'] = Variable<double>(hdp7After);
    }
    if (!nullToAbsent || residualDelta != null) {
      map['residual_delta'] = Variable<double>(residualDelta);
    }
    if (!nullToAbsent || recovered != null) {
      map['recovered'] = Variable<bool>(recovered);
    }
    return map;
  }

  OutcomesCompanion toCompanion(bool nullToAbsent) {
    return OutcomesCompanion(
      id: Value(id),
      farmId: Value(farmId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      decisionId: Value(decisionId),
      checkDay: Value(checkDay),
      hdp7Before: hdp7Before == null && nullToAbsent
          ? const Value.absent()
          : Value(hdp7Before),
      hdp7After: hdp7After == null && nullToAbsent
          ? const Value.absent()
          : Value(hdp7After),
      residualDelta: residualDelta == null && nullToAbsent
          ? const Value.absent()
          : Value(residualDelta),
      recovered: recovered == null && nullToAbsent
          ? const Value.absent()
          : Value(recovered),
    );
  }

  factory Outcome.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Outcome(
      id: serializer.fromJson<String>(json['id']),
      farmId: serializer.fromJson<String>(json['farmId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      decisionId: serializer.fromJson<String>(json['decisionId']),
      checkDay: serializer.fromJson<int>(json['checkDay']),
      hdp7Before: serializer.fromJson<double?>(json['hdp7Before']),
      hdp7After: serializer.fromJson<double?>(json['hdp7After']),
      residualDelta: serializer.fromJson<double?>(json['residualDelta']),
      recovered: serializer.fromJson<bool?>(json['recovered']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'farmId': serializer.toJson<String>(farmId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'decisionId': serializer.toJson<String>(decisionId),
      'checkDay': serializer.toJson<int>(checkDay),
      'hdp7Before': serializer.toJson<double?>(hdp7Before),
      'hdp7After': serializer.toJson<double?>(hdp7After),
      'residualDelta': serializer.toJson<double?>(residualDelta),
      'recovered': serializer.toJson<bool?>(recovered),
    };
  }

  Outcome copyWith({
    String? id,
    String? farmId,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? decisionId,
    int? checkDay,
    Value<double?> hdp7Before = const Value.absent(),
    Value<double?> hdp7After = const Value.absent(),
    Value<double?> residualDelta = const Value.absent(),
    Value<bool?> recovered = const Value.absent(),
  }) => Outcome(
    id: id ?? this.id,
    farmId: farmId ?? this.farmId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    decisionId: decisionId ?? this.decisionId,
    checkDay: checkDay ?? this.checkDay,
    hdp7Before: hdp7Before.present ? hdp7Before.value : this.hdp7Before,
    hdp7After: hdp7After.present ? hdp7After.value : this.hdp7After,
    residualDelta: residualDelta.present
        ? residualDelta.value
        : this.residualDelta,
    recovered: recovered.present ? recovered.value : this.recovered,
  );
  Outcome copyWithCompanion(OutcomesCompanion data) {
    return Outcome(
      id: data.id.present ? data.id.value : this.id,
      farmId: data.farmId.present ? data.farmId.value : this.farmId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      decisionId: data.decisionId.present
          ? data.decisionId.value
          : this.decisionId,
      checkDay: data.checkDay.present ? data.checkDay.value : this.checkDay,
      hdp7Before: data.hdp7Before.present
          ? data.hdp7Before.value
          : this.hdp7Before,
      hdp7After: data.hdp7After.present ? data.hdp7After.value : this.hdp7After,
      residualDelta: data.residualDelta.present
          ? data.residualDelta.value
          : this.residualDelta,
      recovered: data.recovered.present ? data.recovered.value : this.recovered,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Outcome(')
          ..write('id: $id, ')
          ..write('farmId: $farmId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('decisionId: $decisionId, ')
          ..write('checkDay: $checkDay, ')
          ..write('hdp7Before: $hdp7Before, ')
          ..write('hdp7After: $hdp7After, ')
          ..write('residualDelta: $residualDelta, ')
          ..write('recovered: $recovered')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    farmId,
    createdAt,
    updatedAt,
    deletedAt,
    decisionId,
    checkDay,
    hdp7Before,
    hdp7After,
    residualDelta,
    recovered,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Outcome &&
          other.id == this.id &&
          other.farmId == this.farmId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.decisionId == this.decisionId &&
          other.checkDay == this.checkDay &&
          other.hdp7Before == this.hdp7Before &&
          other.hdp7After == this.hdp7After &&
          other.residualDelta == this.residualDelta &&
          other.recovered == this.recovered);
}

class OutcomesCompanion extends UpdateCompanion<Outcome> {
  final Value<String> id;
  final Value<String> farmId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> decisionId;
  final Value<int> checkDay;
  final Value<double?> hdp7Before;
  final Value<double?> hdp7After;
  final Value<double?> residualDelta;
  final Value<bool?> recovered;
  final Value<int> rowid;
  const OutcomesCompanion({
    this.id = const Value.absent(),
    this.farmId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.decisionId = const Value.absent(),
    this.checkDay = const Value.absent(),
    this.hdp7Before = const Value.absent(),
    this.hdp7After = const Value.absent(),
    this.residualDelta = const Value.absent(),
    this.recovered = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OutcomesCompanion.insert({
    required String id,
    required String farmId,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    required String decisionId,
    required int checkDay,
    this.hdp7Before = const Value.absent(),
    this.hdp7After = const Value.absent(),
    this.residualDelta = const Value.absent(),
    this.recovered = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       farmId = Value(farmId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       decisionId = Value(decisionId),
       checkDay = Value(checkDay);
  static Insertable<Outcome> custom({
    Expression<String>? id,
    Expression<String>? farmId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? decisionId,
    Expression<int>? checkDay,
    Expression<double>? hdp7Before,
    Expression<double>? hdp7After,
    Expression<double>? residualDelta,
    Expression<bool>? recovered,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (farmId != null) 'farm_id': farmId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (decisionId != null) 'decision_id': decisionId,
      if (checkDay != null) 'check_day': checkDay,
      if (hdp7Before != null) 'hdp7_before': hdp7Before,
      if (hdp7After != null) 'hdp7_after': hdp7After,
      if (residualDelta != null) 'residual_delta': residualDelta,
      if (recovered != null) 'recovered': recovered,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OutcomesCompanion copyWith({
    Value<String>? id,
    Value<String>? farmId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? decisionId,
    Value<int>? checkDay,
    Value<double?>? hdp7Before,
    Value<double?>? hdp7After,
    Value<double?>? residualDelta,
    Value<bool?>? recovered,
    Value<int>? rowid,
  }) {
    return OutcomesCompanion(
      id: id ?? this.id,
      farmId: farmId ?? this.farmId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      decisionId: decisionId ?? this.decisionId,
      checkDay: checkDay ?? this.checkDay,
      hdp7Before: hdp7Before ?? this.hdp7Before,
      hdp7After: hdp7After ?? this.hdp7After,
      residualDelta: residualDelta ?? this.residualDelta,
      recovered: recovered ?? this.recovered,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (farmId.present) {
      map['farm_id'] = Variable<String>(farmId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (decisionId.present) {
      map['decision_id'] = Variable<String>(decisionId.value);
    }
    if (checkDay.present) {
      map['check_day'] = Variable<int>(checkDay.value);
    }
    if (hdp7Before.present) {
      map['hdp7_before'] = Variable<double>(hdp7Before.value);
    }
    if (hdp7After.present) {
      map['hdp7_after'] = Variable<double>(hdp7After.value);
    }
    if (residualDelta.present) {
      map['residual_delta'] = Variable<double>(residualDelta.value);
    }
    if (recovered.present) {
      map['recovered'] = Variable<bool>(recovered.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutcomesCompanion(')
          ..write('id: $id, ')
          ..write('farmId: $farmId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('decisionId: $decisionId, ')
          ..write('checkDay: $checkDay, ')
          ..write('hdp7Before: $hdp7Before, ')
          ..write('hdp7After: $hdp7After, ')
          ..write('residualDelta: $residualDelta, ')
          ..write('recovered: $recovered, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LearningCountsTable extends LearningCounts
    with TableInfo<$LearningCountsTable, LearningCount> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LearningCountsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _farmIdMeta = const VerificationMeta('farmId');
  @override
  late final GeneratedColumn<String> farmId = GeneratedColumn<String>(
    'farm_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES farm (id)',
    ),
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ActionId, String> actionId =
      GeneratedColumn<String>(
        'action_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ActionId>($LearningCountsTable.$converteractionId);
  @override
  late final GeneratedColumnWithTypeConverter<Cause, String> causeId =
      GeneratedColumn<String>(
        'cause_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Cause>($LearningCountsTable.$convertercauseId);
  static const VerificationMeta _alphaMeta = const VerificationMeta('alpha');
  @override
  late final GeneratedColumn<double> alpha = GeneratedColumn<double>(
    'alpha',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _betaMeta = const VerificationMeta('beta');
  @override
  late final GeneratedColumn<double> beta = GeneratedColumn<double>(
    'beta',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    farmId,
    createdAt,
    updatedAt,
    deletedAt,
    actionId,
    causeId,
    alpha,
    beta,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'learning_count';
  @override
  VerificationContext validateIntegrity(
    Insertable<LearningCount> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('farm_id')) {
      context.handle(
        _farmIdMeta,
        farmId.isAcceptableOrUnknown(data['farm_id']!, _farmIdMeta),
      );
    } else if (isInserting) {
      context.missing(_farmIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('alpha')) {
      context.handle(
        _alphaMeta,
        alpha.isAcceptableOrUnknown(data['alpha']!, _alphaMeta),
      );
    } else if (isInserting) {
      context.missing(_alphaMeta);
    }
    if (data.containsKey('beta')) {
      context.handle(
        _betaMeta,
        beta.isAcceptableOrUnknown(data['beta']!, _betaMeta),
      );
    } else if (isInserting) {
      context.missing(_betaMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LearningCount map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LearningCount(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      farmId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}farm_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      actionId: $LearningCountsTable.$converteractionId.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}action_id'],
        )!,
      ),
      causeId: $LearningCountsTable.$convertercauseId.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}cause_id'],
        )!,
      ),
      alpha: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}alpha'],
      )!,
      beta: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}beta'],
      )!,
    );
  }

  @override
  $LearningCountsTable createAlias(String alias) {
    return $LearningCountsTable(attachedDatabase, alias);
  }

  static TypeConverter<ActionId, String> $converteractionId =
      const CodedConverter(ActionId.values);
  static TypeConverter<Cause, String> $convertercauseId = const CodedConverter(
    Cause.values,
  );
}

class LearningCount extends DataClass implements Insertable<LearningCount> {
  final String id;
  final String farmId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final ActionId actionId;
  final Cause causeId;
  final double alpha;
  final double beta;
  const LearningCount({
    required this.id,
    required this.farmId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.actionId,
    required this.causeId,
    required this.alpha,
    required this.beta,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['farm_id'] = Variable<String>(farmId);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    {
      map['action_id'] = Variable<String>(
        $LearningCountsTable.$converteractionId.toSql(actionId),
      );
    }
    {
      map['cause_id'] = Variable<String>(
        $LearningCountsTable.$convertercauseId.toSql(causeId),
      );
    }
    map['alpha'] = Variable<double>(alpha);
    map['beta'] = Variable<double>(beta);
    return map;
  }

  LearningCountsCompanion toCompanion(bool nullToAbsent) {
    return LearningCountsCompanion(
      id: Value(id),
      farmId: Value(farmId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      actionId: Value(actionId),
      causeId: Value(causeId),
      alpha: Value(alpha),
      beta: Value(beta),
    );
  }

  factory LearningCount.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LearningCount(
      id: serializer.fromJson<String>(json['id']),
      farmId: serializer.fromJson<String>(json['farmId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      actionId: serializer.fromJson<ActionId>(json['actionId']),
      causeId: serializer.fromJson<Cause>(json['causeId']),
      alpha: serializer.fromJson<double>(json['alpha']),
      beta: serializer.fromJson<double>(json['beta']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'farmId': serializer.toJson<String>(farmId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'actionId': serializer.toJson<ActionId>(actionId),
      'causeId': serializer.toJson<Cause>(causeId),
      'alpha': serializer.toJson<double>(alpha),
      'beta': serializer.toJson<double>(beta),
    };
  }

  LearningCount copyWith({
    String? id,
    String? farmId,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    ActionId? actionId,
    Cause? causeId,
    double? alpha,
    double? beta,
  }) => LearningCount(
    id: id ?? this.id,
    farmId: farmId ?? this.farmId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    actionId: actionId ?? this.actionId,
    causeId: causeId ?? this.causeId,
    alpha: alpha ?? this.alpha,
    beta: beta ?? this.beta,
  );
  LearningCount copyWithCompanion(LearningCountsCompanion data) {
    return LearningCount(
      id: data.id.present ? data.id.value : this.id,
      farmId: data.farmId.present ? data.farmId.value : this.farmId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      actionId: data.actionId.present ? data.actionId.value : this.actionId,
      causeId: data.causeId.present ? data.causeId.value : this.causeId,
      alpha: data.alpha.present ? data.alpha.value : this.alpha,
      beta: data.beta.present ? data.beta.value : this.beta,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LearningCount(')
          ..write('id: $id, ')
          ..write('farmId: $farmId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('actionId: $actionId, ')
          ..write('causeId: $causeId, ')
          ..write('alpha: $alpha, ')
          ..write('beta: $beta')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    farmId,
    createdAt,
    updatedAt,
    deletedAt,
    actionId,
    causeId,
    alpha,
    beta,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LearningCount &&
          other.id == this.id &&
          other.farmId == this.farmId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.actionId == this.actionId &&
          other.causeId == this.causeId &&
          other.alpha == this.alpha &&
          other.beta == this.beta);
}

class LearningCountsCompanion extends UpdateCompanion<LearningCount> {
  final Value<String> id;
  final Value<String> farmId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<ActionId> actionId;
  final Value<Cause> causeId;
  final Value<double> alpha;
  final Value<double> beta;
  final Value<int> rowid;
  const LearningCountsCompanion({
    this.id = const Value.absent(),
    this.farmId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.actionId = const Value.absent(),
    this.causeId = const Value.absent(),
    this.alpha = const Value.absent(),
    this.beta = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LearningCountsCompanion.insert({
    required String id,
    required String farmId,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    required ActionId actionId,
    required Cause causeId,
    required double alpha,
    required double beta,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       farmId = Value(farmId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       actionId = Value(actionId),
       causeId = Value(causeId),
       alpha = Value(alpha),
       beta = Value(beta);
  static Insertable<LearningCount> custom({
    Expression<String>? id,
    Expression<String>? farmId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? actionId,
    Expression<String>? causeId,
    Expression<double>? alpha,
    Expression<double>? beta,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (farmId != null) 'farm_id': farmId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (actionId != null) 'action_id': actionId,
      if (causeId != null) 'cause_id': causeId,
      if (alpha != null) 'alpha': alpha,
      if (beta != null) 'beta': beta,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LearningCountsCompanion copyWith({
    Value<String>? id,
    Value<String>? farmId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<ActionId>? actionId,
    Value<Cause>? causeId,
    Value<double>? alpha,
    Value<double>? beta,
    Value<int>? rowid,
  }) {
    return LearningCountsCompanion(
      id: id ?? this.id,
      farmId: farmId ?? this.farmId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      actionId: actionId ?? this.actionId,
      causeId: causeId ?? this.causeId,
      alpha: alpha ?? this.alpha,
      beta: beta ?? this.beta,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (farmId.present) {
      map['farm_id'] = Variable<String>(farmId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (actionId.present) {
      map['action_id'] = Variable<String>(
        $LearningCountsTable.$converteractionId.toSql(actionId.value),
      );
    }
    if (causeId.present) {
      map['cause_id'] = Variable<String>(
        $LearningCountsTable.$convertercauseId.toSql(causeId.value),
      );
    }
    if (alpha.present) {
      map['alpha'] = Variable<double>(alpha.value);
    }
    if (beta.present) {
      map['beta'] = Variable<double>(beta.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LearningCountsCompanion(')
          ..write('id: $id, ')
          ..write('farmId: $farmId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('actionId: $actionId, ')
          ..write('causeId: $causeId, ')
          ..write('alpha: $alpha, ')
          ..write('beta: $beta, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LlmUsagesTable extends LlmUsages
    with TableInfo<$LlmUsagesTable, LlmUsage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LlmUsagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _farmIdMeta = const VerificationMeta('farmId');
  @override
  late final GeneratedColumn<String> farmId = GeneratedColumn<String>(
    'farm_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES farm (id)',
    ),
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> pacificDate =
      GeneratedColumn<String>(
        'pacific_date',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($LlmUsagesTable.$converterpacificDate);
  static const VerificationMeta _modelMeta = const VerificationMeta('model');
  @override
  late final GeneratedColumn<String> model = GeneratedColumn<String>(
    'model',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _callsMeta = const VerificationMeta('calls');
  @override
  late final GeneratedColumn<int> calls = GeneratedColumn<int>(
    'calls',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _tokensInMeta = const VerificationMeta(
    'tokensIn',
  );
  @override
  late final GeneratedColumn<int> tokensIn = GeneratedColumn<int>(
    'tokens_in',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tokensOutMeta = const VerificationMeta(
    'tokensOut',
  );
  @override
  late final GeneratedColumn<int> tokensOut = GeneratedColumn<int>(
    'tokens_out',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _errors429Meta = const VerificationMeta(
    'errors429',
  );
  @override
  late final GeneratedColumn<int> errors429 = GeneratedColumn<int>(
    'errors_429',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    farmId,
    createdAt,
    updatedAt,
    deletedAt,
    pacificDate,
    model,
    calls,
    tokensIn,
    tokensOut,
    errors429,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'llm_usage';
  @override
  VerificationContext validateIntegrity(
    Insertable<LlmUsage> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('farm_id')) {
      context.handle(
        _farmIdMeta,
        farmId.isAcceptableOrUnknown(data['farm_id']!, _farmIdMeta),
      );
    } else if (isInserting) {
      context.missing(_farmIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('model')) {
      context.handle(
        _modelMeta,
        model.isAcceptableOrUnknown(data['model']!, _modelMeta),
      );
    } else if (isInserting) {
      context.missing(_modelMeta);
    }
    if (data.containsKey('calls')) {
      context.handle(
        _callsMeta,
        calls.isAcceptableOrUnknown(data['calls']!, _callsMeta),
      );
    }
    if (data.containsKey('tokens_in')) {
      context.handle(
        _tokensInMeta,
        tokensIn.isAcceptableOrUnknown(data['tokens_in']!, _tokensInMeta),
      );
    }
    if (data.containsKey('tokens_out')) {
      context.handle(
        _tokensOutMeta,
        tokensOut.isAcceptableOrUnknown(data['tokens_out']!, _tokensOutMeta),
      );
    }
    if (data.containsKey('errors_429')) {
      context.handle(
        _errors429Meta,
        errors429.isAcceptableOrUnknown(data['errors_429']!, _errors429Meta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LlmUsage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LlmUsage(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      farmId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}farm_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      pacificDate: $LlmUsagesTable.$converterpacificDate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}pacific_date'],
        )!,
      ),
      model: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model'],
      )!,
      calls: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}calls'],
      )!,
      tokensIn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tokens_in'],
      ),
      tokensOut: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tokens_out'],
      ),
      errors429: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}errors_429'],
      )!,
    );
  }

  @override
  $LlmUsagesTable createAlias(String alias) {
    return $LlmUsagesTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $converterpacificDate =
      const LocalDateConverter();
}

class LlmUsage extends DataClass implements Insertable<LlmUsage> {
  final String id;
  final String farmId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final DateTime pacificDate;
  final String model;
  final int calls;
  final int? tokensIn;
  final int? tokensOut;
  final int errors429;
  const LlmUsage({
    required this.id,
    required this.farmId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.pacificDate,
    required this.model,
    required this.calls,
    this.tokensIn,
    this.tokensOut,
    required this.errors429,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['farm_id'] = Variable<String>(farmId);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    {
      map['pacific_date'] = Variable<String>(
        $LlmUsagesTable.$converterpacificDate.toSql(pacificDate),
      );
    }
    map['model'] = Variable<String>(model);
    map['calls'] = Variable<int>(calls);
    if (!nullToAbsent || tokensIn != null) {
      map['tokens_in'] = Variable<int>(tokensIn);
    }
    if (!nullToAbsent || tokensOut != null) {
      map['tokens_out'] = Variable<int>(tokensOut);
    }
    map['errors_429'] = Variable<int>(errors429);
    return map;
  }

  LlmUsagesCompanion toCompanion(bool nullToAbsent) {
    return LlmUsagesCompanion(
      id: Value(id),
      farmId: Value(farmId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      pacificDate: Value(pacificDate),
      model: Value(model),
      calls: Value(calls),
      tokensIn: tokensIn == null && nullToAbsent
          ? const Value.absent()
          : Value(tokensIn),
      tokensOut: tokensOut == null && nullToAbsent
          ? const Value.absent()
          : Value(tokensOut),
      errors429: Value(errors429),
    );
  }

  factory LlmUsage.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LlmUsage(
      id: serializer.fromJson<String>(json['id']),
      farmId: serializer.fromJson<String>(json['farmId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      pacificDate: serializer.fromJson<DateTime>(json['pacificDate']),
      model: serializer.fromJson<String>(json['model']),
      calls: serializer.fromJson<int>(json['calls']),
      tokensIn: serializer.fromJson<int?>(json['tokensIn']),
      tokensOut: serializer.fromJson<int?>(json['tokensOut']),
      errors429: serializer.fromJson<int>(json['errors429']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'farmId': serializer.toJson<String>(farmId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'pacificDate': serializer.toJson<DateTime>(pacificDate),
      'model': serializer.toJson<String>(model),
      'calls': serializer.toJson<int>(calls),
      'tokensIn': serializer.toJson<int?>(tokensIn),
      'tokensOut': serializer.toJson<int?>(tokensOut),
      'errors429': serializer.toJson<int>(errors429),
    };
  }

  LlmUsage copyWith({
    String? id,
    String? farmId,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    DateTime? pacificDate,
    String? model,
    int? calls,
    Value<int?> tokensIn = const Value.absent(),
    Value<int?> tokensOut = const Value.absent(),
    int? errors429,
  }) => LlmUsage(
    id: id ?? this.id,
    farmId: farmId ?? this.farmId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    pacificDate: pacificDate ?? this.pacificDate,
    model: model ?? this.model,
    calls: calls ?? this.calls,
    tokensIn: tokensIn.present ? tokensIn.value : this.tokensIn,
    tokensOut: tokensOut.present ? tokensOut.value : this.tokensOut,
    errors429: errors429 ?? this.errors429,
  );
  LlmUsage copyWithCompanion(LlmUsagesCompanion data) {
    return LlmUsage(
      id: data.id.present ? data.id.value : this.id,
      farmId: data.farmId.present ? data.farmId.value : this.farmId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      pacificDate: data.pacificDate.present
          ? data.pacificDate.value
          : this.pacificDate,
      model: data.model.present ? data.model.value : this.model,
      calls: data.calls.present ? data.calls.value : this.calls,
      tokensIn: data.tokensIn.present ? data.tokensIn.value : this.tokensIn,
      tokensOut: data.tokensOut.present ? data.tokensOut.value : this.tokensOut,
      errors429: data.errors429.present ? data.errors429.value : this.errors429,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LlmUsage(')
          ..write('id: $id, ')
          ..write('farmId: $farmId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('pacificDate: $pacificDate, ')
          ..write('model: $model, ')
          ..write('calls: $calls, ')
          ..write('tokensIn: $tokensIn, ')
          ..write('tokensOut: $tokensOut, ')
          ..write('errors429: $errors429')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    farmId,
    createdAt,
    updatedAt,
    deletedAt,
    pacificDate,
    model,
    calls,
    tokensIn,
    tokensOut,
    errors429,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LlmUsage &&
          other.id == this.id &&
          other.farmId == this.farmId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.pacificDate == this.pacificDate &&
          other.model == this.model &&
          other.calls == this.calls &&
          other.tokensIn == this.tokensIn &&
          other.tokensOut == this.tokensOut &&
          other.errors429 == this.errors429);
}

class LlmUsagesCompanion extends UpdateCompanion<LlmUsage> {
  final Value<String> id;
  final Value<String> farmId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<DateTime> pacificDate;
  final Value<String> model;
  final Value<int> calls;
  final Value<int?> tokensIn;
  final Value<int?> tokensOut;
  final Value<int> errors429;
  final Value<int> rowid;
  const LlmUsagesCompanion({
    this.id = const Value.absent(),
    this.farmId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.pacificDate = const Value.absent(),
    this.model = const Value.absent(),
    this.calls = const Value.absent(),
    this.tokensIn = const Value.absent(),
    this.tokensOut = const Value.absent(),
    this.errors429 = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LlmUsagesCompanion.insert({
    required String id,
    required String farmId,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    required DateTime pacificDate,
    required String model,
    this.calls = const Value.absent(),
    this.tokensIn = const Value.absent(),
    this.tokensOut = const Value.absent(),
    this.errors429 = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       farmId = Value(farmId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       pacificDate = Value(pacificDate),
       model = Value(model);
  static Insertable<LlmUsage> custom({
    Expression<String>? id,
    Expression<String>? farmId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? pacificDate,
    Expression<String>? model,
    Expression<int>? calls,
    Expression<int>? tokensIn,
    Expression<int>? tokensOut,
    Expression<int>? errors429,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (farmId != null) 'farm_id': farmId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (pacificDate != null) 'pacific_date': pacificDate,
      if (model != null) 'model': model,
      if (calls != null) 'calls': calls,
      if (tokensIn != null) 'tokens_in': tokensIn,
      if (tokensOut != null) 'tokens_out': tokensOut,
      if (errors429 != null) 'errors_429': errors429,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LlmUsagesCompanion copyWith({
    Value<String>? id,
    Value<String>? farmId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<DateTime>? pacificDate,
    Value<String>? model,
    Value<int>? calls,
    Value<int?>? tokensIn,
    Value<int?>? tokensOut,
    Value<int>? errors429,
    Value<int>? rowid,
  }) {
    return LlmUsagesCompanion(
      id: id ?? this.id,
      farmId: farmId ?? this.farmId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      pacificDate: pacificDate ?? this.pacificDate,
      model: model ?? this.model,
      calls: calls ?? this.calls,
      tokensIn: tokensIn ?? this.tokensIn,
      tokensOut: tokensOut ?? this.tokensOut,
      errors429: errors429 ?? this.errors429,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (farmId.present) {
      map['farm_id'] = Variable<String>(farmId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (pacificDate.present) {
      map['pacific_date'] = Variable<String>(
        $LlmUsagesTable.$converterpacificDate.toSql(pacificDate.value),
      );
    }
    if (model.present) {
      map['model'] = Variable<String>(model.value);
    }
    if (calls.present) {
      map['calls'] = Variable<int>(calls.value);
    }
    if (tokensIn.present) {
      map['tokens_in'] = Variable<int>(tokensIn.value);
    }
    if (tokensOut.present) {
      map['tokens_out'] = Variable<int>(tokensOut.value);
    }
    if (errors429.present) {
      map['errors_429'] = Variable<int>(errors429.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LlmUsagesCompanion(')
          ..write('id: $id, ')
          ..write('farmId: $farmId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('pacificDate: $pacificDate, ')
          ..write('model: $model, ')
          ..write('calls: $calls, ')
          ..write('tokensIn: $tokensIn, ')
          ..write('tokensOut: $tokensOut, ')
          ..write('errors429: $errors429, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MessagesTable extends Messages
    with TableInfo<$MessagesTable, ChatMessage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MessagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _farmIdMeta = const VerificationMeta('farmId');
  @override
  late final GeneratedColumn<String> farmId = GeneratedColumn<String>(
    'farm_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES farm (id)',
    ),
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _caseIdMeta = const VerificationMeta('caseId');
  @override
  late final GeneratedColumn<String> caseId = GeneratedColumn<String>(
    'case_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cases (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<MessageRole, String> role =
      GeneratedColumn<String>(
        'role',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<MessageRole>($MessagesTable.$converterrole);
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cohortIdMeta = const VerificationMeta(
    'cohortId',
  );
  @override
  late final GeneratedColumn<String> cohortId = GeneratedColumn<String>(
    'cohort_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cohort (id)',
    ),
  );
  static const VerificationMeta _heldSignsMeta = const VerificationMeta(
    'heldSigns',
  );
  @override
  late final GeneratedColumn<String> heldSigns = GeneratedColumn<String>(
    'held_signs',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, DateTime> releasedAt =
      GeneratedColumn<DateTime>(
        'released_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($MessagesTable.$converterreleasedAtn);
  static const VerificationMeta _llmModelMeta = const VerificationMeta(
    'llmModel',
  );
  @override
  late final GeneratedColumn<String> llmModel = GeneratedColumn<String>(
    'llm_model',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tokensInMeta = const VerificationMeta(
    'tokensIn',
  );
  @override
  late final GeneratedColumn<int> tokensIn = GeneratedColumn<int>(
    'tokens_in',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tokensOutMeta = const VerificationMeta(
    'tokensOut',
  );
  @override
  late final GeneratedColumn<int> tokensOut = GeneratedColumn<int>(
    'tokens_out',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    farmId,
    createdAt,
    updatedAt,
    deletedAt,
    caseId,
    role,
    body,
    cohortId,
    heldSigns,
    releasedAt,
    llmModel,
    tokensIn,
    tokensOut,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'message';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChatMessage> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('farm_id')) {
      context.handle(
        _farmIdMeta,
        farmId.isAcceptableOrUnknown(data['farm_id']!, _farmIdMeta),
      );
    } else if (isInserting) {
      context.missing(_farmIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('case_id')) {
      context.handle(
        _caseIdMeta,
        caseId.isAcceptableOrUnknown(data['case_id']!, _caseIdMeta),
      );
    }
    if (data.containsKey('text')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['text']!, _bodyMeta),
      );
    }
    if (data.containsKey('cohort_id')) {
      context.handle(
        _cohortIdMeta,
        cohortId.isAcceptableOrUnknown(data['cohort_id']!, _cohortIdMeta),
      );
    }
    if (data.containsKey('held_signs')) {
      context.handle(
        _heldSignsMeta,
        heldSigns.isAcceptableOrUnknown(data['held_signs']!, _heldSignsMeta),
      );
    }
    if (data.containsKey('llm_model')) {
      context.handle(
        _llmModelMeta,
        llmModel.isAcceptableOrUnknown(data['llm_model']!, _llmModelMeta),
      );
    }
    if (data.containsKey('tokens_in')) {
      context.handle(
        _tokensInMeta,
        tokensIn.isAcceptableOrUnknown(data['tokens_in']!, _tokensInMeta),
      );
    }
    if (data.containsKey('tokens_out')) {
      context.handle(
        _tokensOutMeta,
        tokensOut.isAcceptableOrUnknown(data['tokens_out']!, _tokensOutMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ChatMessage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChatMessage(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      farmId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}farm_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      caseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}case_id'],
      ),
      role: $MessagesTable.$converterrole.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}role'],
        )!,
      ),
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text'],
      ),
      cohortId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cohort_id'],
      ),
      heldSigns: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}held_signs'],
      ),
      releasedAt: $MessagesTable.$converterreleasedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime,
          data['${effectivePrefix}released_at'],
        ),
      ),
      llmModel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}llm_model'],
      ),
      tokensIn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tokens_in'],
      ),
      tokensOut: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tokens_out'],
      ),
    );
  }

  @override
  $MessagesTable createAlias(String alias) {
    return $MessagesTable(attachedDatabase, alias);
  }

  static TypeConverter<MessageRole, String> $converterrole =
      const CodedConverter(MessageRole.values);
  static TypeConverter<DateTime, DateTime> $converterreleasedAt =
      const UtcConverter();
  static TypeConverter<DateTime?, DateTime?> $converterreleasedAtn =
      NullAwareTypeConverter.wrap($converterreleasedAt);
}

class ChatMessage extends DataClass implements Insertable<ChatMessage> {
  final String id;
  final String farmId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String? caseId;
  final MessageRole role;
  final String? body;
  final String? cohortId;
  final String? heldSigns;
  final DateTime? releasedAt;
  final String? llmModel;
  final int? tokensIn;
  final int? tokensOut;
  const ChatMessage({
    required this.id,
    required this.farmId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    this.caseId,
    required this.role,
    this.body,
    this.cohortId,
    this.heldSigns,
    this.releasedAt,
    this.llmModel,
    this.tokensIn,
    this.tokensOut,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['farm_id'] = Variable<String>(farmId);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    if (!nullToAbsent || caseId != null) {
      map['case_id'] = Variable<String>(caseId);
    }
    {
      map['role'] = Variable<String>($MessagesTable.$converterrole.toSql(role));
    }
    if (!nullToAbsent || body != null) {
      map['text'] = Variable<String>(body);
    }
    if (!nullToAbsent || cohortId != null) {
      map['cohort_id'] = Variable<String>(cohortId);
    }
    if (!nullToAbsent || heldSigns != null) {
      map['held_signs'] = Variable<String>(heldSigns);
    }
    if (!nullToAbsent || releasedAt != null) {
      map['released_at'] = Variable<DateTime>(
        $MessagesTable.$converterreleasedAtn.toSql(releasedAt),
      );
    }
    if (!nullToAbsent || llmModel != null) {
      map['llm_model'] = Variable<String>(llmModel);
    }
    if (!nullToAbsent || tokensIn != null) {
      map['tokens_in'] = Variable<int>(tokensIn);
    }
    if (!nullToAbsent || tokensOut != null) {
      map['tokens_out'] = Variable<int>(tokensOut);
    }
    return map;
  }

  MessagesCompanion toCompanion(bool nullToAbsent) {
    return MessagesCompanion(
      id: Value(id),
      farmId: Value(farmId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      caseId: caseId == null && nullToAbsent
          ? const Value.absent()
          : Value(caseId),
      role: Value(role),
      body: body == null && nullToAbsent ? const Value.absent() : Value(body),
      cohortId: cohortId == null && nullToAbsent
          ? const Value.absent()
          : Value(cohortId),
      heldSigns: heldSigns == null && nullToAbsent
          ? const Value.absent()
          : Value(heldSigns),
      releasedAt: releasedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(releasedAt),
      llmModel: llmModel == null && nullToAbsent
          ? const Value.absent()
          : Value(llmModel),
      tokensIn: tokensIn == null && nullToAbsent
          ? const Value.absent()
          : Value(tokensIn),
      tokensOut: tokensOut == null && nullToAbsent
          ? const Value.absent()
          : Value(tokensOut),
    );
  }

  factory ChatMessage.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChatMessage(
      id: serializer.fromJson<String>(json['id']),
      farmId: serializer.fromJson<String>(json['farmId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      caseId: serializer.fromJson<String?>(json['caseId']),
      role: serializer.fromJson<MessageRole>(json['role']),
      body: serializer.fromJson<String?>(json['body']),
      cohortId: serializer.fromJson<String?>(json['cohortId']),
      heldSigns: serializer.fromJson<String?>(json['heldSigns']),
      releasedAt: serializer.fromJson<DateTime?>(json['releasedAt']),
      llmModel: serializer.fromJson<String?>(json['llmModel']),
      tokensIn: serializer.fromJson<int?>(json['tokensIn']),
      tokensOut: serializer.fromJson<int?>(json['tokensOut']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'farmId': serializer.toJson<String>(farmId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'caseId': serializer.toJson<String?>(caseId),
      'role': serializer.toJson<MessageRole>(role),
      'body': serializer.toJson<String?>(body),
      'cohortId': serializer.toJson<String?>(cohortId),
      'heldSigns': serializer.toJson<String?>(heldSigns),
      'releasedAt': serializer.toJson<DateTime?>(releasedAt),
      'llmModel': serializer.toJson<String?>(llmModel),
      'tokensIn': serializer.toJson<int?>(tokensIn),
      'tokensOut': serializer.toJson<int?>(tokensOut),
    };
  }

  ChatMessage copyWith({
    String? id,
    String? farmId,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    Value<String?> caseId = const Value.absent(),
    MessageRole? role,
    Value<String?> body = const Value.absent(),
    Value<String?> cohortId = const Value.absent(),
    Value<String?> heldSigns = const Value.absent(),
    Value<DateTime?> releasedAt = const Value.absent(),
    Value<String?> llmModel = const Value.absent(),
    Value<int?> tokensIn = const Value.absent(),
    Value<int?> tokensOut = const Value.absent(),
  }) => ChatMessage(
    id: id ?? this.id,
    farmId: farmId ?? this.farmId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    caseId: caseId.present ? caseId.value : this.caseId,
    role: role ?? this.role,
    body: body.present ? body.value : this.body,
    cohortId: cohortId.present ? cohortId.value : this.cohortId,
    heldSigns: heldSigns.present ? heldSigns.value : this.heldSigns,
    releasedAt: releasedAt.present ? releasedAt.value : this.releasedAt,
    llmModel: llmModel.present ? llmModel.value : this.llmModel,
    tokensIn: tokensIn.present ? tokensIn.value : this.tokensIn,
    tokensOut: tokensOut.present ? tokensOut.value : this.tokensOut,
  );
  ChatMessage copyWithCompanion(MessagesCompanion data) {
    return ChatMessage(
      id: data.id.present ? data.id.value : this.id,
      farmId: data.farmId.present ? data.farmId.value : this.farmId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      caseId: data.caseId.present ? data.caseId.value : this.caseId,
      role: data.role.present ? data.role.value : this.role,
      body: data.body.present ? data.body.value : this.body,
      cohortId: data.cohortId.present ? data.cohortId.value : this.cohortId,
      heldSigns: data.heldSigns.present ? data.heldSigns.value : this.heldSigns,
      releasedAt: data.releasedAt.present
          ? data.releasedAt.value
          : this.releasedAt,
      llmModel: data.llmModel.present ? data.llmModel.value : this.llmModel,
      tokensIn: data.tokensIn.present ? data.tokensIn.value : this.tokensIn,
      tokensOut: data.tokensOut.present ? data.tokensOut.value : this.tokensOut,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChatMessage(')
          ..write('id: $id, ')
          ..write('farmId: $farmId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('caseId: $caseId, ')
          ..write('role: $role, ')
          ..write('body: $body, ')
          ..write('cohortId: $cohortId, ')
          ..write('heldSigns: $heldSigns, ')
          ..write('releasedAt: $releasedAt, ')
          ..write('llmModel: $llmModel, ')
          ..write('tokensIn: $tokensIn, ')
          ..write('tokensOut: $tokensOut')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    farmId,
    createdAt,
    updatedAt,
    deletedAt,
    caseId,
    role,
    body,
    cohortId,
    heldSigns,
    releasedAt,
    llmModel,
    tokensIn,
    tokensOut,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChatMessage &&
          other.id == this.id &&
          other.farmId == this.farmId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.caseId == this.caseId &&
          other.role == this.role &&
          other.body == this.body &&
          other.cohortId == this.cohortId &&
          other.heldSigns == this.heldSigns &&
          other.releasedAt == this.releasedAt &&
          other.llmModel == this.llmModel &&
          other.tokensIn == this.tokensIn &&
          other.tokensOut == this.tokensOut);
}

class MessagesCompanion extends UpdateCompanion<ChatMessage> {
  final Value<String> id;
  final Value<String> farmId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String?> caseId;
  final Value<MessageRole> role;
  final Value<String?> body;
  final Value<String?> cohortId;
  final Value<String?> heldSigns;
  final Value<DateTime?> releasedAt;
  final Value<String?> llmModel;
  final Value<int?> tokensIn;
  final Value<int?> tokensOut;
  final Value<int> rowid;
  const MessagesCompanion({
    this.id = const Value.absent(),
    this.farmId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.caseId = const Value.absent(),
    this.role = const Value.absent(),
    this.body = const Value.absent(),
    this.cohortId = const Value.absent(),
    this.heldSigns = const Value.absent(),
    this.releasedAt = const Value.absent(),
    this.llmModel = const Value.absent(),
    this.tokensIn = const Value.absent(),
    this.tokensOut = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MessagesCompanion.insert({
    required String id,
    required String farmId,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.caseId = const Value.absent(),
    required MessageRole role,
    this.body = const Value.absent(),
    this.cohortId = const Value.absent(),
    this.heldSigns = const Value.absent(),
    this.releasedAt = const Value.absent(),
    this.llmModel = const Value.absent(),
    this.tokensIn = const Value.absent(),
    this.tokensOut = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       farmId = Value(farmId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       role = Value(role);
  static Insertable<ChatMessage> custom({
    Expression<String>? id,
    Expression<String>? farmId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? caseId,
    Expression<String>? role,
    Expression<String>? body,
    Expression<String>? cohortId,
    Expression<String>? heldSigns,
    Expression<DateTime>? releasedAt,
    Expression<String>? llmModel,
    Expression<int>? tokensIn,
    Expression<int>? tokensOut,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (farmId != null) 'farm_id': farmId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (caseId != null) 'case_id': caseId,
      if (role != null) 'role': role,
      if (body != null) 'text': body,
      if (cohortId != null) 'cohort_id': cohortId,
      if (heldSigns != null) 'held_signs': heldSigns,
      if (releasedAt != null) 'released_at': releasedAt,
      if (llmModel != null) 'llm_model': llmModel,
      if (tokensIn != null) 'tokens_in': tokensIn,
      if (tokensOut != null) 'tokens_out': tokensOut,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MessagesCompanion copyWith({
    Value<String>? id,
    Value<String>? farmId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String?>? caseId,
    Value<MessageRole>? role,
    Value<String?>? body,
    Value<String?>? cohortId,
    Value<String?>? heldSigns,
    Value<DateTime?>? releasedAt,
    Value<String?>? llmModel,
    Value<int?>? tokensIn,
    Value<int?>? tokensOut,
    Value<int>? rowid,
  }) {
    return MessagesCompanion(
      id: id ?? this.id,
      farmId: farmId ?? this.farmId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      caseId: caseId ?? this.caseId,
      role: role ?? this.role,
      body: body ?? this.body,
      cohortId: cohortId ?? this.cohortId,
      heldSigns: heldSigns ?? this.heldSigns,
      releasedAt: releasedAt ?? this.releasedAt,
      llmModel: llmModel ?? this.llmModel,
      tokensIn: tokensIn ?? this.tokensIn,
      tokensOut: tokensOut ?? this.tokensOut,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (farmId.present) {
      map['farm_id'] = Variable<String>(farmId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (caseId.present) {
      map['case_id'] = Variable<String>(caseId.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(
        $MessagesTable.$converterrole.toSql(role.value),
      );
    }
    if (body.present) {
      map['text'] = Variable<String>(body.value);
    }
    if (cohortId.present) {
      map['cohort_id'] = Variable<String>(cohortId.value);
    }
    if (heldSigns.present) {
      map['held_signs'] = Variable<String>(heldSigns.value);
    }
    if (releasedAt.present) {
      map['released_at'] = Variable<DateTime>(
        $MessagesTable.$converterreleasedAtn.toSql(releasedAt.value),
      );
    }
    if (llmModel.present) {
      map['llm_model'] = Variable<String>(llmModel.value);
    }
    if (tokensIn.present) {
      map['tokens_in'] = Variable<int>(tokensIn.value);
    }
    if (tokensOut.present) {
      map['tokens_out'] = Variable<int>(tokensOut.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MessagesCompanion(')
          ..write('id: $id, ')
          ..write('farmId: $farmId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('caseId: $caseId, ')
          ..write('role: $role, ')
          ..write('body: $body, ')
          ..write('cohortId: $cohortId, ')
          ..write('heldSigns: $heldSigns, ')
          ..write('releasedAt: $releasedAt, ')
          ..write('llmModel: $llmModel, ')
          ..write('tokensIn: $tokensIn, ')
          ..write('tokensOut: $tokensOut, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExtractionRowsTable extends ExtractionRows
    with TableInfo<$ExtractionRowsTable, ExtractionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExtractionRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _farmIdMeta = const VerificationMeta('farmId');
  @override
  late final GeneratedColumn<String> farmId = GeneratedColumn<String>(
    'farm_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES farm (id)',
    ),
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _messageIdMeta = const VerificationMeta(
    'messageId',
  );
  @override
  late final GeneratedColumn<String> messageId = GeneratedColumn<String>(
    'message_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES message (id)',
    ),
  );
  static const VerificationMeta _jsonMeta = const VerificationMeta('json');
  @override
  late final GeneratedColumn<String> json = GeneratedColumn<String>(
    'json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _validMeta = const VerificationMeta('valid');
  @override
  late final GeneratedColumn<bool> valid = GeneratedColumn<bool>(
    'valid',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("valid" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    farmId,
    createdAt,
    updatedAt,
    deletedAt,
    messageId,
    json,
    valid,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'extraction';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExtractionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('farm_id')) {
      context.handle(
        _farmIdMeta,
        farmId.isAcceptableOrUnknown(data['farm_id']!, _farmIdMeta),
      );
    } else if (isInserting) {
      context.missing(_farmIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('message_id')) {
      context.handle(
        _messageIdMeta,
        messageId.isAcceptableOrUnknown(data['message_id']!, _messageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_messageIdMeta);
    }
    if (data.containsKey('json')) {
      context.handle(
        _jsonMeta,
        json.isAcceptableOrUnknown(data['json']!, _jsonMeta),
      );
    }
    if (data.containsKey('valid')) {
      context.handle(
        _validMeta,
        valid.isAcceptableOrUnknown(data['valid']!, _validMeta),
      );
    } else if (isInserting) {
      context.missing(_validMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExtractionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExtractionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      farmId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}farm_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      messageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message_id'],
      )!,
      json: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}json'],
      ),
      valid: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}valid'],
      )!,
    );
  }

  @override
  $ExtractionRowsTable createAlias(String alias) {
    return $ExtractionRowsTable(attachedDatabase, alias);
  }
}

class ExtractionRow extends DataClass implements Insertable<ExtractionRow> {
  final String id;
  final String farmId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String messageId;
  final String? json;
  final bool valid;
  const ExtractionRow({
    required this.id,
    required this.farmId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.messageId,
    this.json,
    required this.valid,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['farm_id'] = Variable<String>(farmId);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['message_id'] = Variable<String>(messageId);
    if (!nullToAbsent || json != null) {
      map['json'] = Variable<String>(json);
    }
    map['valid'] = Variable<bool>(valid);
    return map;
  }

  ExtractionRowsCompanion toCompanion(bool nullToAbsent) {
    return ExtractionRowsCompanion(
      id: Value(id),
      farmId: Value(farmId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      messageId: Value(messageId),
      json: json == null && nullToAbsent ? const Value.absent() : Value(json),
      valid: Value(valid),
    );
  }

  factory ExtractionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExtractionRow(
      id: serializer.fromJson<String>(json['id']),
      farmId: serializer.fromJson<String>(json['farmId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      messageId: serializer.fromJson<String>(json['messageId']),
      json: serializer.fromJson<String?>(json['json']),
      valid: serializer.fromJson<bool>(json['valid']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'farmId': serializer.toJson<String>(farmId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'messageId': serializer.toJson<String>(messageId),
      'json': serializer.toJson<String?>(json),
      'valid': serializer.toJson<bool>(valid),
    };
  }

  ExtractionRow copyWith({
    String? id,
    String? farmId,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? messageId,
    Value<String?> json = const Value.absent(),
    bool? valid,
  }) => ExtractionRow(
    id: id ?? this.id,
    farmId: farmId ?? this.farmId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    messageId: messageId ?? this.messageId,
    json: json.present ? json.value : this.json,
    valid: valid ?? this.valid,
  );
  ExtractionRow copyWithCompanion(ExtractionRowsCompanion data) {
    return ExtractionRow(
      id: data.id.present ? data.id.value : this.id,
      farmId: data.farmId.present ? data.farmId.value : this.farmId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      messageId: data.messageId.present ? data.messageId.value : this.messageId,
      json: data.json.present ? data.json.value : this.json,
      valid: data.valid.present ? data.valid.value : this.valid,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExtractionRow(')
          ..write('id: $id, ')
          ..write('farmId: $farmId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('messageId: $messageId, ')
          ..write('json: $json, ')
          ..write('valid: $valid')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    farmId,
    createdAt,
    updatedAt,
    deletedAt,
    messageId,
    json,
    valid,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExtractionRow &&
          other.id == this.id &&
          other.farmId == this.farmId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.messageId == this.messageId &&
          other.json == this.json &&
          other.valid == this.valid);
}

class ExtractionRowsCompanion extends UpdateCompanion<ExtractionRow> {
  final Value<String> id;
  final Value<String> farmId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> messageId;
  final Value<String?> json;
  final Value<bool> valid;
  final Value<int> rowid;
  const ExtractionRowsCompanion({
    this.id = const Value.absent(),
    this.farmId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.messageId = const Value.absent(),
    this.json = const Value.absent(),
    this.valid = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExtractionRowsCompanion.insert({
    required String id,
    required String farmId,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    required String messageId,
    this.json = const Value.absent(),
    required bool valid,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       farmId = Value(farmId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       messageId = Value(messageId),
       valid = Value(valid);
  static Insertable<ExtractionRow> custom({
    Expression<String>? id,
    Expression<String>? farmId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? messageId,
    Expression<String>? json,
    Expression<bool>? valid,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (farmId != null) 'farm_id': farmId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (messageId != null) 'message_id': messageId,
      if (json != null) 'json': json,
      if (valid != null) 'valid': valid,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExtractionRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? farmId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? messageId,
    Value<String?>? json,
    Value<bool>? valid,
    Value<int>? rowid,
  }) {
    return ExtractionRowsCompanion(
      id: id ?? this.id,
      farmId: farmId ?? this.farmId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      messageId: messageId ?? this.messageId,
      json: json ?? this.json,
      valid: valid ?? this.valid,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (farmId.present) {
      map['farm_id'] = Variable<String>(farmId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (messageId.present) {
      map['message_id'] = Variable<String>(messageId.value);
    }
    if (json.present) {
      map['json'] = Variable<String>(json.value);
    }
    if (valid.present) {
      map['valid'] = Variable<bool>(valid.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExtractionRowsCompanion(')
          ..write('id: $id, ')
          ..write('farmId: $farmId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('messageId: $messageId, ')
          ..write('json: $json, ')
          ..write('valid: $valid, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final KbUserFts kbUserFts = KbUserFts(this);
  late final $FarmsTable farms = $FarmsTable(this);
  late final $KbUserSourcesTable kbUserSources = $KbUserSourcesTable(this);
  late final $KbUserChunksTable kbUserChunks = $KbUserChunksTable(this);
  late final Trigger kbUserChunkNoReplace = Trigger(
    'CREATE TRIGGER kb_user_chunk_no_replace BEFORE INSERT ON kb_user_chunk WHEN EXISTS (SELECT 1 FROM kb_user_chunk WHERE rid = NEW.rid OR id = NEW.id OR(source_id = NEW.source_id AND ordinal = NEW.ordinal AND deleted_at IS NULL AND NEW.deleted_at IS NULL)) BEGIN SELECT RAISE (ABORT, \'kb_user_chunk rows cannot be replaced\');END',
    'kb_user_chunk_no_replace',
  );
  late final Trigger kbUserChunkNoReplacingUpdate = Trigger(
    'CREATE TRIGGER kb_user_chunk_no_replacing_update BEFORE UPDATE OF rid, id, source_id, ordinal, deleted_at ON kb_user_chunk WHEN EXISTS (SELECT 1 FROM kb_user_chunk WHERE rid <> OLD.rid AND(rid = NEW.rid OR id = NEW.id OR(source_id = NEW.source_id AND ordinal = NEW.ordinal AND deleted_at IS NULL AND NEW.deleted_at IS NULL))) BEGIN SELECT RAISE (ABORT, \'kb_user_chunk rows cannot be replaced\');END',
    'kb_user_chunk_no_replacing_update',
  );
  late final Trigger kbUserChunkIndexed = Trigger(
    'CREATE TRIGGER kb_user_chunk_indexed AFTER INSERT ON kb_user_chunk BEGIN INSERT INTO kb_user_fts ("rowid", title, heading, text, synonyms) SELECT NEW.rid, NEW.title, NEW.heading, NEW.text, NEW.synonyms WHERE NEW.excluded_from_answers = 0 AND NEW.deleted_at IS NULL;END',
    'kb_user_chunk_indexed',
  );
  late final Trigger kbUserChunkReindexed = Trigger(
    'CREATE TRIGGER kb_user_chunk_reindexed AFTER UPDATE OF rid, title, heading, text, synonyms, excluded_from_answers, deleted_at ON kb_user_chunk BEGIN DELETE FROM kb_user_fts WHERE "rowid" = OLD.rid;INSERT INTO kb_user_fts ("rowid", title, heading, text, synonyms) SELECT NEW.rid, NEW.title, NEW.heading, NEW.text, NEW.synonyms WHERE NEW.excluded_from_answers = 0 AND NEW.deleted_at IS NULL;END',
    'kb_user_chunk_reindexed',
  );
  late final Trigger kbUserChunkUnindexed = Trigger(
    'CREATE TRIGGER kb_user_chunk_unindexed AFTER DELETE ON kb_user_chunk BEGIN DELETE FROM kb_user_fts WHERE "rowid" = OLD.rid;END',
    'kb_user_chunk_unindexed',
  );
  late final $BreedProfilesTable breedProfiles = $BreedProfilesTable(this);
  late final $CohortsTable cohorts = $CohortsTable(this);
  late final $DailyRecordsTable dailyRecords = $DailyRecordsTable(this);
  late final $EventsTable events = $EventsTable(this);
  late final $WeatherDaysTable weatherDays = $WeatherDaysTable(this);
  late final $IndicatorDaysTable indicatorDays = $IndicatorDaysTable(this);
  late final $ParamSetsTable paramSets = $ParamSetsTable(this);
  late final $AuditEntriesTable auditEntries = $AuditEntriesTable(this);
  late final $CasesTable cases = $CasesTable(this);
  late final $CaseRevisionsTable caseRevisions = $CaseRevisionsTable(this);
  late final $RecommendationsTable recommendations = $RecommendationsTable(
    this,
  );
  late final $ReferralsTable referrals = $ReferralsTable(this);
  late final $DecisionsTable decisions = $DecisionsTable(this);
  late final $OutcomesTable outcomes = $OutcomesTable(this);
  late final $LearningCountsTable learningCounts = $LearningCountsTable(this);
  late final $LlmUsagesTable llmUsages = $LlmUsagesTable(this);
  late final $MessagesTable messages = $MessagesTable(this);
  late final $ExtractionRowsTable extractionRows = $ExtractionRowsTable(this);
  late final Index dailyRecordDay = Index(
    'daily_record_day',
    'CREATE UNIQUE INDEX daily_record_day ON daily_record (cohort_id, date) WHERE deleted_at IS NULL',
  );
  late final Index weatherDailyDay = Index(
    'weather_daily_day',
    'CREATE UNIQUE INDEX weather_daily_day ON weather_daily (farm_id, date, source) WHERE deleted_at IS NULL',
  );
  late final Index indicatorDailyDay = Index(
    'indicator_daily_day',
    'CREATE UNIQUE INDEX indicator_daily_day ON indicator_daily (cohort_id, date) WHERE deleted_at IS NULL',
  );
  late final Index paramSetActive = Index(
    'param_set_active',
    'CREATE UNIQUE INDEX param_set_active ON param_set (farm_id, kind) WHERE active = 1 AND deleted_at IS NULL',
  );
  late final Index caseAlertDay = Index(
    'case_alert_day',
    'CREATE UNIQUE INDEX case_alert_day ON cases (cohort_id, alert_date) WHERE deleted_at IS NULL AND "trigger" <> \'question\'',
  );
  late final Index recommendationRank = Index(
    'recommendation_rank',
    'CREATE UNIQUE INDEX recommendation_rank ON recommendation (case_id, rank) WHERE deleted_at IS NULL',
  );
  late final Index referralCase = Index(
    'referral_case',
    'CREATE UNIQUE INDEX referral_case ON referral (case_id) WHERE deleted_at IS NULL',
  );
  late final Index outcomeCheck = Index(
    'outcome_check',
    'CREATE UNIQUE INDEX outcome_check ON outcome (decision_id, check_day) WHERE deleted_at IS NULL',
  );
  late final Index llmUsageDay = Index(
    'llm_usage_day',
    'CREATE UNIQUE INDEX llm_usage_day ON llm_usage (farm_id, pacific_date, model) WHERE deleted_at IS NULL',
  );
  late final Index learningCountPair = Index(
    'learning_count_pair',
    'CREATE UNIQUE INDEX learning_count_pair ON learning_count (farm_id, action_id, cause_id) WHERE deleted_at IS NULL',
  );
  late final Index extractionMessage = Index(
    'extraction_message',
    'CREATE UNIQUE INDEX extraction_message ON extraction (message_id) WHERE deleted_at IS NULL',
  );
  late final Index kbUserChunkPlace = Index(
    'kb_user_chunk_place',
    'CREATE UNIQUE INDEX kb_user_chunk_place ON kb_user_chunk (source_id, ordinal) WHERE deleted_at IS NULL',
  );
  late final Trigger auditLogNoReplace = Trigger(
    'CREATE TRIGGER audit_log_no_replace BEFORE INSERT ON audit_log WHEN EXISTS (SELECT 1 FROM audit_log WHERE id = NEW.id OR "rowid" = NEW."rowid") BEGIN SELECT RAISE (ABORT, \'audit_log is append-only\');END',
    'audit_log_no_replace',
  );
  late final Trigger auditLogNoUpdate = Trigger(
    'CREATE TRIGGER audit_log_no_update BEFORE UPDATE ON audit_log BEGIN SELECT RAISE (ABORT, \'audit_log is append-only\');END',
    'audit_log_no_update',
  );
  late final Trigger auditLogNoDelete = Trigger(
    'CREATE TRIGGER audit_log_no_delete BEFORE DELETE ON audit_log BEGIN SELECT RAISE (ABORT, \'audit_log is append-only\');END',
    'audit_log_no_delete',
  );
  late final Trigger paramSetNoReplace = Trigger(
    'CREATE TRIGGER param_set_no_replace BEFORE INSERT ON param_set WHEN EXISTS (SELECT 1 FROM param_set WHERE id = NEW.id OR "rowid" = NEW."rowid" OR(farm_id = NEW.farm_id AND kind = NEW.kind AND version = NEW.version)OR(NEW.active = 1 AND NEW.deleted_at IS NULL AND active = 1 AND deleted_at IS NULL AND farm_id = NEW.farm_id AND kind = NEW.kind)) BEGIN SELECT RAISE (ABORT, \'param_set rows cannot be replaced\');END',
    'param_set_no_replace',
  );
  late final Trigger paramSetImmutable = Trigger(
    'CREATE TRIGGER param_set_immutable BEFORE UPDATE ON param_set WHEN NEW."rowid" IS NOT OLD."rowid" OR NEW.id IS NOT OLD.id OR NEW.farm_id IS NOT OLD.farm_id OR NEW.kind IS NOT OLD.kind OR NEW.version IS NOT OLD.version OR NEW.json IS NOT OLD.json BEGIN SELECT RAISE (ABORT, \'param_set content is immutable; add a version\');END',
    'param_set_immutable',
  );
  late final Trigger paramSetOneActive = Trigger(
    'CREATE TRIGGER param_set_one_active BEFORE UPDATE OF active, deleted_at ON param_set WHEN NEW.active = 1 AND NEW.deleted_at IS NULL AND EXISTS (SELECT 1 FROM param_set WHERE id <> OLD.id AND active = 1 AND deleted_at IS NULL AND farm_id = NEW.farm_id AND kind = NEW.kind) BEGIN SELECT RAISE (ABORT, \'param_set rows cannot be replaced\');END',
    'param_set_one_active',
  );
  late final Trigger paramSetNoDelete = Trigger(
    'CREATE TRIGGER param_set_no_delete BEFORE DELETE ON param_set BEGIN SELECT RAISE (ABORT, \'param_set rows are never deleted\');END',
    'param_set_no_delete',
  );
  late final Trigger caseRevisionNoReplace = Trigger(
    'CREATE TRIGGER case_revision_no_replace BEFORE INSERT ON case_revision WHEN EXISTS (SELECT 1 FROM case_revision WHERE id = NEW.id OR "rowid" = NEW."rowid") BEGIN SELECT RAISE (ABORT, \'case_revision is append-only\');END',
    'case_revision_no_replace',
  );
  late final Trigger caseRevisionNoUpdate = Trigger(
    'CREATE TRIGGER case_revision_no_update BEFORE UPDATE ON case_revision BEGIN SELECT RAISE (ABORT, \'case_revision is append-only\');END',
    'case_revision_no_update',
  );
  late final Trigger caseRevisionNoDelete = Trigger(
    'CREATE TRIGGER case_revision_no_delete BEFORE DELETE ON case_revision BEGIN SELECT RAISE (ABORT, \'case_revision is append-only\');END',
    'case_revision_no_delete',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    kbUserFts,
    farms,
    kbUserSources,
    kbUserChunks,
    kbUserChunkNoReplace,
    kbUserChunkNoReplacingUpdate,
    kbUserChunkIndexed,
    kbUserChunkReindexed,
    kbUserChunkUnindexed,
    breedProfiles,
    cohorts,
    dailyRecords,
    events,
    weatherDays,
    indicatorDays,
    paramSets,
    auditEntries,
    cases,
    caseRevisions,
    recommendations,
    referrals,
    decisions,
    outcomes,
    learningCounts,
    llmUsages,
    messages,
    extractionRows,
    dailyRecordDay,
    weatherDailyDay,
    indicatorDailyDay,
    paramSetActive,
    caseAlertDay,
    recommendationRank,
    referralCase,
    outcomeCheck,
    llmUsageDay,
    learningCountPair,
    extractionMessage,
    kbUserChunkPlace,
    auditLogNoReplace,
    auditLogNoUpdate,
    auditLogNoDelete,
    paramSetNoReplace,
    paramSetImmutable,
    paramSetOneActive,
    paramSetNoDelete,
    caseRevisionNoReplace,
    caseRevisionNoUpdate,
    caseRevisionNoDelete,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'kb_user_chunk',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'kb_user_chunk',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'kb_user_chunk',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [TableUpdate('kb_user_fts', kind: UpdateKind.insert)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'kb_user_chunk',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [
        TableUpdate('kb_user_fts', kind: UpdateKind.delete),
        TableUpdate('kb_user_fts', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'kb_user_chunk',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('kb_user_fts', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'audit_log',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'audit_log',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'audit_log',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'param_set',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'param_set',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'param_set',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'param_set',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'case_revision',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'case_revision',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'case_revision',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
  ]);
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $KbUserFtsCreateCompanionBuilder = KbUserFtsCompanion Function({
  required String title,
  required String heading,
  required String text$,
  required String synonyms,
  Value<int> rowid,
});
typedef $KbUserFtsUpdateCompanionBuilder = KbUserFtsCompanion Function({
  Value<String> title,
  Value<String> heading,
  Value<String> text$,
  Value<String> synonyms,
  Value<int> rowid,
});

class $KbUserFtsFilterComposer extends Composer<_$AppDatabase, KbUserFts> {
  $KbUserFtsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get heading => $composableBuilder(
    column: $table.heading,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get text$ => $composableBuilder(
    column: $table.text$,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get synonyms => $composableBuilder(
    column: $table.synonyms,
    builder: (column) => ColumnFilters(column),
  );
}

class $KbUserFtsOrderingComposer extends Composer<_$AppDatabase, KbUserFts> {
  $KbUserFtsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get heading => $composableBuilder(
    column: $table.heading,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get text$ => $composableBuilder(
    column: $table.text$,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get synonyms => $composableBuilder(
    column: $table.synonyms,
    builder: (column) => ColumnOrderings(column),
  );
}

class $KbUserFtsAnnotationComposer extends Composer<_$AppDatabase, KbUserFts> {
  $KbUserFtsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get heading =>
      $composableBuilder(column: $table.heading, builder: (column) => column);

  GeneratedColumn<String> get text$ =>
      $composableBuilder(column: $table.text$, builder: (column) => column);

  GeneratedColumn<String> get synonyms =>
      $composableBuilder(column: $table.synonyms, builder: (column) => column);
}

class $KbUserFtsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          KbUserFts,
          KbUserFt,
          $KbUserFtsFilterComposer,
          $KbUserFtsOrderingComposer,
          $KbUserFtsAnnotationComposer,
          $KbUserFtsCreateCompanionBuilder,
          $KbUserFtsUpdateCompanionBuilder,
          (KbUserFt, BaseReferences<_$AppDatabase, KbUserFts, KbUserFt>),
          KbUserFt,
          PrefetchHooks Function()
        > {
  $KbUserFtsTableManager(_$AppDatabase db, KbUserFts table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $KbUserFtsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $KbUserFtsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $KbUserFtsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> title = const Value.absent(),
                Value<String> heading = const Value.absent(),
                Value<String> text$ = const Value.absent(),
                Value<String> synonyms = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KbUserFtsCompanion(
                title: title,
                heading: heading,
                text$: text$,
                synonyms: synonyms,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String title,
                required String heading,
                required String text$,
                required String synonyms,
                Value<int> rowid = const Value.absent(),
              }) => KbUserFtsCompanion.insert(
                title: title,
                heading: heading,
                text$: text$,
                synonyms: synonyms,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<KbUserFts, KbUserFt>(table),
                  BaseReferences<_$AppDatabase, KbUserFts, KbUserFt>(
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

typedef $KbUserFtsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      KbUserFts,
      KbUserFt,
      $KbUserFtsFilterComposer,
      $KbUserFtsOrderingComposer,
      $KbUserFtsAnnotationComposer,
      $KbUserFtsCreateCompanionBuilder,
      $KbUserFtsUpdateCompanionBuilder,
      (KbUserFt, BaseReferences<_$AppDatabase, KbUserFts, KbUserFt>),
      KbUserFt,
      PrefetchHooks Function()
    >;
typedef $$FarmsTableCreateCompanionBuilder = FarmsCompanion Function({
  required String id,
  required String farmId,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  required String name,
  Value<String?> adm4Code,
  Value<double?> lat,
  Value<double?> lon,
  Value<int?> eggPriceRp,
  Value<int?> reminderMinute,
  Value<int?> feedPriceRp,
  Value<int> rowid,
});
typedef $$FarmsTableUpdateCompanionBuilder = FarmsCompanion Function({
  Value<String> id,
  Value<String> farmId,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<String> name,
  Value<String?> adm4Code,
  Value<double?> lat,
  Value<double?> lon,
  Value<int?> eggPriceRp,
  Value<int?> reminderMinute,
  Value<int?> feedPriceRp,
  Value<int> rowid,
});

final class $$FarmsTableReferences
    extends BaseReferences<_$AppDatabase, $FarmsTable, Farm> {
  $$FarmsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$KbUserSourcesTable, List<KbUserSource>>
  _kbUserSourcesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.kbUserSources,
    aliasName: 'farm__id__kb_user_source__farm_id',
  );

  $$KbUserSourcesTableProcessedTableManager get kbUserSourcesRefs {
    final manager = $$KbUserSourcesTableTableManager(
      $_db,
      $_db.kbUserSources,
    ).filter((f) => f.farmId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_kbUserSourcesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$KbUserChunksTable, List<KbUserChunk>>
  _kbUserChunksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.kbUserChunks,
    aliasName: 'farm__id__kb_user_chunk__farm_id',
  );

  $$KbUserChunksTableProcessedTableManager get kbUserChunksRefs {
    final manager = $$KbUserChunksTableTableManager(
      $_db,
      $_db.kbUserChunks,
    ).filter((f) => f.farmId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_kbUserChunksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$BreedProfilesTable, List<BreedProfile>>
  _breedProfilesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.breedProfiles,
    aliasName: 'farm__id__breed_profile__farm_id',
  );

  $$BreedProfilesTableProcessedTableManager get breedProfilesRefs {
    final manager = $$BreedProfilesTableTableManager(
      $_db,
      $_db.breedProfiles,
    ).filter((f) => f.farmId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_breedProfilesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CohortsTable, List<Cohort>> _cohortsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.cohorts,
    aliasName: 'farm__id__cohort__farm_id',
  );

  $$CohortsTableProcessedTableManager get cohortsRefs {
    final manager = $$CohortsTableTableManager(
      $_db,
      $_db.cohorts,
    ).filter((f) => f.farmId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_cohortsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DailyRecordsTable, List<DailyRecord>>
  _dailyRecordsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.dailyRecords,
    aliasName: 'farm__id__daily_record__farm_id',
  );

  $$DailyRecordsTableProcessedTableManager get dailyRecordsRefs {
    final manager = $$DailyRecordsTableTableManager(
      $_db,
      $_db.dailyRecords,
    ).filter((f) => f.farmId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_dailyRecordsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$EventsTable, List<FarmEvent>> _eventsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.events,
    aliasName: 'farm__id__event__farm_id',
  );

  $$EventsTableProcessedTableManager get eventsRefs {
    final manager = $$EventsTableTableManager(
      $_db,
      $_db.events,
    ).filter((f) => f.farmId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_eventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$WeatherDaysTable, List<WeatherDay>>
  _weatherDaysRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.weatherDays,
    aliasName: 'farm__id__weather_daily__farm_id',
  );

  $$WeatherDaysTableProcessedTableManager get weatherDaysRefs {
    final manager = $$WeatherDaysTableTableManager(
      $_db,
      $_db.weatherDays,
    ).filter((f) => f.farmId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_weatherDaysRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$IndicatorDaysTable, List<IndicatorDay>>
  _indicatorDaysRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.indicatorDays,
    aliasName: 'farm__id__indicator_daily__farm_id',
  );

  $$IndicatorDaysTableProcessedTableManager get indicatorDaysRefs {
    final manager = $$IndicatorDaysTableTableManager(
      $_db,
      $_db.indicatorDays,
    ).filter((f) => f.farmId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_indicatorDaysRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ParamSetsTable, List<ParamSet>>
  _paramSetsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.paramSets,
    aliasName: 'farm__id__param_set__farm_id',
  );

  $$ParamSetsTableProcessedTableManager get paramSetsRefs {
    final manager = $$ParamSetsTableTableManager(
      $_db,
      $_db.paramSets,
    ).filter((f) => f.farmId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_paramSetsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AuditEntriesTable, List<AuditEntry>>
  _auditEntriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.auditEntries,
    aliasName: 'farm__id__audit_log__farm_id',
  );

  $$AuditEntriesTableProcessedTableManager get auditEntriesRefs {
    final manager = $$AuditEntriesTableTableManager(
      $_db,
      $_db.auditEntries,
    ).filter((f) => f.farmId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_auditEntriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CasesTable, List<CaseRecord>> _casesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.cases,
    aliasName: 'farm__id__cases__farm_id',
  );

  $$CasesTableProcessedTableManager get casesRefs {
    final manager = $$CasesTableTableManager(
      $_db,
      $_db.cases,
    ).filter((f) => f.farmId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_casesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CaseRevisionsTable, List<CaseRevision>>
  _caseRevisionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.caseRevisions,
    aliasName: 'farm__id__case_revision__farm_id',
  );

  $$CaseRevisionsTableProcessedTableManager get caseRevisionsRefs {
    final manager = $$CaseRevisionsTableTableManager(
      $_db,
      $_db.caseRevisions,
    ).filter((f) => f.farmId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_caseRevisionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RecommendationsTable, List<Recommendation>>
  _recommendationsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.recommendations,
    aliasName: 'farm__id__recommendation__farm_id',
  );

  $$RecommendationsTableProcessedTableManager get recommendationsRefs {
    final manager = $$RecommendationsTableTableManager(
      $_db,
      $_db.recommendations,
    ).filter((f) => f.farmId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _recommendationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ReferralsTable, List<ReferralRow>>
  _referralsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.referrals,
    aliasName: 'farm__id__referral__farm_id',
  );

  $$ReferralsTableProcessedTableManager get referralsRefs {
    final manager = $$ReferralsTableTableManager(
      $_db,
      $_db.referrals,
    ).filter((f) => f.farmId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_referralsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DecisionsTable, List<Decision>>
  _decisionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.decisions,
    aliasName: 'farm__id__decision__farm_id',
  );

  $$DecisionsTableProcessedTableManager get decisionsRefs {
    final manager = $$DecisionsTableTableManager(
      $_db,
      $_db.decisions,
    ).filter((f) => f.farmId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_decisionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$OutcomesTable, List<Outcome>> _outcomesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.outcomes,
    aliasName: 'farm__id__outcome__farm_id',
  );

  $$OutcomesTableProcessedTableManager get outcomesRefs {
    final manager = $$OutcomesTableTableManager(
      $_db,
      $_db.outcomes,
    ).filter((f) => f.farmId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_outcomesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LearningCountsTable, List<LearningCount>>
  _learningCountsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.learningCounts,
    aliasName: 'farm__id__learning_count__farm_id',
  );

  $$LearningCountsTableProcessedTableManager get learningCountsRefs {
    final manager = $$LearningCountsTableTableManager(
      $_db,
      $_db.learningCounts,
    ).filter((f) => f.farmId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_learningCountsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LlmUsagesTable, List<LlmUsage>>
  _llmUsagesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.llmUsages,
    aliasName: 'farm__id__llm_usage__farm_id',
  );

  $$LlmUsagesTableProcessedTableManager get llmUsagesRefs {
    final manager = $$LlmUsagesTableTableManager(
      $_db,
      $_db.llmUsages,
    ).filter((f) => f.farmId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_llmUsagesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MessagesTable, List<ChatMessage>>
  _messagesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.messages,
    aliasName: 'farm__id__message__farm_id',
  );

  $$MessagesTableProcessedTableManager get messagesRefs {
    final manager = $$MessagesTableTableManager(
      $_db,
      $_db.messages,
    ).filter((f) => f.farmId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_messagesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ExtractionRowsTable, List<ExtractionRow>>
  _extractionRowsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.extractionRows,
    aliasName: 'farm__id__extraction__farm_id',
  );

  $$ExtractionRowsTableProcessedTableManager get extractionRowsRefs {
    final manager = $$ExtractionRowsTableTableManager(
      $_db,
      $_db.extractionRows,
    ).filter((f) => f.farmId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_extractionRowsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$FarmsTableFilterComposer extends Composer<_$AppDatabase, $FarmsTable> {
  $$FarmsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get farmId => $composableBuilder(
    column: $table.farmId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get adm4Code => $composableBuilder(
    column: $table.adm4Code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lon => $composableBuilder(
    column: $table.lon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get eggPriceRp => $composableBuilder(
    column: $table.eggPriceRp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reminderMinute => $composableBuilder(
    column: $table.reminderMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get feedPriceRp => $composableBuilder(
    column: $table.feedPriceRp,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> kbUserSourcesRefs(
    Expression<bool> Function($$KbUserSourcesTableFilterComposer f) f,
  ) {
    final $$KbUserSourcesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.kbUserSources,
      getReferencedColumn: (t) => t.farmId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KbUserSourcesTableFilterComposer(
            $db: $db,
            $table: $db.kbUserSources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> kbUserChunksRefs(
    Expression<bool> Function($$KbUserChunksTableFilterComposer f) f,
  ) {
    final $$KbUserChunksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.kbUserChunks,
      getReferencedColumn: (t) => t.farmId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KbUserChunksTableFilterComposer(
            $db: $db,
            $table: $db.kbUserChunks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> breedProfilesRefs(
    Expression<bool> Function($$BreedProfilesTableFilterComposer f) f,
  ) {
    final $$BreedProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.breedProfiles,
      getReferencedColumn: (t) => t.farmId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BreedProfilesTableFilterComposer(
            $db: $db,
            $table: $db.breedProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> cohortsRefs(
    Expression<bool> Function($$CohortsTableFilterComposer f) f,
  ) {
    final $$CohortsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cohorts,
      getReferencedColumn: (t) => t.farmId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CohortsTableFilterComposer(
            $db: $db,
            $table: $db.cohorts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> dailyRecordsRefs(
    Expression<bool> Function($$DailyRecordsTableFilterComposer f) f,
  ) {
    final $$DailyRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dailyRecords,
      getReferencedColumn: (t) => t.farmId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DailyRecordsTableFilterComposer(
            $db: $db,
            $table: $db.dailyRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> eventsRefs(
    Expression<bool> Function($$EventsTableFilterComposer f) f,
  ) {
    final $$EventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.events,
      getReferencedColumn: (t) => t.farmId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventsTableFilterComposer(
            $db: $db,
            $table: $db.events,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> weatherDaysRefs(
    Expression<bool> Function($$WeatherDaysTableFilterComposer f) f,
  ) {
    final $$WeatherDaysTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.weatherDays,
      getReferencedColumn: (t) => t.farmId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WeatherDaysTableFilterComposer(
            $db: $db,
            $table: $db.weatherDays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> indicatorDaysRefs(
    Expression<bool> Function($$IndicatorDaysTableFilterComposer f) f,
  ) {
    final $$IndicatorDaysTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.indicatorDays,
      getReferencedColumn: (t) => t.farmId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IndicatorDaysTableFilterComposer(
            $db: $db,
            $table: $db.indicatorDays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> paramSetsRefs(
    Expression<bool> Function($$ParamSetsTableFilterComposer f) f,
  ) {
    final $$ParamSetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.paramSets,
      getReferencedColumn: (t) => t.farmId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ParamSetsTableFilterComposer(
            $db: $db,
            $table: $db.paramSets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> auditEntriesRefs(
    Expression<bool> Function($$AuditEntriesTableFilterComposer f) f,
  ) {
    final $$AuditEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.auditEntries,
      getReferencedColumn: (t) => t.farmId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AuditEntriesTableFilterComposer(
            $db: $db,
            $table: $db.auditEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> casesRefs(
    Expression<bool> Function($$CasesTableFilterComposer f) f,
  ) {
    final $$CasesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cases,
      getReferencedColumn: (t) => t.farmId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CasesTableFilterComposer(
            $db: $db,
            $table: $db.cases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> caseRevisionsRefs(
    Expression<bool> Function($$CaseRevisionsTableFilterComposer f) f,
  ) {
    final $$CaseRevisionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.caseRevisions,
      getReferencedColumn: (t) => t.farmId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CaseRevisionsTableFilterComposer(
            $db: $db,
            $table: $db.caseRevisions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> recommendationsRefs(
    Expression<bool> Function($$RecommendationsTableFilterComposer f) f,
  ) {
    final $$RecommendationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recommendations,
      getReferencedColumn: (t) => t.farmId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecommendationsTableFilterComposer(
            $db: $db,
            $table: $db.recommendations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> referralsRefs(
    Expression<bool> Function($$ReferralsTableFilterComposer f) f,
  ) {
    final $$ReferralsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.referrals,
      getReferencedColumn: (t) => t.farmId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReferralsTableFilterComposer(
            $db: $db,
            $table: $db.referrals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> decisionsRefs(
    Expression<bool> Function($$DecisionsTableFilterComposer f) f,
  ) {
    final $$DecisionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.decisions,
      getReferencedColumn: (t) => t.farmId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecisionsTableFilterComposer(
            $db: $db,
            $table: $db.decisions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> outcomesRefs(
    Expression<bool> Function($$OutcomesTableFilterComposer f) f,
  ) {
    final $$OutcomesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outcomes,
      getReferencedColumn: (t) => t.farmId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutcomesTableFilterComposer(
            $db: $db,
            $table: $db.outcomes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> learningCountsRefs(
    Expression<bool> Function($$LearningCountsTableFilterComposer f) f,
  ) {
    final $$LearningCountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.learningCounts,
      getReferencedColumn: (t) => t.farmId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LearningCountsTableFilterComposer(
            $db: $db,
            $table: $db.learningCounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> llmUsagesRefs(
    Expression<bool> Function($$LlmUsagesTableFilterComposer f) f,
  ) {
    final $$LlmUsagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.llmUsages,
      getReferencedColumn: (t) => t.farmId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LlmUsagesTableFilterComposer(
            $db: $db,
            $table: $db.llmUsages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> messagesRefs(
    Expression<bool> Function($$MessagesTableFilterComposer f) f,
  ) {
    final $$MessagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.messages,
      getReferencedColumn: (t) => t.farmId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessagesTableFilterComposer(
            $db: $db,
            $table: $db.messages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> extractionRowsRefs(
    Expression<bool> Function($$ExtractionRowsTableFilterComposer f) f,
  ) {
    final $$ExtractionRowsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.extractionRows,
      getReferencedColumn: (t) => t.farmId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExtractionRowsTableFilterComposer(
            $db: $db,
            $table: $db.extractionRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FarmsTableOrderingComposer
    extends Composer<_$AppDatabase, $FarmsTable> {
  $$FarmsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get farmId => $composableBuilder(
    column: $table.farmId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get adm4Code => $composableBuilder(
    column: $table.adm4Code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lon => $composableBuilder(
    column: $table.lon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get eggPriceRp => $composableBuilder(
    column: $table.eggPriceRp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reminderMinute => $composableBuilder(
    column: $table.reminderMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get feedPriceRp => $composableBuilder(
    column: $table.feedPriceRp,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FarmsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FarmsTable> {
  $$FarmsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get farmId =>
      $composableBuilder(column: $table.farmId, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get adm4Code =>
      $composableBuilder(column: $table.adm4Code, builder: (column) => column);

  GeneratedColumn<double> get lat =>
      $composableBuilder(column: $table.lat, builder: (column) => column);

  GeneratedColumn<double> get lon =>
      $composableBuilder(column: $table.lon, builder: (column) => column);

  GeneratedColumn<int> get eggPriceRp => $composableBuilder(
    column: $table.eggPriceRp,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reminderMinute => $composableBuilder(
    column: $table.reminderMinute,
    builder: (column) => column,
  );

  GeneratedColumn<int> get feedPriceRp => $composableBuilder(
    column: $table.feedPriceRp,
    builder: (column) => column,
  );

  Expression<T> kbUserSourcesRefs<T extends Object>(
    Expression<T> Function($$KbUserSourcesTableAnnotationComposer a) f,
  ) {
    final $$KbUserSourcesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.kbUserSources,
      getReferencedColumn: (t) => t.farmId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KbUserSourcesTableAnnotationComposer(
            $db: $db,
            $table: $db.kbUserSources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> kbUserChunksRefs<T extends Object>(
    Expression<T> Function($$KbUserChunksTableAnnotationComposer a) f,
  ) {
    final $$KbUserChunksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.kbUserChunks,
      getReferencedColumn: (t) => t.farmId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KbUserChunksTableAnnotationComposer(
            $db: $db,
            $table: $db.kbUserChunks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> breedProfilesRefs<T extends Object>(
    Expression<T> Function($$BreedProfilesTableAnnotationComposer a) f,
  ) {
    final $$BreedProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.breedProfiles,
      getReferencedColumn: (t) => t.farmId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BreedProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.breedProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> cohortsRefs<T extends Object>(
    Expression<T> Function($$CohortsTableAnnotationComposer a) f,
  ) {
    final $$CohortsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cohorts,
      getReferencedColumn: (t) => t.farmId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CohortsTableAnnotationComposer(
            $db: $db,
            $table: $db.cohorts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> dailyRecordsRefs<T extends Object>(
    Expression<T> Function($$DailyRecordsTableAnnotationComposer a) f,
  ) {
    final $$DailyRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dailyRecords,
      getReferencedColumn: (t) => t.farmId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DailyRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.dailyRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> eventsRefs<T extends Object>(
    Expression<T> Function($$EventsTableAnnotationComposer a) f,
  ) {
    final $$EventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.events,
      getReferencedColumn: (t) => t.farmId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventsTableAnnotationComposer(
            $db: $db,
            $table: $db.events,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> weatherDaysRefs<T extends Object>(
    Expression<T> Function($$WeatherDaysTableAnnotationComposer a) f,
  ) {
    final $$WeatherDaysTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.weatherDays,
      getReferencedColumn: (t) => t.farmId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WeatherDaysTableAnnotationComposer(
            $db: $db,
            $table: $db.weatherDays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> indicatorDaysRefs<T extends Object>(
    Expression<T> Function($$IndicatorDaysTableAnnotationComposer a) f,
  ) {
    final $$IndicatorDaysTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.indicatorDays,
      getReferencedColumn: (t) => t.farmId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IndicatorDaysTableAnnotationComposer(
            $db: $db,
            $table: $db.indicatorDays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> paramSetsRefs<T extends Object>(
    Expression<T> Function($$ParamSetsTableAnnotationComposer a) f,
  ) {
    final $$ParamSetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.paramSets,
      getReferencedColumn: (t) => t.farmId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ParamSetsTableAnnotationComposer(
            $db: $db,
            $table: $db.paramSets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> auditEntriesRefs<T extends Object>(
    Expression<T> Function($$AuditEntriesTableAnnotationComposer a) f,
  ) {
    final $$AuditEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.auditEntries,
      getReferencedColumn: (t) => t.farmId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AuditEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.auditEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> casesRefs<T extends Object>(
    Expression<T> Function($$CasesTableAnnotationComposer a) f,
  ) {
    final $$CasesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cases,
      getReferencedColumn: (t) => t.farmId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CasesTableAnnotationComposer(
            $db: $db,
            $table: $db.cases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> caseRevisionsRefs<T extends Object>(
    Expression<T> Function($$CaseRevisionsTableAnnotationComposer a) f,
  ) {
    final $$CaseRevisionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.caseRevisions,
      getReferencedColumn: (t) => t.farmId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CaseRevisionsTableAnnotationComposer(
            $db: $db,
            $table: $db.caseRevisions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> recommendationsRefs<T extends Object>(
    Expression<T> Function($$RecommendationsTableAnnotationComposer a) f,
  ) {
    final $$RecommendationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recommendations,
      getReferencedColumn: (t) => t.farmId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecommendationsTableAnnotationComposer(
            $db: $db,
            $table: $db.recommendations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> referralsRefs<T extends Object>(
    Expression<T> Function($$ReferralsTableAnnotationComposer a) f,
  ) {
    final $$ReferralsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.referrals,
      getReferencedColumn: (t) => t.farmId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReferralsTableAnnotationComposer(
            $db: $db,
            $table: $db.referrals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> decisionsRefs<T extends Object>(
    Expression<T> Function($$DecisionsTableAnnotationComposer a) f,
  ) {
    final $$DecisionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.decisions,
      getReferencedColumn: (t) => t.farmId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecisionsTableAnnotationComposer(
            $db: $db,
            $table: $db.decisions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> outcomesRefs<T extends Object>(
    Expression<T> Function($$OutcomesTableAnnotationComposer a) f,
  ) {
    final $$OutcomesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outcomes,
      getReferencedColumn: (t) => t.farmId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutcomesTableAnnotationComposer(
            $db: $db,
            $table: $db.outcomes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> learningCountsRefs<T extends Object>(
    Expression<T> Function($$LearningCountsTableAnnotationComposer a) f,
  ) {
    final $$LearningCountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.learningCounts,
      getReferencedColumn: (t) => t.farmId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LearningCountsTableAnnotationComposer(
            $db: $db,
            $table: $db.learningCounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> llmUsagesRefs<T extends Object>(
    Expression<T> Function($$LlmUsagesTableAnnotationComposer a) f,
  ) {
    final $$LlmUsagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.llmUsages,
      getReferencedColumn: (t) => t.farmId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LlmUsagesTableAnnotationComposer(
            $db: $db,
            $table: $db.llmUsages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> messagesRefs<T extends Object>(
    Expression<T> Function($$MessagesTableAnnotationComposer a) f,
  ) {
    final $$MessagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.messages,
      getReferencedColumn: (t) => t.farmId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessagesTableAnnotationComposer(
            $db: $db,
            $table: $db.messages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> extractionRowsRefs<T extends Object>(
    Expression<T> Function($$ExtractionRowsTableAnnotationComposer a) f,
  ) {
    final $$ExtractionRowsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.extractionRows,
      getReferencedColumn: (t) => t.farmId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExtractionRowsTableAnnotationComposer(
            $db: $db,
            $table: $db.extractionRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FarmsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FarmsTable,
          Farm,
          $$FarmsTableFilterComposer,
          $$FarmsTableOrderingComposer,
          $$FarmsTableAnnotationComposer,
          $$FarmsTableCreateCompanionBuilder,
          $$FarmsTableUpdateCompanionBuilder,
          (Farm, $$FarmsTableReferences),
          Farm,
          PrefetchHooks Function({
            bool kbUserSourcesRefs,
            bool kbUserChunksRefs,
            bool breedProfilesRefs,
            bool cohortsRefs,
            bool dailyRecordsRefs,
            bool eventsRefs,
            bool weatherDaysRefs,
            bool indicatorDaysRefs,
            bool paramSetsRefs,
            bool auditEntriesRefs,
            bool casesRefs,
            bool caseRevisionsRefs,
            bool recommendationsRefs,
            bool referralsRefs,
            bool decisionsRefs,
            bool outcomesRefs,
            bool learningCountsRefs,
            bool llmUsagesRefs,
            bool messagesRefs,
            bool extractionRowsRefs,
          })
        > {
  $$FarmsTableTableManager(_$AppDatabase db, $FarmsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FarmsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FarmsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FarmsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> farmId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> adm4Code = const Value.absent(),
                Value<double?> lat = const Value.absent(),
                Value<double?> lon = const Value.absent(),
                Value<int?> eggPriceRp = const Value.absent(),
                Value<int?> reminderMinute = const Value.absent(),
                Value<int?> feedPriceRp = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FarmsCompanion(
                id: id,
                farmId: farmId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                name: name,
                adm4Code: adm4Code,
                lat: lat,
                lon: lon,
                eggPriceRp: eggPriceRp,
                reminderMinute: reminderMinute,
                feedPriceRp: feedPriceRp,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String farmId,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                required String name,
                Value<String?> adm4Code = const Value.absent(),
                Value<double?> lat = const Value.absent(),
                Value<double?> lon = const Value.absent(),
                Value<int?> eggPriceRp = const Value.absent(),
                Value<int?> reminderMinute = const Value.absent(),
                Value<int?> feedPriceRp = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FarmsCompanion.insert(
                id: id,
                farmId: farmId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                name: name,
                adm4Code: adm4Code,
                lat: lat,
                lon: lon,
                eggPriceRp: eggPriceRp,
                reminderMinute: reminderMinute,
                feedPriceRp: feedPriceRp,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FarmsTable, Farm>(table),
                  $$FarmsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                kbUserSourcesRefs = false,
                kbUserChunksRefs = false,
                breedProfilesRefs = false,
                cohortsRefs = false,
                dailyRecordsRefs = false,
                eventsRefs = false,
                weatherDaysRefs = false,
                indicatorDaysRefs = false,
                paramSetsRefs = false,
                auditEntriesRefs = false,
                casesRefs = false,
                caseRevisionsRefs = false,
                recommendationsRefs = false,
                referralsRefs = false,
                decisionsRefs = false,
                outcomesRefs = false,
                learningCountsRefs = false,
                llmUsagesRefs = false,
                messagesRefs = false,
                extractionRowsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (kbUserSourcesRefs) db.kbUserSources,
                    if (kbUserChunksRefs) db.kbUserChunks,
                    if (breedProfilesRefs) db.breedProfiles,
                    if (cohortsRefs) db.cohorts,
                    if (dailyRecordsRefs) db.dailyRecords,
                    if (eventsRefs) db.events,
                    if (weatherDaysRefs) db.weatherDays,
                    if (indicatorDaysRefs) db.indicatorDays,
                    if (paramSetsRefs) db.paramSets,
                    if (auditEntriesRefs) db.auditEntries,
                    if (casesRefs) db.cases,
                    if (caseRevisionsRefs) db.caseRevisions,
                    if (recommendationsRefs) db.recommendations,
                    if (referralsRefs) db.referrals,
                    if (decisionsRefs) db.decisions,
                    if (outcomesRefs) db.outcomes,
                    if (learningCountsRefs) db.learningCounts,
                    if (llmUsagesRefs) db.llmUsages,
                    if (messagesRefs) db.messages,
                    if (extractionRowsRefs) db.extractionRows,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (kbUserSourcesRefs)
                        await $_getPrefetchedDataByColumns<
                          Farm,
                          $FarmsTable,
                          KbUserSource,
                          $KbUserSourcesTable
                        >(
                          currentTable: table,
                          referencedTable: $$FarmsTableReferences
                              ._kbUserSourcesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FarmsTableReferences(
                                db,
                                table,
                                p0,
                              ).kbUserSourcesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'farm_id',
                          typedResults: items,
                        ),
                      if (kbUserChunksRefs)
                        await $_getPrefetchedDataByColumns<
                          Farm,
                          $FarmsTable,
                          KbUserChunk,
                          $KbUserChunksTable
                        >(
                          currentTable: table,
                          referencedTable: $$FarmsTableReferences
                              ._kbUserChunksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FarmsTableReferences(
                                db,
                                table,
                                p0,
                              ).kbUserChunksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'farm_id',
                          typedResults: items,
                        ),
                      if (breedProfilesRefs)
                        await $_getPrefetchedDataByColumns<
                          Farm,
                          $FarmsTable,
                          BreedProfile,
                          $BreedProfilesTable
                        >(
                          currentTable: table,
                          referencedTable: $$FarmsTableReferences
                              ._breedProfilesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FarmsTableReferences(
                                db,
                                table,
                                p0,
                              ).breedProfilesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'farm_id',
                          typedResults: items,
                        ),
                      if (cohortsRefs)
                        await $_getPrefetchedDataByColumns<
                          Farm,
                          $FarmsTable,
                          Cohort,
                          $CohortsTable
                        >(
                          currentTable: table,
                          referencedTable: $$FarmsTableReferences
                              ._cohortsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FarmsTableReferences(db, table, p0).cohortsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'farm_id',
                          typedResults: items,
                        ),
                      if (dailyRecordsRefs)
                        await $_getPrefetchedDataByColumns<
                          Farm,
                          $FarmsTable,
                          DailyRecord,
                          $DailyRecordsTable
                        >(
                          currentTable: table,
                          referencedTable: $$FarmsTableReferences
                              ._dailyRecordsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FarmsTableReferences(
                                db,
                                table,
                                p0,
                              ).dailyRecordsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'farm_id',
                          typedResults: items,
                        ),
                      if (eventsRefs)
                        await $_getPrefetchedDataByColumns<
                          Farm,
                          $FarmsTable,
                          FarmEvent,
                          $EventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$FarmsTableReferences
                              ._eventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FarmsTableReferences(db, table, p0).eventsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'farm_id',
                          typedResults: items,
                        ),
                      if (weatherDaysRefs)
                        await $_getPrefetchedDataByColumns<
                          Farm,
                          $FarmsTable,
                          WeatherDay,
                          $WeatherDaysTable
                        >(
                          currentTable: table,
                          referencedTable: $$FarmsTableReferences
                              ._weatherDaysRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FarmsTableReferences(
                                db,
                                table,
                                p0,
                              ).weatherDaysRefs,
                          currentColumn: 'id',
                          referencedColumn: 'farm_id',
                          typedResults: items,
                        ),
                      if (indicatorDaysRefs)
                        await $_getPrefetchedDataByColumns<
                          Farm,
                          $FarmsTable,
                          IndicatorDay,
                          $IndicatorDaysTable
                        >(
                          currentTable: table,
                          referencedTable: $$FarmsTableReferences
                              ._indicatorDaysRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FarmsTableReferences(
                                db,
                                table,
                                p0,
                              ).indicatorDaysRefs,
                          currentColumn: 'id',
                          referencedColumn: 'farm_id',
                          typedResults: items,
                        ),
                      if (paramSetsRefs)
                        await $_getPrefetchedDataByColumns<
                          Farm,
                          $FarmsTable,
                          ParamSet,
                          $ParamSetsTable
                        >(
                          currentTable: table,
                          referencedTable: $$FarmsTableReferences
                              ._paramSetsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FarmsTableReferences(
                                db,
                                table,
                                p0,
                              ).paramSetsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'farm_id',
                          typedResults: items,
                        ),
                      if (auditEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          Farm,
                          $FarmsTable,
                          AuditEntry,
                          $AuditEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$FarmsTableReferences
                              ._auditEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FarmsTableReferences(
                                db,
                                table,
                                p0,
                              ).auditEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'farm_id',
                          typedResults: items,
                        ),
                      if (casesRefs)
                        await $_getPrefetchedDataByColumns<
                          Farm,
                          $FarmsTable,
                          CaseRecord,
                          $CasesTable
                        >(
                          currentTable: table,
                          referencedTable: $$FarmsTableReferences
                              ._casesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FarmsTableReferences(db, table, p0).casesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'farm_id',
                          typedResults: items,
                        ),
                      if (caseRevisionsRefs)
                        await $_getPrefetchedDataByColumns<
                          Farm,
                          $FarmsTable,
                          CaseRevision,
                          $CaseRevisionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$FarmsTableReferences
                              ._caseRevisionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FarmsTableReferences(
                                db,
                                table,
                                p0,
                              ).caseRevisionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'farm_id',
                          typedResults: items,
                        ),
                      if (recommendationsRefs)
                        await $_getPrefetchedDataByColumns<
                          Farm,
                          $FarmsTable,
                          Recommendation,
                          $RecommendationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$FarmsTableReferences
                              ._recommendationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FarmsTableReferences(
                                db,
                                table,
                                p0,
                              ).recommendationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'farm_id',
                          typedResults: items,
                        ),
                      if (referralsRefs)
                        await $_getPrefetchedDataByColumns<
                          Farm,
                          $FarmsTable,
                          ReferralRow,
                          $ReferralsTable
                        >(
                          currentTable: table,
                          referencedTable: $$FarmsTableReferences
                              ._referralsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FarmsTableReferences(
                                db,
                                table,
                                p0,
                              ).referralsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'farm_id',
                          typedResults: items,
                        ),
                      if (decisionsRefs)
                        await $_getPrefetchedDataByColumns<
                          Farm,
                          $FarmsTable,
                          Decision,
                          $DecisionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$FarmsTableReferences
                              ._decisionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FarmsTableReferences(
                                db,
                                table,
                                p0,
                              ).decisionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'farm_id',
                          typedResults: items,
                        ),
                      if (outcomesRefs)
                        await $_getPrefetchedDataByColumns<
                          Farm,
                          $FarmsTable,
                          Outcome,
                          $OutcomesTable
                        >(
                          currentTable: table,
                          referencedTable: $$FarmsTableReferences
                              ._outcomesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FarmsTableReferences(
                                db,
                                table,
                                p0,
                              ).outcomesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'farm_id',
                          typedResults: items,
                        ),
                      if (learningCountsRefs)
                        await $_getPrefetchedDataByColumns<
                          Farm,
                          $FarmsTable,
                          LearningCount,
                          $LearningCountsTable
                        >(
                          currentTable: table,
                          referencedTable: $$FarmsTableReferences
                              ._learningCountsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FarmsTableReferences(
                                db,
                                table,
                                p0,
                              ).learningCountsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'farm_id',
                          typedResults: items,
                        ),
                      if (llmUsagesRefs)
                        await $_getPrefetchedDataByColumns<
                          Farm,
                          $FarmsTable,
                          LlmUsage,
                          $LlmUsagesTable
                        >(
                          currentTable: table,
                          referencedTable: $$FarmsTableReferences
                              ._llmUsagesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FarmsTableReferences(
                                db,
                                table,
                                p0,
                              ).llmUsagesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'farm_id',
                          typedResults: items,
                        ),
                      if (messagesRefs)
                        await $_getPrefetchedDataByColumns<
                          Farm,
                          $FarmsTable,
                          ChatMessage,
                          $MessagesTable
                        >(
                          currentTable: table,
                          referencedTable: $$FarmsTableReferences
                              ._messagesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FarmsTableReferences(
                                db,
                                table,
                                p0,
                              ).messagesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'farm_id',
                          typedResults: items,
                        ),
                      if (extractionRowsRefs)
                        await $_getPrefetchedDataByColumns<
                          Farm,
                          $FarmsTable,
                          ExtractionRow,
                          $ExtractionRowsTable
                        >(
                          currentTable: table,
                          referencedTable: $$FarmsTableReferences
                              ._extractionRowsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FarmsTableReferences(
                                db,
                                table,
                                p0,
                              ).extractionRowsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'farm_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$FarmsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FarmsTable,
      Farm,
      $$FarmsTableFilterComposer,
      $$FarmsTableOrderingComposer,
      $$FarmsTableAnnotationComposer,
      $$FarmsTableCreateCompanionBuilder,
      $$FarmsTableUpdateCompanionBuilder,
      (Farm, $$FarmsTableReferences),
      Farm,
      PrefetchHooks Function({
        bool kbUserSourcesRefs,
        bool kbUserChunksRefs,
        bool breedProfilesRefs,
        bool cohortsRefs,
        bool dailyRecordsRefs,
        bool eventsRefs,
        bool weatherDaysRefs,
        bool indicatorDaysRefs,
        bool paramSetsRefs,
        bool auditEntriesRefs,
        bool casesRefs,
        bool caseRevisionsRefs,
        bool recommendationsRefs,
        bool referralsRefs,
        bool decisionsRefs,
        bool outcomesRefs,
        bool learningCountsRefs,
        bool llmUsagesRefs,
        bool messagesRefs,
        bool extractionRowsRefs,
      })
    >;
typedef $$KbUserSourcesTableCreateCompanionBuilder =
    KbUserSourcesCompanion Function({
      required String id,
      required String farmId,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      required String title,
      Value<String?> publisher,
      Value<String?> year,
      required KbOrigin origin,
      Value<bool> enabled,
      Value<int> rowid,
    });
typedef $$KbUserSourcesTableUpdateCompanionBuilder =
    KbUserSourcesCompanion Function({
      Value<String> id,
      Value<String> farmId,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<String> title,
      Value<String?> publisher,
      Value<String?> year,
      Value<KbOrigin> origin,
      Value<bool> enabled,
      Value<int> rowid,
    });

final class $$KbUserSourcesTableReferences
    extends BaseReferences<_$AppDatabase, $KbUserSourcesTable, KbUserSource> {
  $$KbUserSourcesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $FarmsTable _farmIdTable(_$AppDatabase db) =>
      db.farms.createAlias('kb_user_source__farm_id__farm__id');

  $$FarmsTableProcessedTableManager get farmId {
    final $_column = $_itemColumn<String>('farm_id')!;

    final manager = $$FarmsTableTableManager(
      $_db,
      $_db.farms,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_farmIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$KbUserChunksTable, List<KbUserChunk>>
  _kbUserChunksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.kbUserChunks,
    aliasName: 'kb_user_source__id__kb_user_chunk__source_id',
  );

  $$KbUserChunksTableProcessedTableManager get kbUserChunksRefs {
    final manager = $$KbUserChunksTableTableManager(
      $_db,
      $_db.kbUserChunks,
    ).filter((f) => f.sourceId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_kbUserChunksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$KbUserSourcesTableFilterComposer
    extends Composer<_$AppDatabase, $KbUserSourcesTable> {
  $$KbUserSourcesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get publisher => $composableBuilder(
    column: $table.publisher,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<KbOrigin, KbOrigin, String> get origin =>
      $composableBuilder(
        column: $table.origin,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  $$FarmsTableFilterComposer get farmId {
    final $$FarmsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableFilterComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> kbUserChunksRefs(
    Expression<bool> Function($$KbUserChunksTableFilterComposer f) f,
  ) {
    final $$KbUserChunksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.kbUserChunks,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KbUserChunksTableFilterComposer(
            $db: $db,
            $table: $db.kbUserChunks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$KbUserSourcesTableOrderingComposer
    extends Composer<_$AppDatabase, $KbUserSourcesTable> {
  $$KbUserSourcesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get publisher => $composableBuilder(
    column: $table.publisher,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  $$FarmsTableOrderingComposer get farmId {
    final $$FarmsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableOrderingComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$KbUserSourcesTableAnnotationComposer
    extends Composer<_$AppDatabase, $KbUserSourcesTable> {
  $$KbUserSourcesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get publisher =>
      $composableBuilder(column: $table.publisher, builder: (column) => column);

  GeneratedColumn<String> get year =>
      $composableBuilder(column: $table.year, builder: (column) => column);

  GeneratedColumnWithTypeConverter<KbOrigin, String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  $$FarmsTableAnnotationComposer get farmId {
    final $$FarmsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableAnnotationComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> kbUserChunksRefs<T extends Object>(
    Expression<T> Function($$KbUserChunksTableAnnotationComposer a) f,
  ) {
    final $$KbUserChunksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.kbUserChunks,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KbUserChunksTableAnnotationComposer(
            $db: $db,
            $table: $db.kbUserChunks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$KbUserSourcesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $KbUserSourcesTable,
          KbUserSource,
          $$KbUserSourcesTableFilterComposer,
          $$KbUserSourcesTableOrderingComposer,
          $$KbUserSourcesTableAnnotationComposer,
          $$KbUserSourcesTableCreateCompanionBuilder,
          $$KbUserSourcesTableUpdateCompanionBuilder,
          (KbUserSource, $$KbUserSourcesTableReferences),
          KbUserSource,
          PrefetchHooks Function({bool farmId, bool kbUserChunksRefs})
        > {
  $$KbUserSourcesTableTableManager(_$AppDatabase db, $KbUserSourcesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KbUserSourcesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KbUserSourcesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KbUserSourcesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> farmId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> publisher = const Value.absent(),
                Value<String?> year = const Value.absent(),
                Value<KbOrigin> origin = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KbUserSourcesCompanion(
                id: id,
                farmId: farmId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                title: title,
                publisher: publisher,
                year: year,
                origin: origin,
                enabled: enabled,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String farmId,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                required String title,
                Value<String?> publisher = const Value.absent(),
                Value<String?> year = const Value.absent(),
                required KbOrigin origin,
                Value<bool> enabled = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KbUserSourcesCompanion.insert(
                id: id,
                farmId: farmId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                title: title,
                publisher: publisher,
                year: year,
                origin: origin,
                enabled: enabled,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KbUserSourcesTable, KbUserSource>(table),
                  $$KbUserSourcesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({farmId = false, kbUserChunksRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (kbUserChunksRefs) db.kbUserChunks],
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
                    if (farmId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.farmId,
                        referencedTable: $$KbUserSourcesTableReferences
                            ._farmIdTable(db),
                        referencedColumn: $$KbUserSourcesTableReferences
                            ._farmIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (kbUserChunksRefs)
                    await $_getPrefetchedDataByColumns<
                      KbUserSource,
                      $KbUserSourcesTable,
                      KbUserChunk,
                      $KbUserChunksTable
                    >(
                      currentTable: table,
                      referencedTable: $$KbUserSourcesTableReferences
                          ._kbUserChunksRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$KbUserSourcesTableReferences(
                            db,
                            table,
                            p0,
                          ).kbUserChunksRefs,
                      currentColumn: 'id',
                      referencedColumn: 'source_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$KbUserSourcesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $KbUserSourcesTable,
      KbUserSource,
      $$KbUserSourcesTableFilterComposer,
      $$KbUserSourcesTableOrderingComposer,
      $$KbUserSourcesTableAnnotationComposer,
      $$KbUserSourcesTableCreateCompanionBuilder,
      $$KbUserSourcesTableUpdateCompanionBuilder,
      (KbUserSource, $$KbUserSourcesTableReferences),
      KbUserSource,
      PrefetchHooks Function({bool farmId, bool kbUserChunksRefs})
    >;
typedef $$KbUserChunksTableCreateCompanionBuilder =
    KbUserChunksCompanion Function({
      required String id,
      required String farmId,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rid,
      required String sourceId,
      required int ordinal,
      required String title,
      required String heading,
      required String body,
      required String topics,
      required String synonyms,
      required String hash,
      Value<Uint8List?> embedding,
      Value<String?> embedModel,
      required bool excludedFromAnswers,
    });
typedef $$KbUserChunksTableUpdateCompanionBuilder =
    KbUserChunksCompanion Function({
      Value<String> id,
      Value<String> farmId,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rid,
      Value<String> sourceId,
      Value<int> ordinal,
      Value<String> title,
      Value<String> heading,
      Value<String> body,
      Value<String> topics,
      Value<String> synonyms,
      Value<String> hash,
      Value<Uint8List?> embedding,
      Value<String?> embedModel,
      Value<bool> excludedFromAnswers,
    });

final class $$KbUserChunksTableReferences
    extends BaseReferences<_$AppDatabase, $KbUserChunksTable, KbUserChunk> {
  $$KbUserChunksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $FarmsTable _farmIdTable(_$AppDatabase db) =>
      db.farms.createAlias('kb_user_chunk__farm_id__farm__id');

  $$FarmsTableProcessedTableManager get farmId {
    final $_column = $_itemColumn<String>('farm_id')!;

    final manager = $$FarmsTableTableManager(
      $_db,
      $_db.farms,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_farmIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $KbUserSourcesTable _sourceIdTable(_$AppDatabase db) => db
      .kbUserSources
      .createAlias('kb_user_chunk__source_id__kb_user_source__id');

  $$KbUserSourcesTableProcessedTableManager get sourceId {
    final $_column = $_itemColumn<String>('source_id')!;

    final manager = $$KbUserSourcesTableTableManager(
      $_db,
      $_db.kbUserSources,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sourceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$KbUserChunksTableFilterComposer
    extends Composer<_$AppDatabase, $KbUserChunksTable> {
  $$KbUserChunksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rid => $composableBuilder(
    column: $table.rid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ordinal => $composableBuilder(
    column: $table.ordinal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get heading => $composableBuilder(
    column: $table.heading,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get topics => $composableBuilder(
    column: $table.topics,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get synonyms => $composableBuilder(
    column: $table.synonyms,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hash => $composableBuilder(
    column: $table.hash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get embedding => $composableBuilder(
    column: $table.embedding,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get embedModel => $composableBuilder(
    column: $table.embedModel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get excludedFromAnswers => $composableBuilder(
    column: $table.excludedFromAnswers,
    builder: (column) => ColumnFilters(column),
  );

  $$FarmsTableFilterComposer get farmId {
    final $$FarmsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableFilterComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$KbUserSourcesTableFilterComposer get sourceId {
    final $$KbUserSourcesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.kbUserSources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KbUserSourcesTableFilterComposer(
            $db: $db,
            $table: $db.kbUserSources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$KbUserChunksTableOrderingComposer
    extends Composer<_$AppDatabase, $KbUserChunksTable> {
  $$KbUserChunksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rid => $composableBuilder(
    column: $table.rid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ordinal => $composableBuilder(
    column: $table.ordinal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get heading => $composableBuilder(
    column: $table.heading,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get topics => $composableBuilder(
    column: $table.topics,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get synonyms => $composableBuilder(
    column: $table.synonyms,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hash => $composableBuilder(
    column: $table.hash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get embedding => $composableBuilder(
    column: $table.embedding,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get embedModel => $composableBuilder(
    column: $table.embedModel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get excludedFromAnswers => $composableBuilder(
    column: $table.excludedFromAnswers,
    builder: (column) => ColumnOrderings(column),
  );

  $$FarmsTableOrderingComposer get farmId {
    final $$FarmsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableOrderingComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$KbUserSourcesTableOrderingComposer get sourceId {
    final $$KbUserSourcesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.kbUserSources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KbUserSourcesTableOrderingComposer(
            $db: $db,
            $table: $db.kbUserSources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$KbUserChunksTableAnnotationComposer
    extends Composer<_$AppDatabase, $KbUserChunksTable> {
  $$KbUserChunksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get rid =>
      $composableBuilder(column: $table.rid, builder: (column) => column);

  GeneratedColumn<int> get ordinal =>
      $composableBuilder(column: $table.ordinal, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get heading =>
      $composableBuilder(column: $table.heading, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get topics =>
      $composableBuilder(column: $table.topics, builder: (column) => column);

  GeneratedColumn<String> get synonyms =>
      $composableBuilder(column: $table.synonyms, builder: (column) => column);

  GeneratedColumn<String> get hash =>
      $composableBuilder(column: $table.hash, builder: (column) => column);

  GeneratedColumn<Uint8List> get embedding =>
      $composableBuilder(column: $table.embedding, builder: (column) => column);

  GeneratedColumn<String> get embedModel => $composableBuilder(
    column: $table.embedModel,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get excludedFromAnswers => $composableBuilder(
    column: $table.excludedFromAnswers,
    builder: (column) => column,
  );

  $$FarmsTableAnnotationComposer get farmId {
    final $$FarmsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableAnnotationComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$KbUserSourcesTableAnnotationComposer get sourceId {
    final $$KbUserSourcesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.kbUserSources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KbUserSourcesTableAnnotationComposer(
            $db: $db,
            $table: $db.kbUserSources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$KbUserChunksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $KbUserChunksTable,
          KbUserChunk,
          $$KbUserChunksTableFilterComposer,
          $$KbUserChunksTableOrderingComposer,
          $$KbUserChunksTableAnnotationComposer,
          $$KbUserChunksTableCreateCompanionBuilder,
          $$KbUserChunksTableUpdateCompanionBuilder,
          (KbUserChunk, $$KbUserChunksTableReferences),
          KbUserChunk,
          PrefetchHooks Function({bool farmId, bool sourceId})
        > {
  $$KbUserChunksTableTableManager(_$AppDatabase db, $KbUserChunksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KbUserChunksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KbUserChunksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KbUserChunksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> farmId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rid = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
                Value<int> ordinal = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> heading = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String> topics = const Value.absent(),
                Value<String> synonyms = const Value.absent(),
                Value<String> hash = const Value.absent(),
                Value<Uint8List?> embedding = const Value.absent(),
                Value<String?> embedModel = const Value.absent(),
                Value<bool> excludedFromAnswers = const Value.absent(),
              }) => KbUserChunksCompanion(
                id: id,
                farmId: farmId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rid: rid,
                sourceId: sourceId,
                ordinal: ordinal,
                title: title,
                heading: heading,
                body: body,
                topics: topics,
                synonyms: synonyms,
                hash: hash,
                embedding: embedding,
                embedModel: embedModel,
                excludedFromAnswers: excludedFromAnswers,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String farmId,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rid = const Value.absent(),
                required String sourceId,
                required int ordinal,
                required String title,
                required String heading,
                required String body,
                required String topics,
                required String synonyms,
                required String hash,
                Value<Uint8List?> embedding = const Value.absent(),
                Value<String?> embedModel = const Value.absent(),
                required bool excludedFromAnswers,
              }) => KbUserChunksCompanion.insert(
                id: id,
                farmId: farmId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rid: rid,
                sourceId: sourceId,
                ordinal: ordinal,
                title: title,
                heading: heading,
                body: body,
                topics: topics,
                synonyms: synonyms,
                hash: hash,
                embedding: embedding,
                embedModel: embedModel,
                excludedFromAnswers: excludedFromAnswers,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KbUserChunksTable, KbUserChunk>(table),
                  $$KbUserChunksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({farmId = false, sourceId = false}) {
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
                    if (farmId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.farmId,
                        referencedTable: $$KbUserChunksTableReferences
                            ._farmIdTable(db),
                        referencedColumn: $$KbUserChunksTableReferences
                            ._farmIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (sourceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sourceId,
                        referencedTable: $$KbUserChunksTableReferences
                            ._sourceIdTable(db),
                        referencedColumn: $$KbUserChunksTableReferences
                            ._sourceIdTable(db)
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

typedef $$KbUserChunksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $KbUserChunksTable,
      KbUserChunk,
      $$KbUserChunksTableFilterComposer,
      $$KbUserChunksTableOrderingComposer,
      $$KbUserChunksTableAnnotationComposer,
      $$KbUserChunksTableCreateCompanionBuilder,
      $$KbUserChunksTableUpdateCompanionBuilder,
      (KbUserChunk, $$KbUserChunksTableReferences),
      KbUserChunk,
      PrefetchHooks Function({bool farmId, bool sourceId})
    >;
typedef $$BreedProfilesTableCreateCompanionBuilder =
    BreedProfilesCompanion Function({
      required String id,
      required String farmId,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      required String name,
      required String curveJson,
      Value<double?> calibrationK,
      Value<int> rowid,
    });
typedef $$BreedProfilesTableUpdateCompanionBuilder =
    BreedProfilesCompanion Function({
      Value<String> id,
      Value<String> farmId,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<String> name,
      Value<String> curveJson,
      Value<double?> calibrationK,
      Value<int> rowid,
    });

final class $$BreedProfilesTableReferences
    extends BaseReferences<_$AppDatabase, $BreedProfilesTable, BreedProfile> {
  $$BreedProfilesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $FarmsTable _farmIdTable(_$AppDatabase db) =>
      db.farms.createAlias('breed_profile__farm_id__farm__id');

  $$FarmsTableProcessedTableManager get farmId {
    final $_column = $_itemColumn<String>('farm_id')!;

    final manager = $$FarmsTableTableManager(
      $_db,
      $_db.farms,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_farmIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$CohortsTable, List<Cohort>> _cohortsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.cohorts,
    aliasName: 'breed_profile__id__cohort__breed_profile_id',
  );

  $$CohortsTableProcessedTableManager get cohortsRefs {
    final manager = $$CohortsTableTableManager(
      $_db,
      $_db.cohorts,
    ).filter((f) => f.breedProfileId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_cohortsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$BreedProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $BreedProfilesTable> {
  $$BreedProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get curveJson => $composableBuilder(
    column: $table.curveJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get calibrationK => $composableBuilder(
    column: $table.calibrationK,
    builder: (column) => ColumnFilters(column),
  );

  $$FarmsTableFilterComposer get farmId {
    final $$FarmsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableFilterComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> cohortsRefs(
    Expression<bool> Function($$CohortsTableFilterComposer f) f,
  ) {
    final $$CohortsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cohorts,
      getReferencedColumn: (t) => t.breedProfileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CohortsTableFilterComposer(
            $db: $db,
            $table: $db.cohorts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BreedProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $BreedProfilesTable> {
  $$BreedProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get curveJson => $composableBuilder(
    column: $table.curveJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get calibrationK => $composableBuilder(
    column: $table.calibrationK,
    builder: (column) => ColumnOrderings(column),
  );

  $$FarmsTableOrderingComposer get farmId {
    final $$FarmsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableOrderingComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BreedProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $BreedProfilesTable> {
  $$BreedProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get curveJson =>
      $composableBuilder(column: $table.curveJson, builder: (column) => column);

  GeneratedColumn<double> get calibrationK => $composableBuilder(
    column: $table.calibrationK,
    builder: (column) => column,
  );

  $$FarmsTableAnnotationComposer get farmId {
    final $$FarmsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableAnnotationComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> cohortsRefs<T extends Object>(
    Expression<T> Function($$CohortsTableAnnotationComposer a) f,
  ) {
    final $$CohortsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cohorts,
      getReferencedColumn: (t) => t.breedProfileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CohortsTableAnnotationComposer(
            $db: $db,
            $table: $db.cohorts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BreedProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BreedProfilesTable,
          BreedProfile,
          $$BreedProfilesTableFilterComposer,
          $$BreedProfilesTableOrderingComposer,
          $$BreedProfilesTableAnnotationComposer,
          $$BreedProfilesTableCreateCompanionBuilder,
          $$BreedProfilesTableUpdateCompanionBuilder,
          (BreedProfile, $$BreedProfilesTableReferences),
          BreedProfile,
          PrefetchHooks Function({bool farmId, bool cohortsRefs})
        > {
  $$BreedProfilesTableTableManager(_$AppDatabase db, $BreedProfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BreedProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BreedProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BreedProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> farmId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> curveJson = const Value.absent(),
                Value<double?> calibrationK = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BreedProfilesCompanion(
                id: id,
                farmId: farmId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                name: name,
                curveJson: curveJson,
                calibrationK: calibrationK,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String farmId,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                required String name,
                required String curveJson,
                Value<double?> calibrationK = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BreedProfilesCompanion.insert(
                id: id,
                farmId: farmId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                name: name,
                curveJson: curveJson,
                calibrationK: calibrationK,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BreedProfilesTable, BreedProfile>(table),
                  $$BreedProfilesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({farmId = false, cohortsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (cohortsRefs) db.cohorts],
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
                    if (farmId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.farmId,
                        referencedTable: $$BreedProfilesTableReferences
                            ._farmIdTable(db),
                        referencedColumn: $$BreedProfilesTableReferences
                            ._farmIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (cohortsRefs)
                    await $_getPrefetchedDataByColumns<
                      BreedProfile,
                      $BreedProfilesTable,
                      Cohort,
                      $CohortsTable
                    >(
                      currentTable: table,
                      referencedTable: $$BreedProfilesTableReferences
                          ._cohortsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$BreedProfilesTableReferences(
                            db,
                            table,
                            p0,
                          ).cohortsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'breed_profile_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$BreedProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BreedProfilesTable,
      BreedProfile,
      $$BreedProfilesTableFilterComposer,
      $$BreedProfilesTableOrderingComposer,
      $$BreedProfilesTableAnnotationComposer,
      $$BreedProfilesTableCreateCompanionBuilder,
      $$BreedProfilesTableUpdateCompanionBuilder,
      (BreedProfile, $$BreedProfilesTableReferences),
      BreedProfile,
      PrefetchHooks Function({bool farmId, bool cohortsRefs})
    >;
typedef $$CohortsTableCreateCompanionBuilder = CohortsCompanion Function({
  required String id,
  required String farmId,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  required String name,
  Value<String?> breedProfileId,
  required DateTime arrivalDate,
  Value<int?> ageAtArrivalWk,
  required int startCount,
  Value<DateTime?> closedAt,
  Value<int> rowid,
});
typedef $$CohortsTableUpdateCompanionBuilder = CohortsCompanion Function({
  Value<String> id,
  Value<String> farmId,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<String> name,
  Value<String?> breedProfileId,
  Value<DateTime> arrivalDate,
  Value<int?> ageAtArrivalWk,
  Value<int> startCount,
  Value<DateTime?> closedAt,
  Value<int> rowid,
});

final class $$CohortsTableReferences
    extends BaseReferences<_$AppDatabase, $CohortsTable, Cohort> {
  $$CohortsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $FarmsTable _farmIdTable(_$AppDatabase db) =>
      db.farms.createAlias('cohort__farm_id__farm__id');

  $$FarmsTableProcessedTableManager get farmId {
    final $_column = $_itemColumn<String>('farm_id')!;

    final manager = $$FarmsTableTableManager(
      $_db,
      $_db.farms,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_farmIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $BreedProfilesTable _breedProfileIdTable(_$AppDatabase db) => db
      .breedProfiles
      .createAlias('cohort__breed_profile_id__breed_profile__id');

  $$BreedProfilesTableProcessedTableManager? get breedProfileId {
    final $_column = $_itemColumn<String>('breed_profile_id');
    if ($_column == null) return null;
    final manager = $$BreedProfilesTableTableManager(
      $_db,
      $_db.breedProfiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_breedProfileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$DailyRecordsTable, List<DailyRecord>>
  _dailyRecordsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.dailyRecords,
    aliasName: 'cohort__id__daily_record__cohort_id',
  );

  $$DailyRecordsTableProcessedTableManager get dailyRecordsRefs {
    final manager = $$DailyRecordsTableTableManager(
      $_db,
      $_db.dailyRecords,
    ).filter((f) => f.cohortId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_dailyRecordsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$EventsTable, List<FarmEvent>> _eventsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.events,
    aliasName: 'cohort__id__event__cohort_id',
  );

  $$EventsTableProcessedTableManager get eventsRefs {
    final manager = $$EventsTableTableManager(
      $_db,
      $_db.events,
    ).filter((f) => f.cohortId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_eventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$IndicatorDaysTable, List<IndicatorDay>>
  _indicatorDaysRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.indicatorDays,
    aliasName: 'cohort__id__indicator_daily__cohort_id',
  );

  $$IndicatorDaysTableProcessedTableManager get indicatorDaysRefs {
    final manager = $$IndicatorDaysTableTableManager(
      $_db,
      $_db.indicatorDays,
    ).filter((f) => f.cohortId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_indicatorDaysRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CasesTable, List<CaseRecord>> _casesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.cases,
    aliasName: 'cohort__id__cases__cohort_id',
  );

  $$CasesTableProcessedTableManager get casesRefs {
    final manager = $$CasesTableTableManager(
      $_db,
      $_db.cases,
    ).filter((f) => f.cohortId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_casesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MessagesTable, List<ChatMessage>>
  _messagesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.messages,
    aliasName: 'cohort__id__message__cohort_id',
  );

  $$MessagesTableProcessedTableManager get messagesRefs {
    final manager = $$MessagesTableTableManager(
      $_db,
      $_db.messages,
    ).filter((f) => f.cohortId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_messagesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CohortsTableFilterComposer
    extends Composer<_$AppDatabase, $CohortsTable> {
  $$CohortsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get arrivalDate =>
      $composableBuilder(
        column: $table.arrivalDate,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get ageAtArrivalWk => $composableBuilder(
    column: $table.ageAtArrivalWk,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startCount => $composableBuilder(
    column: $table.startCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, DateTime> get closedAt =>
      $composableBuilder(
        column: $table.closedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$FarmsTableFilterComposer get farmId {
    final $$FarmsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableFilterComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BreedProfilesTableFilterComposer get breedProfileId {
    final $$BreedProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.breedProfileId,
      referencedTable: $db.breedProfiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BreedProfilesTableFilterComposer(
            $db: $db,
            $table: $db.breedProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> dailyRecordsRefs(
    Expression<bool> Function($$DailyRecordsTableFilterComposer f) f,
  ) {
    final $$DailyRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dailyRecords,
      getReferencedColumn: (t) => t.cohortId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DailyRecordsTableFilterComposer(
            $db: $db,
            $table: $db.dailyRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> eventsRefs(
    Expression<bool> Function($$EventsTableFilterComposer f) f,
  ) {
    final $$EventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.events,
      getReferencedColumn: (t) => t.cohortId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventsTableFilterComposer(
            $db: $db,
            $table: $db.events,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> indicatorDaysRefs(
    Expression<bool> Function($$IndicatorDaysTableFilterComposer f) f,
  ) {
    final $$IndicatorDaysTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.indicatorDays,
      getReferencedColumn: (t) => t.cohortId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IndicatorDaysTableFilterComposer(
            $db: $db,
            $table: $db.indicatorDays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> casesRefs(
    Expression<bool> Function($$CasesTableFilterComposer f) f,
  ) {
    final $$CasesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cases,
      getReferencedColumn: (t) => t.cohortId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CasesTableFilterComposer(
            $db: $db,
            $table: $db.cases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> messagesRefs(
    Expression<bool> Function($$MessagesTableFilterComposer f) f,
  ) {
    final $$MessagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.messages,
      getReferencedColumn: (t) => t.cohortId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessagesTableFilterComposer(
            $db: $db,
            $table: $db.messages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CohortsTableOrderingComposer
    extends Composer<_$AppDatabase, $CohortsTable> {
  $$CohortsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get arrivalDate => $composableBuilder(
    column: $table.arrivalDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ageAtArrivalWk => $composableBuilder(
    column: $table.ageAtArrivalWk,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startCount => $composableBuilder(
    column: $table.startCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get closedAt => $composableBuilder(
    column: $table.closedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$FarmsTableOrderingComposer get farmId {
    final $$FarmsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableOrderingComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BreedProfilesTableOrderingComposer get breedProfileId {
    final $$BreedProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.breedProfileId,
      referencedTable: $db.breedProfiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BreedProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.breedProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CohortsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CohortsTable> {
  $$CohortsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, String> get arrivalDate =>
      $composableBuilder(
        column: $table.arrivalDate,
        builder: (column) => column,
      );

  GeneratedColumn<int> get ageAtArrivalWk => $composableBuilder(
    column: $table.ageAtArrivalWk,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startCount => $composableBuilder(
    column: $table.startCount,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime?, DateTime> get closedAt =>
      $composableBuilder(column: $table.closedAt, builder: (column) => column);

  $$FarmsTableAnnotationComposer get farmId {
    final $$FarmsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableAnnotationComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BreedProfilesTableAnnotationComposer get breedProfileId {
    final $$BreedProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.breedProfileId,
      referencedTable: $db.breedProfiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BreedProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.breedProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> dailyRecordsRefs<T extends Object>(
    Expression<T> Function($$DailyRecordsTableAnnotationComposer a) f,
  ) {
    final $$DailyRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dailyRecords,
      getReferencedColumn: (t) => t.cohortId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DailyRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.dailyRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> eventsRefs<T extends Object>(
    Expression<T> Function($$EventsTableAnnotationComposer a) f,
  ) {
    final $$EventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.events,
      getReferencedColumn: (t) => t.cohortId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventsTableAnnotationComposer(
            $db: $db,
            $table: $db.events,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> indicatorDaysRefs<T extends Object>(
    Expression<T> Function($$IndicatorDaysTableAnnotationComposer a) f,
  ) {
    final $$IndicatorDaysTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.indicatorDays,
      getReferencedColumn: (t) => t.cohortId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IndicatorDaysTableAnnotationComposer(
            $db: $db,
            $table: $db.indicatorDays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> casesRefs<T extends Object>(
    Expression<T> Function($$CasesTableAnnotationComposer a) f,
  ) {
    final $$CasesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cases,
      getReferencedColumn: (t) => t.cohortId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CasesTableAnnotationComposer(
            $db: $db,
            $table: $db.cases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> messagesRefs<T extends Object>(
    Expression<T> Function($$MessagesTableAnnotationComposer a) f,
  ) {
    final $$MessagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.messages,
      getReferencedColumn: (t) => t.cohortId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessagesTableAnnotationComposer(
            $db: $db,
            $table: $db.messages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CohortsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CohortsTable,
          Cohort,
          $$CohortsTableFilterComposer,
          $$CohortsTableOrderingComposer,
          $$CohortsTableAnnotationComposer,
          $$CohortsTableCreateCompanionBuilder,
          $$CohortsTableUpdateCompanionBuilder,
          (Cohort, $$CohortsTableReferences),
          Cohort,
          PrefetchHooks Function({
            bool farmId,
            bool breedProfileId,
            bool dailyRecordsRefs,
            bool eventsRefs,
            bool indicatorDaysRefs,
            bool casesRefs,
            bool messagesRefs,
          })
        > {
  $$CohortsTableTableManager(_$AppDatabase db, $CohortsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CohortsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CohortsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CohortsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> farmId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> breedProfileId = const Value.absent(),
                Value<DateTime> arrivalDate = const Value.absent(),
                Value<int?> ageAtArrivalWk = const Value.absent(),
                Value<int> startCount = const Value.absent(),
                Value<DateTime?> closedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CohortsCompanion(
                id: id,
                farmId: farmId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                name: name,
                breedProfileId: breedProfileId,
                arrivalDate: arrivalDate,
                ageAtArrivalWk: ageAtArrivalWk,
                startCount: startCount,
                closedAt: closedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String farmId,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                required String name,
                Value<String?> breedProfileId = const Value.absent(),
                required DateTime arrivalDate,
                Value<int?> ageAtArrivalWk = const Value.absent(),
                required int startCount,
                Value<DateTime?> closedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CohortsCompanion.insert(
                id: id,
                farmId: farmId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                name: name,
                breedProfileId: breedProfileId,
                arrivalDate: arrivalDate,
                ageAtArrivalWk: ageAtArrivalWk,
                startCount: startCount,
                closedAt: closedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CohortsTable, Cohort>(table),
                  $$CohortsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                farmId = false,
                breedProfileId = false,
                dailyRecordsRefs = false,
                eventsRefs = false,
                indicatorDaysRefs = false,
                casesRefs = false,
                messagesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (dailyRecordsRefs) db.dailyRecords,
                    if (eventsRefs) db.events,
                    if (indicatorDaysRefs) db.indicatorDays,
                    if (casesRefs) db.cases,
                    if (messagesRefs) db.messages,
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
                        if (farmId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.farmId,
                            referencedTable: $$CohortsTableReferences
                                ._farmIdTable(db),
                            referencedColumn: $$CohortsTableReferences
                                ._farmIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (breedProfileId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.breedProfileId,
                            referencedTable: $$CohortsTableReferences
                                ._breedProfileIdTable(db),
                            referencedColumn: $$CohortsTableReferences
                                ._breedProfileIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (dailyRecordsRefs)
                        await $_getPrefetchedDataByColumns<
                          Cohort,
                          $CohortsTable,
                          DailyRecord,
                          $DailyRecordsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CohortsTableReferences
                              ._dailyRecordsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CohortsTableReferences(
                                db,
                                table,
                                p0,
                              ).dailyRecordsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'cohort_id',
                          typedResults: items,
                        ),
                      if (eventsRefs)
                        await $_getPrefetchedDataByColumns<
                          Cohort,
                          $CohortsTable,
                          FarmEvent,
                          $EventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CohortsTableReferences
                              ._eventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CohortsTableReferences(
                                db,
                                table,
                                p0,
                              ).eventsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'cohort_id',
                          typedResults: items,
                        ),
                      if (indicatorDaysRefs)
                        await $_getPrefetchedDataByColumns<
                          Cohort,
                          $CohortsTable,
                          IndicatorDay,
                          $IndicatorDaysTable
                        >(
                          currentTable: table,
                          referencedTable: $$CohortsTableReferences
                              ._indicatorDaysRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CohortsTableReferences(
                                db,
                                table,
                                p0,
                              ).indicatorDaysRefs,
                          currentColumn: 'id',
                          referencedColumn: 'cohort_id',
                          typedResults: items,
                        ),
                      if (casesRefs)
                        await $_getPrefetchedDataByColumns<
                          Cohort,
                          $CohortsTable,
                          CaseRecord,
                          $CasesTable
                        >(
                          currentTable: table,
                          referencedTable: $$CohortsTableReferences
                              ._casesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CohortsTableReferences(db, table, p0).casesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'cohort_id',
                          typedResults: items,
                        ),
                      if (messagesRefs)
                        await $_getPrefetchedDataByColumns<
                          Cohort,
                          $CohortsTable,
                          ChatMessage,
                          $MessagesTable
                        >(
                          currentTable: table,
                          referencedTable: $$CohortsTableReferences
                              ._messagesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CohortsTableReferences(
                                db,
                                table,
                                p0,
                              ).messagesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'cohort_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CohortsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CohortsTable,
      Cohort,
      $$CohortsTableFilterComposer,
      $$CohortsTableOrderingComposer,
      $$CohortsTableAnnotationComposer,
      $$CohortsTableCreateCompanionBuilder,
      $$CohortsTableUpdateCompanionBuilder,
      (Cohort, $$CohortsTableReferences),
      Cohort,
      PrefetchHooks Function({
        bool farmId,
        bool breedProfileId,
        bool dailyRecordsRefs,
        bool eventsRefs,
        bool indicatorDaysRefs,
        bool casesRefs,
        bool messagesRefs,
      })
    >;
typedef $$DailyRecordsTableCreateCompanionBuilder =
    DailyRecordsCompanion Function({
      required String id,
      required String farmId,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      required String cohortId,
      required DateTime date,
      required int liveStart,
      Value<int?> eggsWhole,
      Value<int?> eggsCracked,
      Value<double?> feedKg,
      Value<int?> deaths,
      Value<int?> culls,
      Value<int?> added,
      Value<String?> note,
      Value<String> flags,
      Value<int> rowid,
    });
typedef $$DailyRecordsTableUpdateCompanionBuilder =
    DailyRecordsCompanion Function({
      Value<String> id,
      Value<String> farmId,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<String> cohortId,
      Value<DateTime> date,
      Value<int> liveStart,
      Value<int?> eggsWhole,
      Value<int?> eggsCracked,
      Value<double?> feedKg,
      Value<int?> deaths,
      Value<int?> culls,
      Value<int?> added,
      Value<String?> note,
      Value<String> flags,
      Value<int> rowid,
    });

final class $$DailyRecordsTableReferences
    extends BaseReferences<_$AppDatabase, $DailyRecordsTable, DailyRecord> {
  $$DailyRecordsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $FarmsTable _farmIdTable(_$AppDatabase db) =>
      db.farms.createAlias('daily_record__farm_id__farm__id');

  $$FarmsTableProcessedTableManager get farmId {
    final $_column = $_itemColumn<String>('farm_id')!;

    final manager = $$FarmsTableTableManager(
      $_db,
      $_db.farms,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_farmIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CohortsTable _cohortIdTable(_$AppDatabase db) =>
      db.cohorts.createAlias('daily_record__cohort_id__cohort__id');

  $$CohortsTableProcessedTableManager get cohortId {
    final $_column = $_itemColumn<String>('cohort_id')!;

    final manager = $$CohortsTableTableManager(
      $_db,
      $_db.cohorts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cohortIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DailyRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $DailyRecordsTable> {
  $$DailyRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get date =>
      $composableBuilder(
        column: $table.date,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get liveStart => $composableBuilder(
    column: $table.liveStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get eggsWhole => $composableBuilder(
    column: $table.eggsWhole,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get eggsCracked => $composableBuilder(
    column: $table.eggsCracked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get feedKg => $composableBuilder(
    column: $table.feedKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deaths => $composableBuilder(
    column: $table.deaths,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get culls => $composableBuilder(
    column: $table.culls,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get added => $composableBuilder(
    column: $table.added,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get flags => $composableBuilder(
    column: $table.flags,
    builder: (column) => ColumnFilters(column),
  );

  $$FarmsTableFilterComposer get farmId {
    final $$FarmsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableFilterComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CohortsTableFilterComposer get cohortId {
    final $$CohortsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cohortId,
      referencedTable: $db.cohorts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CohortsTableFilterComposer(
            $db: $db,
            $table: $db.cohorts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DailyRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $DailyRecordsTable> {
  $$DailyRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get liveStart => $composableBuilder(
    column: $table.liveStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get eggsWhole => $composableBuilder(
    column: $table.eggsWhole,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get eggsCracked => $composableBuilder(
    column: $table.eggsCracked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get feedKg => $composableBuilder(
    column: $table.feedKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deaths => $composableBuilder(
    column: $table.deaths,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get culls => $composableBuilder(
    column: $table.culls,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get added => $composableBuilder(
    column: $table.added,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get flags => $composableBuilder(
    column: $table.flags,
    builder: (column) => ColumnOrderings(column),
  );

  $$FarmsTableOrderingComposer get farmId {
    final $$FarmsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableOrderingComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CohortsTableOrderingComposer get cohortId {
    final $$CohortsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cohortId,
      referencedTable: $db.cohorts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CohortsTableOrderingComposer(
            $db: $db,
            $table: $db.cohorts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DailyRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DailyRecordsTable> {
  $$DailyRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get liveStart =>
      $composableBuilder(column: $table.liveStart, builder: (column) => column);

  GeneratedColumn<int> get eggsWhole =>
      $composableBuilder(column: $table.eggsWhole, builder: (column) => column);

  GeneratedColumn<int> get eggsCracked => $composableBuilder(
    column: $table.eggsCracked,
    builder: (column) => column,
  );

  GeneratedColumn<double> get feedKg =>
      $composableBuilder(column: $table.feedKg, builder: (column) => column);

  GeneratedColumn<int> get deaths =>
      $composableBuilder(column: $table.deaths, builder: (column) => column);

  GeneratedColumn<int> get culls =>
      $composableBuilder(column: $table.culls, builder: (column) => column);

  GeneratedColumn<int> get added =>
      $composableBuilder(column: $table.added, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get flags =>
      $composableBuilder(column: $table.flags, builder: (column) => column);

  $$FarmsTableAnnotationComposer get farmId {
    final $$FarmsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableAnnotationComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CohortsTableAnnotationComposer get cohortId {
    final $$CohortsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cohortId,
      referencedTable: $db.cohorts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CohortsTableAnnotationComposer(
            $db: $db,
            $table: $db.cohorts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DailyRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DailyRecordsTable,
          DailyRecord,
          $$DailyRecordsTableFilterComposer,
          $$DailyRecordsTableOrderingComposer,
          $$DailyRecordsTableAnnotationComposer,
          $$DailyRecordsTableCreateCompanionBuilder,
          $$DailyRecordsTableUpdateCompanionBuilder,
          (DailyRecord, $$DailyRecordsTableReferences),
          DailyRecord,
          PrefetchHooks Function({bool farmId, bool cohortId})
        > {
  $$DailyRecordsTableTableManager(_$AppDatabase db, $DailyRecordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailyRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> farmId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> cohortId = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<int> liveStart = const Value.absent(),
                Value<int?> eggsWhole = const Value.absent(),
                Value<int?> eggsCracked = const Value.absent(),
                Value<double?> feedKg = const Value.absent(),
                Value<int?> deaths = const Value.absent(),
                Value<int?> culls = const Value.absent(),
                Value<int?> added = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String> flags = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyRecordsCompanion(
                id: id,
                farmId: farmId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                cohortId: cohortId,
                date: date,
                liveStart: liveStart,
                eggsWhole: eggsWhole,
                eggsCracked: eggsCracked,
                feedKg: feedKg,
                deaths: deaths,
                culls: culls,
                added: added,
                note: note,
                flags: flags,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String farmId,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                required String cohortId,
                required DateTime date,
                required int liveStart,
                Value<int?> eggsWhole = const Value.absent(),
                Value<int?> eggsCracked = const Value.absent(),
                Value<double?> feedKg = const Value.absent(),
                Value<int?> deaths = const Value.absent(),
                Value<int?> culls = const Value.absent(),
                Value<int?> added = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String> flags = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyRecordsCompanion.insert(
                id: id,
                farmId: farmId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                cohortId: cohortId,
                date: date,
                liveStart: liveStart,
                eggsWhole: eggsWhole,
                eggsCracked: eggsCracked,
                feedKg: feedKg,
                deaths: deaths,
                culls: culls,
                added: added,
                note: note,
                flags: flags,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DailyRecordsTable, DailyRecord>(table),
                  $$DailyRecordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({farmId = false, cohortId = false}) {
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
                    if (farmId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.farmId,
                        referencedTable: $$DailyRecordsTableReferences
                            ._farmIdTable(db),
                        referencedColumn: $$DailyRecordsTableReferences
                            ._farmIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (cohortId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.cohortId,
                        referencedTable: $$DailyRecordsTableReferences
                            ._cohortIdTable(db),
                        referencedColumn: $$DailyRecordsTableReferences
                            ._cohortIdTable(db)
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

typedef $$DailyRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DailyRecordsTable,
      DailyRecord,
      $$DailyRecordsTableFilterComposer,
      $$DailyRecordsTableOrderingComposer,
      $$DailyRecordsTableAnnotationComposer,
      $$DailyRecordsTableCreateCompanionBuilder,
      $$DailyRecordsTableUpdateCompanionBuilder,
      (DailyRecord, $$DailyRecordsTableReferences),
      DailyRecord,
      PrefetchHooks Function({bool farmId, bool cohortId})
    >;
typedef $$EventsTableCreateCompanionBuilder = EventsCompanion Function({
  required String id,
  required String farmId,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  Value<String?> cohortId,
  required DateTime date,
  required EventType type,
  Value<String?> detailsJson,
  Value<int> rowid,
});
typedef $$EventsTableUpdateCompanionBuilder = EventsCompanion Function({
  Value<String> id,
  Value<String> farmId,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<String?> cohortId,
  Value<DateTime> date,
  Value<EventType> type,
  Value<String?> detailsJson,
  Value<int> rowid,
});

final class $$EventsTableReferences
    extends BaseReferences<_$AppDatabase, $EventsTable, FarmEvent> {
  $$EventsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $FarmsTable _farmIdTable(_$AppDatabase db) =>
      db.farms.createAlias('event__farm_id__farm__id');

  $$FarmsTableProcessedTableManager get farmId {
    final $_column = $_itemColumn<String>('farm_id')!;

    final manager = $$FarmsTableTableManager(
      $_db,
      $_db.farms,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_farmIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CohortsTable _cohortIdTable(_$AppDatabase db) =>
      db.cohorts.createAlias('event__cohort_id__cohort__id');

  $$CohortsTableProcessedTableManager? get cohortId {
    final $_column = $_itemColumn<String>('cohort_id');
    if ($_column == null) return null;
    final manager = $$CohortsTableTableManager(
      $_db,
      $_db.cohorts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cohortIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$EventsTableFilterComposer
    extends Composer<_$AppDatabase, $EventsTable> {
  $$EventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get date =>
      $composableBuilder(
        column: $table.date,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<EventType, EventType, String> get type =>
      $composableBuilder(
        column: $table.type,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get detailsJson => $composableBuilder(
    column: $table.detailsJson,
    builder: (column) => ColumnFilters(column),
  );

  $$FarmsTableFilterComposer get farmId {
    final $$FarmsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableFilterComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CohortsTableFilterComposer get cohortId {
    final $$CohortsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cohortId,
      referencedTable: $db.cohorts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CohortsTableFilterComposer(
            $db: $db,
            $table: $db.cohorts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EventsTableOrderingComposer
    extends Composer<_$AppDatabase, $EventsTable> {
  $$EventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detailsJson => $composableBuilder(
    column: $table.detailsJson,
    builder: (column) => ColumnOrderings(column),
  );

  $$FarmsTableOrderingComposer get farmId {
    final $$FarmsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableOrderingComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CohortsTableOrderingComposer get cohortId {
    final $$CohortsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cohortId,
      referencedTable: $db.cohorts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CohortsTableOrderingComposer(
            $db: $db,
            $table: $db.cohorts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EventsTable> {
  $$EventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumnWithTypeConverter<EventType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get detailsJson => $composableBuilder(
    column: $table.detailsJson,
    builder: (column) => column,
  );

  $$FarmsTableAnnotationComposer get farmId {
    final $$FarmsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableAnnotationComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CohortsTableAnnotationComposer get cohortId {
    final $$CohortsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cohortId,
      referencedTable: $db.cohorts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CohortsTableAnnotationComposer(
            $db: $db,
            $table: $db.cohorts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EventsTable,
          FarmEvent,
          $$EventsTableFilterComposer,
          $$EventsTableOrderingComposer,
          $$EventsTableAnnotationComposer,
          $$EventsTableCreateCompanionBuilder,
          $$EventsTableUpdateCompanionBuilder,
          (FarmEvent, $$EventsTableReferences),
          FarmEvent,
          PrefetchHooks Function({bool farmId, bool cohortId})
        > {
  $$EventsTableTableManager(_$AppDatabase db, $EventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> farmId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String?> cohortId = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<EventType> type = const Value.absent(),
                Value<String?> detailsJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EventsCompanion(
                id: id,
                farmId: farmId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                cohortId: cohortId,
                date: date,
                type: type,
                detailsJson: detailsJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String farmId,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String?> cohortId = const Value.absent(),
                required DateTime date,
                required EventType type,
                Value<String?> detailsJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EventsCompanion.insert(
                id: id,
                farmId: farmId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                cohortId: cohortId,
                date: date,
                type: type,
                detailsJson: detailsJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EventsTable, FarmEvent>(table),
                  $$EventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({farmId = false, cohortId = false}) {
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
                    if (farmId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.farmId,
                        referencedTable: $$EventsTableReferences._farmIdTable(
                          db,
                        ),
                        referencedColumn: $$EventsTableReferences
                            ._farmIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (cohortId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.cohortId,
                        referencedTable: $$EventsTableReferences._cohortIdTable(
                          db,
                        ),
                        referencedColumn: $$EventsTableReferences
                            ._cohortIdTable(db)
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

typedef $$EventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EventsTable,
      FarmEvent,
      $$EventsTableFilterComposer,
      $$EventsTableOrderingComposer,
      $$EventsTableAnnotationComposer,
      $$EventsTableCreateCompanionBuilder,
      $$EventsTableUpdateCompanionBuilder,
      (FarmEvent, $$EventsTableReferences),
      FarmEvent,
      PrefetchHooks Function({bool farmId, bool cohortId})
    >;
typedef $$WeatherDaysTableCreateCompanionBuilder =
    WeatherDaysCompanion Function({
      required String id,
      required String farmId,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      required DateTime date,
      Value<double?> tMax,
      Value<double?> rainMm,
      Value<double?> rhMean,
      required WeatherSource source,
      required DateTime fetchedAt,
      Value<int> rowid,
    });
typedef $$WeatherDaysTableUpdateCompanionBuilder =
    WeatherDaysCompanion Function({
      Value<String> id,
      Value<String> farmId,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<DateTime> date,
      Value<double?> tMax,
      Value<double?> rainMm,
      Value<double?> rhMean,
      Value<WeatherSource> source,
      Value<DateTime> fetchedAt,
      Value<int> rowid,
    });

final class $$WeatherDaysTableReferences
    extends BaseReferences<_$AppDatabase, $WeatherDaysTable, WeatherDay> {
  $$WeatherDaysTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $FarmsTable _farmIdTable(_$AppDatabase db) =>
      db.farms.createAlias('weather_daily__farm_id__farm__id');

  $$FarmsTableProcessedTableManager get farmId {
    final $_column = $_itemColumn<String>('farm_id')!;

    final manager = $$FarmsTableTableManager(
      $_db,
      $_db.farms,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_farmIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$WeatherDaysTableFilterComposer
    extends Composer<_$AppDatabase, $WeatherDaysTable> {
  $$WeatherDaysTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get date =>
      $composableBuilder(
        column: $table.date,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<double> get tMax => $composableBuilder(
    column: $table.tMax,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get rainMm => $composableBuilder(
    column: $table.rainMm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get rhMean => $composableBuilder(
    column: $table.rhMean,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<WeatherSource, WeatherSource, String>
  get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, DateTime> get fetchedAt =>
      $composableBuilder(
        column: $table.fetchedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$FarmsTableFilterComposer get farmId {
    final $$FarmsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableFilterComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WeatherDaysTableOrderingComposer
    extends Composer<_$AppDatabase, $WeatherDaysTable> {
  $$WeatherDaysTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get tMax => $composableBuilder(
    column: $table.tMax,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get rainMm => $composableBuilder(
    column: $table.rainMm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get rhMean => $composableBuilder(
    column: $table.rhMean,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$FarmsTableOrderingComposer get farmId {
    final $$FarmsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableOrderingComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WeatherDaysTableAnnotationComposer
    extends Composer<_$AppDatabase, $WeatherDaysTable> {
  $$WeatherDaysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<double> get tMax =>
      $composableBuilder(column: $table.tMax, builder: (column) => column);

  GeneratedColumn<double> get rainMm =>
      $composableBuilder(column: $table.rainMm, builder: (column) => column);

  GeneratedColumn<double> get rhMean =>
      $composableBuilder(column: $table.rhMean, builder: (column) => column);

  GeneratedColumnWithTypeConverter<WeatherSource, String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);

  $$FarmsTableAnnotationComposer get farmId {
    final $$FarmsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableAnnotationComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WeatherDaysTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WeatherDaysTable,
          WeatherDay,
          $$WeatherDaysTableFilterComposer,
          $$WeatherDaysTableOrderingComposer,
          $$WeatherDaysTableAnnotationComposer,
          $$WeatherDaysTableCreateCompanionBuilder,
          $$WeatherDaysTableUpdateCompanionBuilder,
          (WeatherDay, $$WeatherDaysTableReferences),
          WeatherDay,
          PrefetchHooks Function({bool farmId})
        > {
  $$WeatherDaysTableTableManager(_$AppDatabase db, $WeatherDaysTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WeatherDaysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WeatherDaysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WeatherDaysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> farmId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<double?> tMax = const Value.absent(),
                Value<double?> rainMm = const Value.absent(),
                Value<double?> rhMean = const Value.absent(),
                Value<WeatherSource> source = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WeatherDaysCompanion(
                id: id,
                farmId: farmId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                date: date,
                tMax: tMax,
                rainMm: rainMm,
                rhMean: rhMean,
                source: source,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String farmId,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                required DateTime date,
                Value<double?> tMax = const Value.absent(),
                Value<double?> rainMm = const Value.absent(),
                Value<double?> rhMean = const Value.absent(),
                required WeatherSource source,
                required DateTime fetchedAt,
                Value<int> rowid = const Value.absent(),
              }) => WeatherDaysCompanion.insert(
                id: id,
                farmId: farmId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                date: date,
                tMax: tMax,
                rainMm: rainMm,
                rhMean: rhMean,
                source: source,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WeatherDaysTable, WeatherDay>(table),
                  $$WeatherDaysTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({farmId = false}) {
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
                    if (farmId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.farmId,
                        referencedTable: $$WeatherDaysTableReferences
                            ._farmIdTable(db),
                        referencedColumn: $$WeatherDaysTableReferences
                            ._farmIdTable(db)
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

typedef $$WeatherDaysTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WeatherDaysTable,
      WeatherDay,
      $$WeatherDaysTableFilterComposer,
      $$WeatherDaysTableOrderingComposer,
      $$WeatherDaysTableAnnotationComposer,
      $$WeatherDaysTableCreateCompanionBuilder,
      $$WeatherDaysTableUpdateCompanionBuilder,
      (WeatherDay, $$WeatherDaysTableReferences),
      WeatherDay,
      PrefetchHooks Function({bool farmId})
    >;
typedef $$IndicatorDaysTableCreateCompanionBuilder =
    IndicatorDaysCompanion Function({
      required String id,
      required String farmId,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      required String cohortId,
      required DateTime date,
      Value<double?> hdp,
      Value<double?> hdp7,
      Value<double?> dHdp7,
      Value<double?> crackPct7,
      Value<double?> feedG,
      Value<double?> mort7,
      Value<int?> ageWk,
      Value<double?> expected,
      Value<double?> residual,
      Value<double?> ewma,
      Value<CohortStatus?> status,
      Value<int> rowid,
    });
typedef $$IndicatorDaysTableUpdateCompanionBuilder =
    IndicatorDaysCompanion Function({
      Value<String> id,
      Value<String> farmId,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<String> cohortId,
      Value<DateTime> date,
      Value<double?> hdp,
      Value<double?> hdp7,
      Value<double?> dHdp7,
      Value<double?> crackPct7,
      Value<double?> feedG,
      Value<double?> mort7,
      Value<int?> ageWk,
      Value<double?> expected,
      Value<double?> residual,
      Value<double?> ewma,
      Value<CohortStatus?> status,
      Value<int> rowid,
    });

final class $$IndicatorDaysTableReferences
    extends BaseReferences<_$AppDatabase, $IndicatorDaysTable, IndicatorDay> {
  $$IndicatorDaysTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $FarmsTable _farmIdTable(_$AppDatabase db) =>
      db.farms.createAlias('indicator_daily__farm_id__farm__id');

  $$FarmsTableProcessedTableManager get farmId {
    final $_column = $_itemColumn<String>('farm_id')!;

    final manager = $$FarmsTableTableManager(
      $_db,
      $_db.farms,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_farmIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CohortsTable _cohortIdTable(_$AppDatabase db) =>
      db.cohorts.createAlias('indicator_daily__cohort_id__cohort__id');

  $$CohortsTableProcessedTableManager get cohortId {
    final $_column = $_itemColumn<String>('cohort_id')!;

    final manager = $$CohortsTableTableManager(
      $_db,
      $_db.cohorts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cohortIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$IndicatorDaysTableFilterComposer
    extends Composer<_$AppDatabase, $IndicatorDaysTable> {
  $$IndicatorDaysTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get date =>
      $composableBuilder(
        column: $table.date,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<double> get hdp => $composableBuilder(
    column: $table.hdp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get hdp7 => $composableBuilder(
    column: $table.hdp7,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get dHdp7 => $composableBuilder(
    column: $table.dHdp7,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get crackPct7 => $composableBuilder(
    column: $table.crackPct7,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get feedG => $composableBuilder(
    column: $table.feedG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get mort7 => $composableBuilder(
    column: $table.mort7,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ageWk => $composableBuilder(
    column: $table.ageWk,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get expected => $composableBuilder(
    column: $table.expected,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get residual => $composableBuilder(
    column: $table.residual,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get ewma => $composableBuilder(
    column: $table.ewma,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<CohortStatus?, CohortStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  $$FarmsTableFilterComposer get farmId {
    final $$FarmsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableFilterComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CohortsTableFilterComposer get cohortId {
    final $$CohortsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cohortId,
      referencedTable: $db.cohorts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CohortsTableFilterComposer(
            $db: $db,
            $table: $db.cohorts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$IndicatorDaysTableOrderingComposer
    extends Composer<_$AppDatabase, $IndicatorDaysTable> {
  $$IndicatorDaysTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get hdp => $composableBuilder(
    column: $table.hdp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get hdp7 => $composableBuilder(
    column: $table.hdp7,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get dHdp7 => $composableBuilder(
    column: $table.dHdp7,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get crackPct7 => $composableBuilder(
    column: $table.crackPct7,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get feedG => $composableBuilder(
    column: $table.feedG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get mort7 => $composableBuilder(
    column: $table.mort7,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ageWk => $composableBuilder(
    column: $table.ageWk,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get expected => $composableBuilder(
    column: $table.expected,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get residual => $composableBuilder(
    column: $table.residual,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get ewma => $composableBuilder(
    column: $table.ewma,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  $$FarmsTableOrderingComposer get farmId {
    final $$FarmsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableOrderingComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CohortsTableOrderingComposer get cohortId {
    final $$CohortsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cohortId,
      referencedTable: $db.cohorts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CohortsTableOrderingComposer(
            $db: $db,
            $table: $db.cohorts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$IndicatorDaysTableAnnotationComposer
    extends Composer<_$AppDatabase, $IndicatorDaysTable> {
  $$IndicatorDaysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<double> get hdp =>
      $composableBuilder(column: $table.hdp, builder: (column) => column);

  GeneratedColumn<double> get hdp7 =>
      $composableBuilder(column: $table.hdp7, builder: (column) => column);

  GeneratedColumn<double> get dHdp7 =>
      $composableBuilder(column: $table.dHdp7, builder: (column) => column);

  GeneratedColumn<double> get crackPct7 =>
      $composableBuilder(column: $table.crackPct7, builder: (column) => column);

  GeneratedColumn<double> get feedG =>
      $composableBuilder(column: $table.feedG, builder: (column) => column);

  GeneratedColumn<double> get mort7 =>
      $composableBuilder(column: $table.mort7, builder: (column) => column);

  GeneratedColumn<int> get ageWk =>
      $composableBuilder(column: $table.ageWk, builder: (column) => column);

  GeneratedColumn<double> get expected =>
      $composableBuilder(column: $table.expected, builder: (column) => column);

  GeneratedColumn<double> get residual =>
      $composableBuilder(column: $table.residual, builder: (column) => column);

  GeneratedColumn<double> get ewma =>
      $composableBuilder(column: $table.ewma, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CohortStatus?, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  $$FarmsTableAnnotationComposer get farmId {
    final $$FarmsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableAnnotationComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CohortsTableAnnotationComposer get cohortId {
    final $$CohortsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cohortId,
      referencedTable: $db.cohorts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CohortsTableAnnotationComposer(
            $db: $db,
            $table: $db.cohorts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$IndicatorDaysTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $IndicatorDaysTable,
          IndicatorDay,
          $$IndicatorDaysTableFilterComposer,
          $$IndicatorDaysTableOrderingComposer,
          $$IndicatorDaysTableAnnotationComposer,
          $$IndicatorDaysTableCreateCompanionBuilder,
          $$IndicatorDaysTableUpdateCompanionBuilder,
          (IndicatorDay, $$IndicatorDaysTableReferences),
          IndicatorDay,
          PrefetchHooks Function({bool farmId, bool cohortId})
        > {
  $$IndicatorDaysTableTableManager(_$AppDatabase db, $IndicatorDaysTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$IndicatorDaysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$IndicatorDaysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$IndicatorDaysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> farmId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> cohortId = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<double?> hdp = const Value.absent(),
                Value<double?> hdp7 = const Value.absent(),
                Value<double?> dHdp7 = const Value.absent(),
                Value<double?> crackPct7 = const Value.absent(),
                Value<double?> feedG = const Value.absent(),
                Value<double?> mort7 = const Value.absent(),
                Value<int?> ageWk = const Value.absent(),
                Value<double?> expected = const Value.absent(),
                Value<double?> residual = const Value.absent(),
                Value<double?> ewma = const Value.absent(),
                Value<CohortStatus?> status = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => IndicatorDaysCompanion(
                id: id,
                farmId: farmId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                cohortId: cohortId,
                date: date,
                hdp: hdp,
                hdp7: hdp7,
                dHdp7: dHdp7,
                crackPct7: crackPct7,
                feedG: feedG,
                mort7: mort7,
                ageWk: ageWk,
                expected: expected,
                residual: residual,
                ewma: ewma,
                status: status,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String farmId,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                required String cohortId,
                required DateTime date,
                Value<double?> hdp = const Value.absent(),
                Value<double?> hdp7 = const Value.absent(),
                Value<double?> dHdp7 = const Value.absent(),
                Value<double?> crackPct7 = const Value.absent(),
                Value<double?> feedG = const Value.absent(),
                Value<double?> mort7 = const Value.absent(),
                Value<int?> ageWk = const Value.absent(),
                Value<double?> expected = const Value.absent(),
                Value<double?> residual = const Value.absent(),
                Value<double?> ewma = const Value.absent(),
                Value<CohortStatus?> status = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => IndicatorDaysCompanion.insert(
                id: id,
                farmId: farmId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                cohortId: cohortId,
                date: date,
                hdp: hdp,
                hdp7: hdp7,
                dHdp7: dHdp7,
                crackPct7: crackPct7,
                feedG: feedG,
                mort7: mort7,
                ageWk: ageWk,
                expected: expected,
                residual: residual,
                ewma: ewma,
                status: status,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$IndicatorDaysTable, IndicatorDay>(table),
                  $$IndicatorDaysTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({farmId = false, cohortId = false}) {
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
                    if (farmId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.farmId,
                        referencedTable: $$IndicatorDaysTableReferences
                            ._farmIdTable(db),
                        referencedColumn: $$IndicatorDaysTableReferences
                            ._farmIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (cohortId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.cohortId,
                        referencedTable: $$IndicatorDaysTableReferences
                            ._cohortIdTable(db),
                        referencedColumn: $$IndicatorDaysTableReferences
                            ._cohortIdTable(db)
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

typedef $$IndicatorDaysTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $IndicatorDaysTable,
      IndicatorDay,
      $$IndicatorDaysTableFilterComposer,
      $$IndicatorDaysTableOrderingComposer,
      $$IndicatorDaysTableAnnotationComposer,
      $$IndicatorDaysTableCreateCompanionBuilder,
      $$IndicatorDaysTableUpdateCompanionBuilder,
      (IndicatorDay, $$IndicatorDaysTableReferences),
      IndicatorDay,
      PrefetchHooks Function({bool farmId, bool cohortId})
    >;
typedef $$ParamSetsTableCreateCompanionBuilder = ParamSetsCompanion Function({
  required String id,
  required String farmId,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  required ParamKind kind,
  required int version,
  required String json,
  Value<bool> active,
  Value<String?> changedBy,
  Value<String?> note,
  Value<int> rowid,
});
typedef $$ParamSetsTableUpdateCompanionBuilder = ParamSetsCompanion Function({
  Value<String> id,
  Value<String> farmId,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<ParamKind> kind,
  Value<int> version,
  Value<String> json,
  Value<bool> active,
  Value<String?> changedBy,
  Value<String?> note,
  Value<int> rowid,
});

final class $$ParamSetsTableReferences
    extends BaseReferences<_$AppDatabase, $ParamSetsTable, ParamSet> {
  $$ParamSetsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $FarmsTable _farmIdTable(_$AppDatabase db) =>
      db.farms.createAlias('param_set__farm_id__farm__id');

  $$FarmsTableProcessedTableManager get farmId {
    final $_column = $_itemColumn<String>('farm_id')!;

    final manager = $$FarmsTableTableManager(
      $_db,
      $_db.farms,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_farmIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ParamSetsTableFilterComposer
    extends Composer<_$AppDatabase, $ParamSetsTable> {
  $$ParamSetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ParamKind, ParamKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get changedBy => $composableBuilder(
    column: $table.changedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  $$FarmsTableFilterComposer get farmId {
    final $$FarmsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableFilterComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ParamSetsTableOrderingComposer
    extends Composer<_$AppDatabase, $ParamSetsTable> {
  $$ParamSetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get changedBy => $composableBuilder(
    column: $table.changedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  $$FarmsTableOrderingComposer get farmId {
    final $$FarmsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableOrderingComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ParamSetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ParamSetsTable> {
  $$ParamSetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ParamKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get json =>
      $composableBuilder(column: $table.json, builder: (column) => column);

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);

  GeneratedColumn<String> get changedBy =>
      $composableBuilder(column: $table.changedBy, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  $$FarmsTableAnnotationComposer get farmId {
    final $$FarmsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableAnnotationComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ParamSetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ParamSetsTable,
          ParamSet,
          $$ParamSetsTableFilterComposer,
          $$ParamSetsTableOrderingComposer,
          $$ParamSetsTableAnnotationComposer,
          $$ParamSetsTableCreateCompanionBuilder,
          $$ParamSetsTableUpdateCompanionBuilder,
          (ParamSet, $$ParamSetsTableReferences),
          ParamSet,
          PrefetchHooks Function({bool farmId})
        > {
  $$ParamSetsTableTableManager(_$AppDatabase db, $ParamSetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ParamSetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ParamSetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ParamSetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> farmId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<ParamKind> kind = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> json = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<String?> changedBy = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ParamSetsCompanion(
                id: id,
                farmId: farmId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                kind: kind,
                version: version,
                json: json,
                active: active,
                changedBy: changedBy,
                note: note,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String farmId,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                required ParamKind kind,
                required int version,
                required String json,
                Value<bool> active = const Value.absent(),
                Value<String?> changedBy = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ParamSetsCompanion.insert(
                id: id,
                farmId: farmId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                kind: kind,
                version: version,
                json: json,
                active: active,
                changedBy: changedBy,
                note: note,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ParamSetsTable, ParamSet>(table),
                  $$ParamSetsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({farmId = false}) {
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
                    if (farmId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.farmId,
                        referencedTable: $$ParamSetsTableReferences
                            ._farmIdTable(db),
                        referencedColumn: $$ParamSetsTableReferences
                            ._farmIdTable(db)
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

typedef $$ParamSetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ParamSetsTable,
      ParamSet,
      $$ParamSetsTableFilterComposer,
      $$ParamSetsTableOrderingComposer,
      $$ParamSetsTableAnnotationComposer,
      $$ParamSetsTableCreateCompanionBuilder,
      $$ParamSetsTableUpdateCompanionBuilder,
      (ParamSet, $$ParamSetsTableReferences),
      ParamSet,
      PrefetchHooks Function({bool farmId})
    >;
typedef $$AuditEntriesTableCreateCompanionBuilder =
    AuditEntriesCompanion Function({
      required String id,
      required String farmId,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      required DateTime ts,
      required String kind,
      Value<String?> refId,
      required String payloadHash,
      Value<String?> model,
      Value<String?> paramVersion,
      Value<int> rowid,
    });
typedef $$AuditEntriesTableUpdateCompanionBuilder =
    AuditEntriesCompanion Function({
      Value<String> id,
      Value<String> farmId,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<DateTime> ts,
      Value<String> kind,
      Value<String?> refId,
      Value<String> payloadHash,
      Value<String?> model,
      Value<String?> paramVersion,
      Value<int> rowid,
    });

final class $$AuditEntriesTableReferences
    extends BaseReferences<_$AppDatabase, $AuditEntriesTable, AuditEntry> {
  $$AuditEntriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $FarmsTable _farmIdTable(_$AppDatabase db) =>
      db.farms.createAlias('audit_log__farm_id__farm__id');

  $$FarmsTableProcessedTableManager get farmId {
    final $_column = $_itemColumn<String>('farm_id')!;

    final manager = $$FarmsTableTableManager(
      $_db,
      $_db.farms,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_farmIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AuditEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $AuditEntriesTable> {
  $$AuditEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, DateTime> get ts =>
      $composableBuilder(
        column: $table.ts,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get refId => $composableBuilder(
    column: $table.refId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadHash => $composableBuilder(
    column: $table.payloadHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paramVersion => $composableBuilder(
    column: $table.paramVersion,
    builder: (column) => ColumnFilters(column),
  );

  $$FarmsTableFilterComposer get farmId {
    final $$FarmsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableFilterComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AuditEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $AuditEntriesTable> {
  $$AuditEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get ts => $composableBuilder(
    column: $table.ts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get refId => $composableBuilder(
    column: $table.refId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadHash => $composableBuilder(
    column: $table.payloadHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paramVersion => $composableBuilder(
    column: $table.paramVersion,
    builder: (column) => ColumnOrderings(column),
  );

  $$FarmsTableOrderingComposer get farmId {
    final $$FarmsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableOrderingComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AuditEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AuditEntriesTable> {
  $$AuditEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, DateTime> get ts =>
      $composableBuilder(column: $table.ts, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get refId =>
      $composableBuilder(column: $table.refId, builder: (column) => column);

  GeneratedColumn<String> get payloadHash => $composableBuilder(
    column: $table.payloadHash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get model =>
      $composableBuilder(column: $table.model, builder: (column) => column);

  GeneratedColumn<String> get paramVersion => $composableBuilder(
    column: $table.paramVersion,
    builder: (column) => column,
  );

  $$FarmsTableAnnotationComposer get farmId {
    final $$FarmsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableAnnotationComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AuditEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AuditEntriesTable,
          AuditEntry,
          $$AuditEntriesTableFilterComposer,
          $$AuditEntriesTableOrderingComposer,
          $$AuditEntriesTableAnnotationComposer,
          $$AuditEntriesTableCreateCompanionBuilder,
          $$AuditEntriesTableUpdateCompanionBuilder,
          (AuditEntry, $$AuditEntriesTableReferences),
          AuditEntry,
          PrefetchHooks Function({bool farmId})
        > {
  $$AuditEntriesTableTableManager(_$AppDatabase db, $AuditEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AuditEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AuditEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AuditEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> farmId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<DateTime> ts = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String?> refId = const Value.absent(),
                Value<String> payloadHash = const Value.absent(),
                Value<String?> model = const Value.absent(),
                Value<String?> paramVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AuditEntriesCompanion(
                id: id,
                farmId: farmId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                ts: ts,
                kind: kind,
                refId: refId,
                payloadHash: payloadHash,
                model: model,
                paramVersion: paramVersion,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String farmId,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                required DateTime ts,
                required String kind,
                Value<String?> refId = const Value.absent(),
                required String payloadHash,
                Value<String?> model = const Value.absent(),
                Value<String?> paramVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AuditEntriesCompanion.insert(
                id: id,
                farmId: farmId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                ts: ts,
                kind: kind,
                refId: refId,
                payloadHash: payloadHash,
                model: model,
                paramVersion: paramVersion,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AuditEntriesTable, AuditEntry>(table),
                  $$AuditEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({farmId = false}) {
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
                    if (farmId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.farmId,
                        referencedTable: $$AuditEntriesTableReferences
                            ._farmIdTable(db),
                        referencedColumn: $$AuditEntriesTableReferences
                            ._farmIdTable(db)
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

typedef $$AuditEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AuditEntriesTable,
      AuditEntry,
      $$AuditEntriesTableFilterComposer,
      $$AuditEntriesTableOrderingComposer,
      $$AuditEntriesTableAnnotationComposer,
      $$AuditEntriesTableCreateCompanionBuilder,
      $$AuditEntriesTableUpdateCompanionBuilder,
      (AuditEntry, $$AuditEntriesTableReferences),
      AuditEntry,
      PrefetchHooks Function({bool farmId})
    >;
typedef $$CasesTableCreateCompanionBuilder = CasesCompanion Function({
  required String id,
  required String farmId,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  required String cohortId,
  required DateTime openedAt,
  required CaseTrigger trigger,
  Value<DateTime?> alertDate,
  required CaseStatus status,
  required String evidenceJson,
  Value<String?> inputsJson,
  Value<String?> posteriorJson,
  required String paramVersion,
  Value<String?> signsJson,
  Value<int?> engineVersion,
  Value<int> rowid,
});
typedef $$CasesTableUpdateCompanionBuilder = CasesCompanion Function({
  Value<String> id,
  Value<String> farmId,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<String> cohortId,
  Value<DateTime> openedAt,
  Value<CaseTrigger> trigger,
  Value<DateTime?> alertDate,
  Value<CaseStatus> status,
  Value<String> evidenceJson,
  Value<String?> inputsJson,
  Value<String?> posteriorJson,
  Value<String> paramVersion,
  Value<String?> signsJson,
  Value<int?> engineVersion,
  Value<int> rowid,
});

final class $$CasesTableReferences
    extends BaseReferences<_$AppDatabase, $CasesTable, CaseRecord> {
  $$CasesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $FarmsTable _farmIdTable(_$AppDatabase db) =>
      db.farms.createAlias('cases__farm_id__farm__id');

  $$FarmsTableProcessedTableManager get farmId {
    final $_column = $_itemColumn<String>('farm_id')!;

    final manager = $$FarmsTableTableManager(
      $_db,
      $_db.farms,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_farmIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CohortsTable _cohortIdTable(_$AppDatabase db) =>
      db.cohorts.createAlias('cases__cohort_id__cohort__id');

  $$CohortsTableProcessedTableManager get cohortId {
    final $_column = $_itemColumn<String>('cohort_id')!;

    final manager = $$CohortsTableTableManager(
      $_db,
      $_db.cohorts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cohortIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$CaseRevisionsTable, List<CaseRevision>>
  _caseRevisionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.caseRevisions,
    aliasName: 'cases__id__case_revision__case_id',
  );

  $$CaseRevisionsTableProcessedTableManager get caseRevisionsRefs {
    final manager = $$CaseRevisionsTableTableManager(
      $_db,
      $_db.caseRevisions,
    ).filter((f) => f.caseId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_caseRevisionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RecommendationsTable, List<Recommendation>>
  _recommendationsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.recommendations,
    aliasName: 'cases__id__recommendation__case_id',
  );

  $$RecommendationsTableProcessedTableManager get recommendationsRefs {
    final manager = $$RecommendationsTableTableManager(
      $_db,
      $_db.recommendations,
    ).filter((f) => f.caseId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _recommendationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ReferralsTable, List<ReferralRow>>
  _referralsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.referrals,
    aliasName: 'cases__id__referral__case_id',
  );

  $$ReferralsTableProcessedTableManager get referralsRefs {
    final manager = $$ReferralsTableTableManager(
      $_db,
      $_db.referrals,
    ).filter((f) => f.caseId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_referralsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DecisionsTable, List<Decision>>
  _decisionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.decisions,
    aliasName: 'cases__id__decision__case_id',
  );

  $$DecisionsTableProcessedTableManager get decisionsRefs {
    final manager = $$DecisionsTableTableManager(
      $_db,
      $_db.decisions,
    ).filter((f) => f.caseId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_decisionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MessagesTable, List<ChatMessage>>
  _messagesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.messages,
    aliasName: 'cases__id__message__case_id',
  );

  $$MessagesTableProcessedTableManager get messagesRefs {
    final manager = $$MessagesTableTableManager(
      $_db,
      $_db.messages,
    ).filter((f) => f.caseId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_messagesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CasesTableFilterComposer extends Composer<_$AppDatabase, $CasesTable> {
  $$CasesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, DateTime> get openedAt =>
      $composableBuilder(
        column: $table.openedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<CaseTrigger, CaseTrigger, String>
  get trigger => $composableBuilder(
    column: $table.trigger,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, String> get alertDate =>
      $composableBuilder(
        column: $table.alertDate,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<CaseStatus, CaseStatus, String> get status =>
      $composableBuilder(
        column: $table.status,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get evidenceJson => $composableBuilder(
    column: $table.evidenceJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get inputsJson => $composableBuilder(
    column: $table.inputsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get posteriorJson => $composableBuilder(
    column: $table.posteriorJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paramVersion => $composableBuilder(
    column: $table.paramVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get signsJson => $composableBuilder(
    column: $table.signsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get engineVersion => $composableBuilder(
    column: $table.engineVersion,
    builder: (column) => ColumnFilters(column),
  );

  $$FarmsTableFilterComposer get farmId {
    final $$FarmsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableFilterComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CohortsTableFilterComposer get cohortId {
    final $$CohortsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cohortId,
      referencedTable: $db.cohorts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CohortsTableFilterComposer(
            $db: $db,
            $table: $db.cohorts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> caseRevisionsRefs(
    Expression<bool> Function($$CaseRevisionsTableFilterComposer f) f,
  ) {
    final $$CaseRevisionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.caseRevisions,
      getReferencedColumn: (t) => t.caseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CaseRevisionsTableFilterComposer(
            $db: $db,
            $table: $db.caseRevisions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> recommendationsRefs(
    Expression<bool> Function($$RecommendationsTableFilterComposer f) f,
  ) {
    final $$RecommendationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recommendations,
      getReferencedColumn: (t) => t.caseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecommendationsTableFilterComposer(
            $db: $db,
            $table: $db.recommendations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> referralsRefs(
    Expression<bool> Function($$ReferralsTableFilterComposer f) f,
  ) {
    final $$ReferralsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.referrals,
      getReferencedColumn: (t) => t.caseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReferralsTableFilterComposer(
            $db: $db,
            $table: $db.referrals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> decisionsRefs(
    Expression<bool> Function($$DecisionsTableFilterComposer f) f,
  ) {
    final $$DecisionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.decisions,
      getReferencedColumn: (t) => t.caseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecisionsTableFilterComposer(
            $db: $db,
            $table: $db.decisions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> messagesRefs(
    Expression<bool> Function($$MessagesTableFilterComposer f) f,
  ) {
    final $$MessagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.messages,
      getReferencedColumn: (t) => t.caseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessagesTableFilterComposer(
            $db: $db,
            $table: $db.messages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CasesTableOrderingComposer
    extends Composer<_$AppDatabase, $CasesTable> {
  $$CasesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get openedAt => $composableBuilder(
    column: $table.openedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trigger => $composableBuilder(
    column: $table.trigger,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alertDate => $composableBuilder(
    column: $table.alertDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get evidenceJson => $composableBuilder(
    column: $table.evidenceJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get inputsJson => $composableBuilder(
    column: $table.inputsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get posteriorJson => $composableBuilder(
    column: $table.posteriorJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paramVersion => $composableBuilder(
    column: $table.paramVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get signsJson => $composableBuilder(
    column: $table.signsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get engineVersion => $composableBuilder(
    column: $table.engineVersion,
    builder: (column) => ColumnOrderings(column),
  );

  $$FarmsTableOrderingComposer get farmId {
    final $$FarmsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableOrderingComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CohortsTableOrderingComposer get cohortId {
    final $$CohortsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cohortId,
      referencedTable: $db.cohorts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CohortsTableOrderingComposer(
            $db: $db,
            $table: $db.cohorts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CasesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CasesTable> {
  $$CasesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, DateTime> get openedAt =>
      $composableBuilder(column: $table.openedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CaseTrigger, String> get trigger =>
      $composableBuilder(column: $table.trigger, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, String> get alertDate =>
      $composableBuilder(column: $table.alertDate, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CaseStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get evidenceJson => $composableBuilder(
    column: $table.evidenceJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get inputsJson => $composableBuilder(
    column: $table.inputsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get posteriorJson => $composableBuilder(
    column: $table.posteriorJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get paramVersion => $composableBuilder(
    column: $table.paramVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get signsJson =>
      $composableBuilder(column: $table.signsJson, builder: (column) => column);

  GeneratedColumn<int> get engineVersion => $composableBuilder(
    column: $table.engineVersion,
    builder: (column) => column,
  );

  $$FarmsTableAnnotationComposer get farmId {
    final $$FarmsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableAnnotationComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CohortsTableAnnotationComposer get cohortId {
    final $$CohortsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cohortId,
      referencedTable: $db.cohorts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CohortsTableAnnotationComposer(
            $db: $db,
            $table: $db.cohorts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> caseRevisionsRefs<T extends Object>(
    Expression<T> Function($$CaseRevisionsTableAnnotationComposer a) f,
  ) {
    final $$CaseRevisionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.caseRevisions,
      getReferencedColumn: (t) => t.caseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CaseRevisionsTableAnnotationComposer(
            $db: $db,
            $table: $db.caseRevisions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> recommendationsRefs<T extends Object>(
    Expression<T> Function($$RecommendationsTableAnnotationComposer a) f,
  ) {
    final $$RecommendationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recommendations,
      getReferencedColumn: (t) => t.caseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecommendationsTableAnnotationComposer(
            $db: $db,
            $table: $db.recommendations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> referralsRefs<T extends Object>(
    Expression<T> Function($$ReferralsTableAnnotationComposer a) f,
  ) {
    final $$ReferralsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.referrals,
      getReferencedColumn: (t) => t.caseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReferralsTableAnnotationComposer(
            $db: $db,
            $table: $db.referrals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> decisionsRefs<T extends Object>(
    Expression<T> Function($$DecisionsTableAnnotationComposer a) f,
  ) {
    final $$DecisionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.decisions,
      getReferencedColumn: (t) => t.caseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecisionsTableAnnotationComposer(
            $db: $db,
            $table: $db.decisions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> messagesRefs<T extends Object>(
    Expression<T> Function($$MessagesTableAnnotationComposer a) f,
  ) {
    final $$MessagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.messages,
      getReferencedColumn: (t) => t.caseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessagesTableAnnotationComposer(
            $db: $db,
            $table: $db.messages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CasesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CasesTable,
          CaseRecord,
          $$CasesTableFilterComposer,
          $$CasesTableOrderingComposer,
          $$CasesTableAnnotationComposer,
          $$CasesTableCreateCompanionBuilder,
          $$CasesTableUpdateCompanionBuilder,
          (CaseRecord, $$CasesTableReferences),
          CaseRecord,
          PrefetchHooks Function({
            bool farmId,
            bool cohortId,
            bool caseRevisionsRefs,
            bool recommendationsRefs,
            bool referralsRefs,
            bool decisionsRefs,
            bool messagesRefs,
          })
        > {
  $$CasesTableTableManager(_$AppDatabase db, $CasesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CasesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CasesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CasesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> farmId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> cohortId = const Value.absent(),
                Value<DateTime> openedAt = const Value.absent(),
                Value<CaseTrigger> trigger = const Value.absent(),
                Value<DateTime?> alertDate = const Value.absent(),
                Value<CaseStatus> status = const Value.absent(),
                Value<String> evidenceJson = const Value.absent(),
                Value<String?> inputsJson = const Value.absent(),
                Value<String?> posteriorJson = const Value.absent(),
                Value<String> paramVersion = const Value.absent(),
                Value<String?> signsJson = const Value.absent(),
                Value<int?> engineVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CasesCompanion(
                id: id,
                farmId: farmId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                cohortId: cohortId,
                openedAt: openedAt,
                trigger: trigger,
                alertDate: alertDate,
                status: status,
                evidenceJson: evidenceJson,
                inputsJson: inputsJson,
                posteriorJson: posteriorJson,
                paramVersion: paramVersion,
                signsJson: signsJson,
                engineVersion: engineVersion,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String farmId,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                required String cohortId,
                required DateTime openedAt,
                required CaseTrigger trigger,
                Value<DateTime?> alertDate = const Value.absent(),
                required CaseStatus status,
                required String evidenceJson,
                Value<String?> inputsJson = const Value.absent(),
                Value<String?> posteriorJson = const Value.absent(),
                required String paramVersion,
                Value<String?> signsJson = const Value.absent(),
                Value<int?> engineVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CasesCompanion.insert(
                id: id,
                farmId: farmId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                cohortId: cohortId,
                openedAt: openedAt,
                trigger: trigger,
                alertDate: alertDate,
                status: status,
                evidenceJson: evidenceJson,
                inputsJson: inputsJson,
                posteriorJson: posteriorJson,
                paramVersion: paramVersion,
                signsJson: signsJson,
                engineVersion: engineVersion,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CasesTable, CaseRecord>(table),
                  $$CasesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                farmId = false,
                cohortId = false,
                caseRevisionsRefs = false,
                recommendationsRefs = false,
                referralsRefs = false,
                decisionsRefs = false,
                messagesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (caseRevisionsRefs) db.caseRevisions,
                    if (recommendationsRefs) db.recommendations,
                    if (referralsRefs) db.referrals,
                    if (decisionsRefs) db.decisions,
                    if (messagesRefs) db.messages,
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
                        if (farmId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.farmId,
                            referencedTable: $$CasesTableReferences
                                ._farmIdTable(db),
                            referencedColumn: $$CasesTableReferences
                                ._farmIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (cohortId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.cohortId,
                            referencedTable: $$CasesTableReferences
                                ._cohortIdTable(db),
                            referencedColumn: $$CasesTableReferences
                                ._cohortIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (caseRevisionsRefs)
                        await $_getPrefetchedDataByColumns<
                          CaseRecord,
                          $CasesTable,
                          CaseRevision,
                          $CaseRevisionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CasesTableReferences
                              ._caseRevisionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CasesTableReferences(
                                db,
                                table,
                                p0,
                              ).caseRevisionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'case_id',
                          typedResults: items,
                        ),
                      if (recommendationsRefs)
                        await $_getPrefetchedDataByColumns<
                          CaseRecord,
                          $CasesTable,
                          Recommendation,
                          $RecommendationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CasesTableReferences
                              ._recommendationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CasesTableReferences(
                                db,
                                table,
                                p0,
                              ).recommendationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'case_id',
                          typedResults: items,
                        ),
                      if (referralsRefs)
                        await $_getPrefetchedDataByColumns<
                          CaseRecord,
                          $CasesTable,
                          ReferralRow,
                          $ReferralsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CasesTableReferences
                              ._referralsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CasesTableReferences(
                                db,
                                table,
                                p0,
                              ).referralsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'case_id',
                          typedResults: items,
                        ),
                      if (decisionsRefs)
                        await $_getPrefetchedDataByColumns<
                          CaseRecord,
                          $CasesTable,
                          Decision,
                          $DecisionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CasesTableReferences
                              ._decisionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CasesTableReferences(
                                db,
                                table,
                                p0,
                              ).decisionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'case_id',
                          typedResults: items,
                        ),
                      if (messagesRefs)
                        await $_getPrefetchedDataByColumns<
                          CaseRecord,
                          $CasesTable,
                          ChatMessage,
                          $MessagesTable
                        >(
                          currentTable: table,
                          referencedTable: $$CasesTableReferences
                              ._messagesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CasesTableReferences(
                                db,
                                table,
                                p0,
                              ).messagesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'case_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CasesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CasesTable,
      CaseRecord,
      $$CasesTableFilterComposer,
      $$CasesTableOrderingComposer,
      $$CasesTableAnnotationComposer,
      $$CasesTableCreateCompanionBuilder,
      $$CasesTableUpdateCompanionBuilder,
      (CaseRecord, $$CasesTableReferences),
      CaseRecord,
      PrefetchHooks Function({
        bool farmId,
        bool cohortId,
        bool caseRevisionsRefs,
        bool recommendationsRefs,
        bool referralsRefs,
        bool decisionsRefs,
        bool messagesRefs,
      })
    >;
typedef $$CaseRevisionsTableCreateCompanionBuilder =
    CaseRevisionsCompanion Function({
      required String id,
      required String farmId,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      required String caseId,
      required String inputsJson,
      required String posteriorJson,
      required String paramVersion,
      required int engineVersion,
      Value<int> rowid,
    });
typedef $$CaseRevisionsTableUpdateCompanionBuilder =
    CaseRevisionsCompanion Function({
      Value<String> id,
      Value<String> farmId,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<String> caseId,
      Value<String> inputsJson,
      Value<String> posteriorJson,
      Value<String> paramVersion,
      Value<int> engineVersion,
      Value<int> rowid,
    });

final class $$CaseRevisionsTableReferences
    extends BaseReferences<_$AppDatabase, $CaseRevisionsTable, CaseRevision> {
  $$CaseRevisionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $FarmsTable _farmIdTable(_$AppDatabase db) =>
      db.farms.createAlias('case_revision__farm_id__farm__id');

  $$FarmsTableProcessedTableManager get farmId {
    final $_column = $_itemColumn<String>('farm_id')!;

    final manager = $$FarmsTableTableManager(
      $_db,
      $_db.farms,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_farmIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CasesTable _caseIdTable(_$AppDatabase db) =>
      db.cases.createAlias('case_revision__case_id__cases__id');

  $$CasesTableProcessedTableManager get caseId {
    final $_column = $_itemColumn<String>('case_id')!;

    final manager = $$CasesTableTableManager(
      $_db,
      $_db.cases,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_caseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CaseRevisionsTableFilterComposer
    extends Composer<_$AppDatabase, $CaseRevisionsTable> {
  $$CaseRevisionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get inputsJson => $composableBuilder(
    column: $table.inputsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get posteriorJson => $composableBuilder(
    column: $table.posteriorJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paramVersion => $composableBuilder(
    column: $table.paramVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get engineVersion => $composableBuilder(
    column: $table.engineVersion,
    builder: (column) => ColumnFilters(column),
  );

  $$FarmsTableFilterComposer get farmId {
    final $$FarmsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableFilterComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CasesTableFilterComposer get caseId {
    final $$CasesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.caseId,
      referencedTable: $db.cases,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CasesTableFilterComposer(
            $db: $db,
            $table: $db.cases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CaseRevisionsTableOrderingComposer
    extends Composer<_$AppDatabase, $CaseRevisionsTable> {
  $$CaseRevisionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get inputsJson => $composableBuilder(
    column: $table.inputsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get posteriorJson => $composableBuilder(
    column: $table.posteriorJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paramVersion => $composableBuilder(
    column: $table.paramVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get engineVersion => $composableBuilder(
    column: $table.engineVersion,
    builder: (column) => ColumnOrderings(column),
  );

  $$FarmsTableOrderingComposer get farmId {
    final $$FarmsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableOrderingComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CasesTableOrderingComposer get caseId {
    final $$CasesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.caseId,
      referencedTable: $db.cases,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CasesTableOrderingComposer(
            $db: $db,
            $table: $db.cases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CaseRevisionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CaseRevisionsTable> {
  $$CaseRevisionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get inputsJson => $composableBuilder(
    column: $table.inputsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get posteriorJson => $composableBuilder(
    column: $table.posteriorJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get paramVersion => $composableBuilder(
    column: $table.paramVersion,
    builder: (column) => column,
  );

  GeneratedColumn<int> get engineVersion => $composableBuilder(
    column: $table.engineVersion,
    builder: (column) => column,
  );

  $$FarmsTableAnnotationComposer get farmId {
    final $$FarmsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableAnnotationComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CasesTableAnnotationComposer get caseId {
    final $$CasesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.caseId,
      referencedTable: $db.cases,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CasesTableAnnotationComposer(
            $db: $db,
            $table: $db.cases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CaseRevisionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CaseRevisionsTable,
          CaseRevision,
          $$CaseRevisionsTableFilterComposer,
          $$CaseRevisionsTableOrderingComposer,
          $$CaseRevisionsTableAnnotationComposer,
          $$CaseRevisionsTableCreateCompanionBuilder,
          $$CaseRevisionsTableUpdateCompanionBuilder,
          (CaseRevision, $$CaseRevisionsTableReferences),
          CaseRevision,
          PrefetchHooks Function({bool farmId, bool caseId})
        > {
  $$CaseRevisionsTableTableManager(_$AppDatabase db, $CaseRevisionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CaseRevisionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CaseRevisionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CaseRevisionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> farmId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> caseId = const Value.absent(),
                Value<String> inputsJson = const Value.absent(),
                Value<String> posteriorJson = const Value.absent(),
                Value<String> paramVersion = const Value.absent(),
                Value<int> engineVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CaseRevisionsCompanion(
                id: id,
                farmId: farmId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                caseId: caseId,
                inputsJson: inputsJson,
                posteriorJson: posteriorJson,
                paramVersion: paramVersion,
                engineVersion: engineVersion,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String farmId,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                required String caseId,
                required String inputsJson,
                required String posteriorJson,
                required String paramVersion,
                required int engineVersion,
                Value<int> rowid = const Value.absent(),
              }) => CaseRevisionsCompanion.insert(
                id: id,
                farmId: farmId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                caseId: caseId,
                inputsJson: inputsJson,
                posteriorJson: posteriorJson,
                paramVersion: paramVersion,
                engineVersion: engineVersion,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CaseRevisionsTable, CaseRevision>(table),
                  $$CaseRevisionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({farmId = false, caseId = false}) {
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
                    if (farmId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.farmId,
                        referencedTable: $$CaseRevisionsTableReferences
                            ._farmIdTable(db),
                        referencedColumn: $$CaseRevisionsTableReferences
                            ._farmIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (caseId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.caseId,
                        referencedTable: $$CaseRevisionsTableReferences
                            ._caseIdTable(db),
                        referencedColumn: $$CaseRevisionsTableReferences
                            ._caseIdTable(db)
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

typedef $$CaseRevisionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CaseRevisionsTable,
      CaseRevision,
      $$CaseRevisionsTableFilterComposer,
      $$CaseRevisionsTableOrderingComposer,
      $$CaseRevisionsTableAnnotationComposer,
      $$CaseRevisionsTableCreateCompanionBuilder,
      $$CaseRevisionsTableUpdateCompanionBuilder,
      (CaseRevision, $$CaseRevisionsTableReferences),
      CaseRevision,
      PrefetchHooks Function({bool farmId, bool caseId})
    >;
typedef $$RecommendationsTableCreateCompanionBuilder =
    RecommendationsCompanion Function({
      required String id,
      required String farmId,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      required String caseId,
      required int rank,
      required ActionId actionId,
      Value<double?> eu,
      Value<Confidence?> confidence,
      required String planJson,
      Value<int> rowid,
    });
typedef $$RecommendationsTableUpdateCompanionBuilder =
    RecommendationsCompanion Function({
      Value<String> id,
      Value<String> farmId,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<String> caseId,
      Value<int> rank,
      Value<ActionId> actionId,
      Value<double?> eu,
      Value<Confidence?> confidence,
      Value<String> planJson,
      Value<int> rowid,
    });

final class $$RecommendationsTableReferences
    extends
        BaseReferences<_$AppDatabase, $RecommendationsTable, Recommendation> {
  $$RecommendationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $FarmsTable _farmIdTable(_$AppDatabase db) =>
      db.farms.createAlias('recommendation__farm_id__farm__id');

  $$FarmsTableProcessedTableManager get farmId {
    final $_column = $_itemColumn<String>('farm_id')!;

    final manager = $$FarmsTableTableManager(
      $_db,
      $_db.farms,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_farmIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CasesTable _caseIdTable(_$AppDatabase db) =>
      db.cases.createAlias('recommendation__case_id__cases__id');

  $$CasesTableProcessedTableManager get caseId {
    final $_column = $_itemColumn<String>('case_id')!;

    final manager = $$CasesTableTableManager(
      $_db,
      $_db.cases,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_caseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RecommendationsTableFilterComposer
    extends Composer<_$AppDatabase, $RecommendationsTable> {
  $$RecommendationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rank => $composableBuilder(
    column: $table.rank,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ActionId, ActionId, String> get actionId =>
      $composableBuilder(
        column: $table.actionId,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<double> get eu => $composableBuilder(
    column: $table.eu,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Confidence?, Confidence, String>
  get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get planJson => $composableBuilder(
    column: $table.planJson,
    builder: (column) => ColumnFilters(column),
  );

  $$FarmsTableFilterComposer get farmId {
    final $$FarmsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableFilterComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CasesTableFilterComposer get caseId {
    final $$CasesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.caseId,
      referencedTable: $db.cases,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CasesTableFilterComposer(
            $db: $db,
            $table: $db.cases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecommendationsTableOrderingComposer
    extends Composer<_$AppDatabase, $RecommendationsTable> {
  $$RecommendationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rank => $composableBuilder(
    column: $table.rank,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actionId => $composableBuilder(
    column: $table.actionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get eu => $composableBuilder(
    column: $table.eu,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get planJson => $composableBuilder(
    column: $table.planJson,
    builder: (column) => ColumnOrderings(column),
  );

  $$FarmsTableOrderingComposer get farmId {
    final $$FarmsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableOrderingComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CasesTableOrderingComposer get caseId {
    final $$CasesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.caseId,
      referencedTable: $db.cases,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CasesTableOrderingComposer(
            $db: $db,
            $table: $db.cases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecommendationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecommendationsTable> {
  $$RecommendationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get rank =>
      $composableBuilder(column: $table.rank, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ActionId, String> get actionId =>
      $composableBuilder(column: $table.actionId, builder: (column) => column);

  GeneratedColumn<double> get eu =>
      $composableBuilder(column: $table.eu, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Confidence?, String> get confidence =>
      $composableBuilder(
        column: $table.confidence,
        builder: (column) => column,
      );

  GeneratedColumn<String> get planJson =>
      $composableBuilder(column: $table.planJson, builder: (column) => column);

  $$FarmsTableAnnotationComposer get farmId {
    final $$FarmsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableAnnotationComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CasesTableAnnotationComposer get caseId {
    final $$CasesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.caseId,
      referencedTable: $db.cases,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CasesTableAnnotationComposer(
            $db: $db,
            $table: $db.cases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecommendationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecommendationsTable,
          Recommendation,
          $$RecommendationsTableFilterComposer,
          $$RecommendationsTableOrderingComposer,
          $$RecommendationsTableAnnotationComposer,
          $$RecommendationsTableCreateCompanionBuilder,
          $$RecommendationsTableUpdateCompanionBuilder,
          (Recommendation, $$RecommendationsTableReferences),
          Recommendation,
          PrefetchHooks Function({bool farmId, bool caseId})
        > {
  $$RecommendationsTableTableManager(
    _$AppDatabase db,
    $RecommendationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecommendationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecommendationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecommendationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> farmId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> caseId = const Value.absent(),
                Value<int> rank = const Value.absent(),
                Value<ActionId> actionId = const Value.absent(),
                Value<double?> eu = const Value.absent(),
                Value<Confidence?> confidence = const Value.absent(),
                Value<String> planJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecommendationsCompanion(
                id: id,
                farmId: farmId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                caseId: caseId,
                rank: rank,
                actionId: actionId,
                eu: eu,
                confidence: confidence,
                planJson: planJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String farmId,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                required String caseId,
                required int rank,
                required ActionId actionId,
                Value<double?> eu = const Value.absent(),
                Value<Confidence?> confidence = const Value.absent(),
                required String planJson,
                Value<int> rowid = const Value.absent(),
              }) => RecommendationsCompanion.insert(
                id: id,
                farmId: farmId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                caseId: caseId,
                rank: rank,
                actionId: actionId,
                eu: eu,
                confidence: confidence,
                planJson: planJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecommendationsTable, Recommendation>(table),
                  $$RecommendationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({farmId = false, caseId = false}) {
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
                    if (farmId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.farmId,
                        referencedTable: $$RecommendationsTableReferences
                            ._farmIdTable(db),
                        referencedColumn: $$RecommendationsTableReferences
                            ._farmIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (caseId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.caseId,
                        referencedTable: $$RecommendationsTableReferences
                            ._caseIdTable(db),
                        referencedColumn: $$RecommendationsTableReferences
                            ._caseIdTable(db)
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

typedef $$RecommendationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecommendationsTable,
      Recommendation,
      $$RecommendationsTableFilterComposer,
      $$RecommendationsTableOrderingComposer,
      $$RecommendationsTableAnnotationComposer,
      $$RecommendationsTableCreateCompanionBuilder,
      $$RecommendationsTableUpdateCompanionBuilder,
      (Recommendation, $$RecommendationsTableReferences),
      Recommendation,
      PrefetchHooks Function({bool farmId, bool caseId})
    >;
typedef $$ReferralsTableCreateCompanionBuilder = ReferralsCompanion Function({
  required String id,
  required String farmId,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  required String caseId,
  required String ruleIds,
  Value<String?> pdfPath,
  Value<DateTime?> sharedAt,
  Value<int> rowid,
});
typedef $$ReferralsTableUpdateCompanionBuilder = ReferralsCompanion Function({
  Value<String> id,
  Value<String> farmId,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<String> caseId,
  Value<String> ruleIds,
  Value<String?> pdfPath,
  Value<DateTime?> sharedAt,
  Value<int> rowid,
});

final class $$ReferralsTableReferences
    extends BaseReferences<_$AppDatabase, $ReferralsTable, ReferralRow> {
  $$ReferralsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $FarmsTable _farmIdTable(_$AppDatabase db) =>
      db.farms.createAlias('referral__farm_id__farm__id');

  $$FarmsTableProcessedTableManager get farmId {
    final $_column = $_itemColumn<String>('farm_id')!;

    final manager = $$FarmsTableTableManager(
      $_db,
      $_db.farms,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_farmIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CasesTable _caseIdTable(_$AppDatabase db) =>
      db.cases.createAlias('referral__case_id__cases__id');

  $$CasesTableProcessedTableManager get caseId {
    final $_column = $_itemColumn<String>('case_id')!;

    final manager = $$CasesTableTableManager(
      $_db,
      $_db.cases,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_caseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ReferralsTableFilterComposer
    extends Composer<_$AppDatabase, $ReferralsTable> {
  $$ReferralsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ruleIds => $composableBuilder(
    column: $table.ruleIds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pdfPath => $composableBuilder(
    column: $table.pdfPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, DateTime> get sharedAt =>
      $composableBuilder(
        column: $table.sharedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$FarmsTableFilterComposer get farmId {
    final $$FarmsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableFilterComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CasesTableFilterComposer get caseId {
    final $$CasesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.caseId,
      referencedTable: $db.cases,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CasesTableFilterComposer(
            $db: $db,
            $table: $db.cases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReferralsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReferralsTable> {
  $$ReferralsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ruleIds => $composableBuilder(
    column: $table.ruleIds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pdfPath => $composableBuilder(
    column: $table.pdfPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get sharedAt => $composableBuilder(
    column: $table.sharedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$FarmsTableOrderingComposer get farmId {
    final $$FarmsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableOrderingComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CasesTableOrderingComposer get caseId {
    final $$CasesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.caseId,
      referencedTable: $db.cases,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CasesTableOrderingComposer(
            $db: $db,
            $table: $db.cases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReferralsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReferralsTable> {
  $$ReferralsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get ruleIds =>
      $composableBuilder(column: $table.ruleIds, builder: (column) => column);

  GeneratedColumn<String> get pdfPath =>
      $composableBuilder(column: $table.pdfPath, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, DateTime> get sharedAt =>
      $composableBuilder(column: $table.sharedAt, builder: (column) => column);

  $$FarmsTableAnnotationComposer get farmId {
    final $$FarmsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableAnnotationComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CasesTableAnnotationComposer get caseId {
    final $$CasesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.caseId,
      referencedTable: $db.cases,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CasesTableAnnotationComposer(
            $db: $db,
            $table: $db.cases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReferralsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReferralsTable,
          ReferralRow,
          $$ReferralsTableFilterComposer,
          $$ReferralsTableOrderingComposer,
          $$ReferralsTableAnnotationComposer,
          $$ReferralsTableCreateCompanionBuilder,
          $$ReferralsTableUpdateCompanionBuilder,
          (ReferralRow, $$ReferralsTableReferences),
          ReferralRow,
          PrefetchHooks Function({bool farmId, bool caseId})
        > {
  $$ReferralsTableTableManager(_$AppDatabase db, $ReferralsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReferralsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReferralsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReferralsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> farmId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> caseId = const Value.absent(),
                Value<String> ruleIds = const Value.absent(),
                Value<String?> pdfPath = const Value.absent(),
                Value<DateTime?> sharedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReferralsCompanion(
                id: id,
                farmId: farmId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                caseId: caseId,
                ruleIds: ruleIds,
                pdfPath: pdfPath,
                sharedAt: sharedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String farmId,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                required String caseId,
                required String ruleIds,
                Value<String?> pdfPath = const Value.absent(),
                Value<DateTime?> sharedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReferralsCompanion.insert(
                id: id,
                farmId: farmId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                caseId: caseId,
                ruleIds: ruleIds,
                pdfPath: pdfPath,
                sharedAt: sharedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReferralsTable, ReferralRow>(table),
                  $$ReferralsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({farmId = false, caseId = false}) {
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
                    if (farmId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.farmId,
                        referencedTable: $$ReferralsTableReferences
                            ._farmIdTable(db),
                        referencedColumn: $$ReferralsTableReferences
                            ._farmIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (caseId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.caseId,
                        referencedTable: $$ReferralsTableReferences
                            ._caseIdTable(db),
                        referencedColumn: $$ReferralsTableReferences
                            ._caseIdTable(db)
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

typedef $$ReferralsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReferralsTable,
      ReferralRow,
      $$ReferralsTableFilterComposer,
      $$ReferralsTableOrderingComposer,
      $$ReferralsTableAnnotationComposer,
      $$ReferralsTableCreateCompanionBuilder,
      $$ReferralsTableUpdateCompanionBuilder,
      (ReferralRow, $$ReferralsTableReferences),
      ReferralRow,
      PrefetchHooks Function({bool farmId, bool caseId})
    >;
typedef $$DecisionsTableCreateCompanionBuilder = DecisionsCompanion Function({
  required String id,
  required String farmId,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  required String caseId,
  required DecisionChoice choice,
  Value<ActionId?> actionId,
  Value<String?> reason,
  required DateTime decidedAt,
  Value<int> rowid,
});
typedef $$DecisionsTableUpdateCompanionBuilder = DecisionsCompanion Function({
  Value<String> id,
  Value<String> farmId,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<String> caseId,
  Value<DecisionChoice> choice,
  Value<ActionId?> actionId,
  Value<String?> reason,
  Value<DateTime> decidedAt,
  Value<int> rowid,
});

final class $$DecisionsTableReferences
    extends BaseReferences<_$AppDatabase, $DecisionsTable, Decision> {
  $$DecisionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $FarmsTable _farmIdTable(_$AppDatabase db) =>
      db.farms.createAlias('decision__farm_id__farm__id');

  $$FarmsTableProcessedTableManager get farmId {
    final $_column = $_itemColumn<String>('farm_id')!;

    final manager = $$FarmsTableTableManager(
      $_db,
      $_db.farms,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_farmIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CasesTable _caseIdTable(_$AppDatabase db) =>
      db.cases.createAlias('decision__case_id__cases__id');

  $$CasesTableProcessedTableManager get caseId {
    final $_column = $_itemColumn<String>('case_id')!;

    final manager = $$CasesTableTableManager(
      $_db,
      $_db.cases,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_caseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$OutcomesTable, List<Outcome>> _outcomesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.outcomes,
    aliasName: 'decision__id__outcome__decision_id',
  );

  $$OutcomesTableProcessedTableManager get outcomesRefs {
    final manager = $$OutcomesTableTableManager(
      $_db,
      $_db.outcomes,
    ).filter((f) => f.decisionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_outcomesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DecisionsTableFilterComposer
    extends Composer<_$AppDatabase, $DecisionsTable> {
  $$DecisionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DecisionChoice, DecisionChoice, String>
  get choice => $composableBuilder(
    column: $table.choice,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<ActionId?, ActionId, String> get actionId =>
      $composableBuilder(
        column: $table.actionId,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, DateTime> get decidedAt =>
      $composableBuilder(
        column: $table.decidedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$FarmsTableFilterComposer get farmId {
    final $$FarmsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableFilterComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CasesTableFilterComposer get caseId {
    final $$CasesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.caseId,
      referencedTable: $db.cases,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CasesTableFilterComposer(
            $db: $db,
            $table: $db.cases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> outcomesRefs(
    Expression<bool> Function($$OutcomesTableFilterComposer f) f,
  ) {
    final $$OutcomesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outcomes,
      getReferencedColumn: (t) => t.decisionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutcomesTableFilterComposer(
            $db: $db,
            $table: $db.outcomes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DecisionsTableOrderingComposer
    extends Composer<_$AppDatabase, $DecisionsTable> {
  $$DecisionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get choice => $composableBuilder(
    column: $table.choice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actionId => $composableBuilder(
    column: $table.actionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get decidedAt => $composableBuilder(
    column: $table.decidedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$FarmsTableOrderingComposer get farmId {
    final $$FarmsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableOrderingComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CasesTableOrderingComposer get caseId {
    final $$CasesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.caseId,
      referencedTable: $db.cases,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CasesTableOrderingComposer(
            $db: $db,
            $table: $db.cases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DecisionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DecisionsTable> {
  $$DecisionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DecisionChoice, String> get choice =>
      $composableBuilder(column: $table.choice, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ActionId?, String> get actionId =>
      $composableBuilder(column: $table.actionId, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, DateTime> get decidedAt =>
      $composableBuilder(column: $table.decidedAt, builder: (column) => column);

  $$FarmsTableAnnotationComposer get farmId {
    final $$FarmsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableAnnotationComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CasesTableAnnotationComposer get caseId {
    final $$CasesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.caseId,
      referencedTable: $db.cases,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CasesTableAnnotationComposer(
            $db: $db,
            $table: $db.cases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> outcomesRefs<T extends Object>(
    Expression<T> Function($$OutcomesTableAnnotationComposer a) f,
  ) {
    final $$OutcomesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outcomes,
      getReferencedColumn: (t) => t.decisionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutcomesTableAnnotationComposer(
            $db: $db,
            $table: $db.outcomes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DecisionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DecisionsTable,
          Decision,
          $$DecisionsTableFilterComposer,
          $$DecisionsTableOrderingComposer,
          $$DecisionsTableAnnotationComposer,
          $$DecisionsTableCreateCompanionBuilder,
          $$DecisionsTableUpdateCompanionBuilder,
          (Decision, $$DecisionsTableReferences),
          Decision,
          PrefetchHooks Function({bool farmId, bool caseId, bool outcomesRefs})
        > {
  $$DecisionsTableTableManager(_$AppDatabase db, $DecisionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DecisionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DecisionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DecisionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> farmId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> caseId = const Value.absent(),
                Value<DecisionChoice> choice = const Value.absent(),
                Value<ActionId?> actionId = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<DateTime> decidedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DecisionsCompanion(
                id: id,
                farmId: farmId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                caseId: caseId,
                choice: choice,
                actionId: actionId,
                reason: reason,
                decidedAt: decidedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String farmId,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                required String caseId,
                required DecisionChoice choice,
                Value<ActionId?> actionId = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                required DateTime decidedAt,
                Value<int> rowid = const Value.absent(),
              }) => DecisionsCompanion.insert(
                id: id,
                farmId: farmId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                caseId: caseId,
                choice: choice,
                actionId: actionId,
                reason: reason,
                decidedAt: decidedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DecisionsTable, Decision>(table),
                  $$DecisionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({farmId = false, caseId = false, outcomesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [if (outcomesRefs) db.outcomes],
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
                        if (farmId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.farmId,
                            referencedTable: $$DecisionsTableReferences
                                ._farmIdTable(db),
                            referencedColumn: $$DecisionsTableReferences
                                ._farmIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (caseId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.caseId,
                            referencedTable: $$DecisionsTableReferences
                                ._caseIdTable(db),
                            referencedColumn: $$DecisionsTableReferences
                                ._caseIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (outcomesRefs)
                        await $_getPrefetchedDataByColumns<
                          Decision,
                          $DecisionsTable,
                          Outcome,
                          $OutcomesTable
                        >(
                          currentTable: table,
                          referencedTable: $$DecisionsTableReferences
                              ._outcomesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DecisionsTableReferences(
                                db,
                                table,
                                p0,
                              ).outcomesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'decision_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$DecisionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DecisionsTable,
      Decision,
      $$DecisionsTableFilterComposer,
      $$DecisionsTableOrderingComposer,
      $$DecisionsTableAnnotationComposer,
      $$DecisionsTableCreateCompanionBuilder,
      $$DecisionsTableUpdateCompanionBuilder,
      (Decision, $$DecisionsTableReferences),
      Decision,
      PrefetchHooks Function({bool farmId, bool caseId, bool outcomesRefs})
    >;
typedef $$OutcomesTableCreateCompanionBuilder = OutcomesCompanion Function({
  required String id,
  required String farmId,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  required String decisionId,
  required int checkDay,
  Value<double?> hdp7Before,
  Value<double?> hdp7After,
  Value<double?> residualDelta,
  Value<bool?> recovered,
  Value<int> rowid,
});
typedef $$OutcomesTableUpdateCompanionBuilder = OutcomesCompanion Function({
  Value<String> id,
  Value<String> farmId,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<String> decisionId,
  Value<int> checkDay,
  Value<double?> hdp7Before,
  Value<double?> hdp7After,
  Value<double?> residualDelta,
  Value<bool?> recovered,
  Value<int> rowid,
});

final class $$OutcomesTableReferences
    extends BaseReferences<_$AppDatabase, $OutcomesTable, Outcome> {
  $$OutcomesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $FarmsTable _farmIdTable(_$AppDatabase db) =>
      db.farms.createAlias('outcome__farm_id__farm__id');

  $$FarmsTableProcessedTableManager get farmId {
    final $_column = $_itemColumn<String>('farm_id')!;

    final manager = $$FarmsTableTableManager(
      $_db,
      $_db.farms,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_farmIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $DecisionsTable _decisionIdTable(_$AppDatabase db) =>
      db.decisions.createAlias('outcome__decision_id__decision__id');

  $$DecisionsTableProcessedTableManager get decisionId {
    final $_column = $_itemColumn<String>('decision_id')!;

    final manager = $$DecisionsTableTableManager(
      $_db,
      $_db.decisions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_decisionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$OutcomesTableFilterComposer
    extends Composer<_$AppDatabase, $OutcomesTable> {
  $$OutcomesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get checkDay => $composableBuilder(
    column: $table.checkDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get hdp7Before => $composableBuilder(
    column: $table.hdp7Before,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get hdp7After => $composableBuilder(
    column: $table.hdp7After,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get residualDelta => $composableBuilder(
    column: $table.residualDelta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get recovered => $composableBuilder(
    column: $table.recovered,
    builder: (column) => ColumnFilters(column),
  );

  $$FarmsTableFilterComposer get farmId {
    final $$FarmsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableFilterComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DecisionsTableFilterComposer get decisionId {
    final $$DecisionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.decisionId,
      referencedTable: $db.decisions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecisionsTableFilterComposer(
            $db: $db,
            $table: $db.decisions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OutcomesTableOrderingComposer
    extends Composer<_$AppDatabase, $OutcomesTable> {
  $$OutcomesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get checkDay => $composableBuilder(
    column: $table.checkDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get hdp7Before => $composableBuilder(
    column: $table.hdp7Before,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get hdp7After => $composableBuilder(
    column: $table.hdp7After,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get residualDelta => $composableBuilder(
    column: $table.residualDelta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get recovered => $composableBuilder(
    column: $table.recovered,
    builder: (column) => ColumnOrderings(column),
  );

  $$FarmsTableOrderingComposer get farmId {
    final $$FarmsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableOrderingComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DecisionsTableOrderingComposer get decisionId {
    final $$DecisionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.decisionId,
      referencedTable: $db.decisions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecisionsTableOrderingComposer(
            $db: $db,
            $table: $db.decisions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OutcomesTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutcomesTable> {
  $$OutcomesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get checkDay =>
      $composableBuilder(column: $table.checkDay, builder: (column) => column);

  GeneratedColumn<double> get hdp7Before => $composableBuilder(
    column: $table.hdp7Before,
    builder: (column) => column,
  );

  GeneratedColumn<double> get hdp7After =>
      $composableBuilder(column: $table.hdp7After, builder: (column) => column);

  GeneratedColumn<double> get residualDelta => $composableBuilder(
    column: $table.residualDelta,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get recovered =>
      $composableBuilder(column: $table.recovered, builder: (column) => column);

  $$FarmsTableAnnotationComposer get farmId {
    final $$FarmsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableAnnotationComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DecisionsTableAnnotationComposer get decisionId {
    final $$DecisionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.decisionId,
      referencedTable: $db.decisions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecisionsTableAnnotationComposer(
            $db: $db,
            $table: $db.decisions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OutcomesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OutcomesTable,
          Outcome,
          $$OutcomesTableFilterComposer,
          $$OutcomesTableOrderingComposer,
          $$OutcomesTableAnnotationComposer,
          $$OutcomesTableCreateCompanionBuilder,
          $$OutcomesTableUpdateCompanionBuilder,
          (Outcome, $$OutcomesTableReferences),
          Outcome,
          PrefetchHooks Function({bool farmId, bool decisionId})
        > {
  $$OutcomesTableTableManager(_$AppDatabase db, $OutcomesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutcomesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutcomesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutcomesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> farmId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> decisionId = const Value.absent(),
                Value<int> checkDay = const Value.absent(),
                Value<double?> hdp7Before = const Value.absent(),
                Value<double?> hdp7After = const Value.absent(),
                Value<double?> residualDelta = const Value.absent(),
                Value<bool?> recovered = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OutcomesCompanion(
                id: id,
                farmId: farmId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                decisionId: decisionId,
                checkDay: checkDay,
                hdp7Before: hdp7Before,
                hdp7After: hdp7After,
                residualDelta: residualDelta,
                recovered: recovered,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String farmId,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                required String decisionId,
                required int checkDay,
                Value<double?> hdp7Before = const Value.absent(),
                Value<double?> hdp7After = const Value.absent(),
                Value<double?> residualDelta = const Value.absent(),
                Value<bool?> recovered = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OutcomesCompanion.insert(
                id: id,
                farmId: farmId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                decisionId: decisionId,
                checkDay: checkDay,
                hdp7Before: hdp7Before,
                hdp7After: hdp7After,
                residualDelta: residualDelta,
                recovered: recovered,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutcomesTable, Outcome>(table),
                  $$OutcomesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({farmId = false, decisionId = false}) {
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
                    if (farmId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.farmId,
                        referencedTable: $$OutcomesTableReferences._farmIdTable(
                          db,
                        ),
                        referencedColumn: $$OutcomesTableReferences
                            ._farmIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (decisionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.decisionId,
                        referencedTable: $$OutcomesTableReferences
                            ._decisionIdTable(db),
                        referencedColumn: $$OutcomesTableReferences
                            ._decisionIdTable(db)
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

typedef $$OutcomesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OutcomesTable,
      Outcome,
      $$OutcomesTableFilterComposer,
      $$OutcomesTableOrderingComposer,
      $$OutcomesTableAnnotationComposer,
      $$OutcomesTableCreateCompanionBuilder,
      $$OutcomesTableUpdateCompanionBuilder,
      (Outcome, $$OutcomesTableReferences),
      Outcome,
      PrefetchHooks Function({bool farmId, bool decisionId})
    >;
typedef $$LearningCountsTableCreateCompanionBuilder =
    LearningCountsCompanion Function({
      required String id,
      required String farmId,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      required ActionId actionId,
      required Cause causeId,
      required double alpha,
      required double beta,
      Value<int> rowid,
    });
typedef $$LearningCountsTableUpdateCompanionBuilder =
    LearningCountsCompanion Function({
      Value<String> id,
      Value<String> farmId,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<ActionId> actionId,
      Value<Cause> causeId,
      Value<double> alpha,
      Value<double> beta,
      Value<int> rowid,
    });

final class $$LearningCountsTableReferences
    extends BaseReferences<_$AppDatabase, $LearningCountsTable, LearningCount> {
  $$LearningCountsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $FarmsTable _farmIdTable(_$AppDatabase db) =>
      db.farms.createAlias('learning_count__farm_id__farm__id');

  $$FarmsTableProcessedTableManager get farmId {
    final $_column = $_itemColumn<String>('farm_id')!;

    final manager = $$FarmsTableTableManager(
      $_db,
      $_db.farms,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_farmIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LearningCountsTableFilterComposer
    extends Composer<_$AppDatabase, $LearningCountsTable> {
  $$LearningCountsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ActionId, ActionId, String> get actionId =>
      $composableBuilder(
        column: $table.actionId,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Cause, Cause, String> get causeId =>
      $composableBuilder(
        column: $table.causeId,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<double> get alpha => $composableBuilder(
    column: $table.alpha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get beta => $composableBuilder(
    column: $table.beta,
    builder: (column) => ColumnFilters(column),
  );

  $$FarmsTableFilterComposer get farmId {
    final $$FarmsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableFilterComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LearningCountsTableOrderingComposer
    extends Composer<_$AppDatabase, $LearningCountsTable> {
  $$LearningCountsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actionId => $composableBuilder(
    column: $table.actionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get causeId => $composableBuilder(
    column: $table.causeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get alpha => $composableBuilder(
    column: $table.alpha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get beta => $composableBuilder(
    column: $table.beta,
    builder: (column) => ColumnOrderings(column),
  );

  $$FarmsTableOrderingComposer get farmId {
    final $$FarmsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableOrderingComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LearningCountsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LearningCountsTable> {
  $$LearningCountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ActionId, String> get actionId =>
      $composableBuilder(column: $table.actionId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Cause, String> get causeId =>
      $composableBuilder(column: $table.causeId, builder: (column) => column);

  GeneratedColumn<double> get alpha =>
      $composableBuilder(column: $table.alpha, builder: (column) => column);

  GeneratedColumn<double> get beta =>
      $composableBuilder(column: $table.beta, builder: (column) => column);

  $$FarmsTableAnnotationComposer get farmId {
    final $$FarmsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableAnnotationComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LearningCountsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LearningCountsTable,
          LearningCount,
          $$LearningCountsTableFilterComposer,
          $$LearningCountsTableOrderingComposer,
          $$LearningCountsTableAnnotationComposer,
          $$LearningCountsTableCreateCompanionBuilder,
          $$LearningCountsTableUpdateCompanionBuilder,
          (LearningCount, $$LearningCountsTableReferences),
          LearningCount,
          PrefetchHooks Function({bool farmId})
        > {
  $$LearningCountsTableTableManager(
    _$AppDatabase db,
    $LearningCountsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LearningCountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LearningCountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LearningCountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> farmId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<ActionId> actionId = const Value.absent(),
                Value<Cause> causeId = const Value.absent(),
                Value<double> alpha = const Value.absent(),
                Value<double> beta = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LearningCountsCompanion(
                id: id,
                farmId: farmId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                actionId: actionId,
                causeId: causeId,
                alpha: alpha,
                beta: beta,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String farmId,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                required ActionId actionId,
                required Cause causeId,
                required double alpha,
                required double beta,
                Value<int> rowid = const Value.absent(),
              }) => LearningCountsCompanion.insert(
                id: id,
                farmId: farmId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                actionId: actionId,
                causeId: causeId,
                alpha: alpha,
                beta: beta,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LearningCountsTable, LearningCount>(table),
                  $$LearningCountsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({farmId = false}) {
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
                    if (farmId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.farmId,
                        referencedTable: $$LearningCountsTableReferences
                            ._farmIdTable(db),
                        referencedColumn: $$LearningCountsTableReferences
                            ._farmIdTable(db)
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

typedef $$LearningCountsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LearningCountsTable,
      LearningCount,
      $$LearningCountsTableFilterComposer,
      $$LearningCountsTableOrderingComposer,
      $$LearningCountsTableAnnotationComposer,
      $$LearningCountsTableCreateCompanionBuilder,
      $$LearningCountsTableUpdateCompanionBuilder,
      (LearningCount, $$LearningCountsTableReferences),
      LearningCount,
      PrefetchHooks Function({bool farmId})
    >;
typedef $$LlmUsagesTableCreateCompanionBuilder = LlmUsagesCompanion Function({
  required String id,
  required String farmId,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  required DateTime pacificDate,
  required String model,
  Value<int> calls,
  Value<int?> tokensIn,
  Value<int?> tokensOut,
  Value<int> errors429,
  Value<int> rowid,
});
typedef $$LlmUsagesTableUpdateCompanionBuilder = LlmUsagesCompanion Function({
  Value<String> id,
  Value<String> farmId,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<DateTime> pacificDate,
  Value<String> model,
  Value<int> calls,
  Value<int?> tokensIn,
  Value<int?> tokensOut,
  Value<int> errors429,
  Value<int> rowid,
});

final class $$LlmUsagesTableReferences
    extends BaseReferences<_$AppDatabase, $LlmUsagesTable, LlmUsage> {
  $$LlmUsagesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $FarmsTable _farmIdTable(_$AppDatabase db) =>
      db.farms.createAlias('llm_usage__farm_id__farm__id');

  $$FarmsTableProcessedTableManager get farmId {
    final $_column = $_itemColumn<String>('farm_id')!;

    final manager = $$FarmsTableTableManager(
      $_db,
      $_db.farms,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_farmIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LlmUsagesTableFilterComposer
    extends Composer<_$AppDatabase, $LlmUsagesTable> {
  $$LlmUsagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get pacificDate =>
      $composableBuilder(
        column: $table.pacificDate,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get calls => $composableBuilder(
    column: $table.calls,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tokensIn => $composableBuilder(
    column: $table.tokensIn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tokensOut => $composableBuilder(
    column: $table.tokensOut,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get errors429 => $composableBuilder(
    column: $table.errors429,
    builder: (column) => ColumnFilters(column),
  );

  $$FarmsTableFilterComposer get farmId {
    final $$FarmsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableFilterComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LlmUsagesTableOrderingComposer
    extends Composer<_$AppDatabase, $LlmUsagesTable> {
  $$LlmUsagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pacificDate => $composableBuilder(
    column: $table.pacificDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get calls => $composableBuilder(
    column: $table.calls,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tokensIn => $composableBuilder(
    column: $table.tokensIn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tokensOut => $composableBuilder(
    column: $table.tokensOut,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get errors429 => $composableBuilder(
    column: $table.errors429,
    builder: (column) => ColumnOrderings(column),
  );

  $$FarmsTableOrderingComposer get farmId {
    final $$FarmsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableOrderingComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LlmUsagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LlmUsagesTable> {
  $$LlmUsagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, String> get pacificDate =>
      $composableBuilder(
        column: $table.pacificDate,
        builder: (column) => column,
      );

  GeneratedColumn<String> get model =>
      $composableBuilder(column: $table.model, builder: (column) => column);

  GeneratedColumn<int> get calls =>
      $composableBuilder(column: $table.calls, builder: (column) => column);

  GeneratedColumn<int> get tokensIn =>
      $composableBuilder(column: $table.tokensIn, builder: (column) => column);

  GeneratedColumn<int> get tokensOut =>
      $composableBuilder(column: $table.tokensOut, builder: (column) => column);

  GeneratedColumn<int> get errors429 =>
      $composableBuilder(column: $table.errors429, builder: (column) => column);

  $$FarmsTableAnnotationComposer get farmId {
    final $$FarmsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableAnnotationComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LlmUsagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LlmUsagesTable,
          LlmUsage,
          $$LlmUsagesTableFilterComposer,
          $$LlmUsagesTableOrderingComposer,
          $$LlmUsagesTableAnnotationComposer,
          $$LlmUsagesTableCreateCompanionBuilder,
          $$LlmUsagesTableUpdateCompanionBuilder,
          (LlmUsage, $$LlmUsagesTableReferences),
          LlmUsage,
          PrefetchHooks Function({bool farmId})
        > {
  $$LlmUsagesTableTableManager(_$AppDatabase db, $LlmUsagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LlmUsagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LlmUsagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LlmUsagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> farmId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<DateTime> pacificDate = const Value.absent(),
                Value<String> model = const Value.absent(),
                Value<int> calls = const Value.absent(),
                Value<int?> tokensIn = const Value.absent(),
                Value<int?> tokensOut = const Value.absent(),
                Value<int> errors429 = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LlmUsagesCompanion(
                id: id,
                farmId: farmId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                pacificDate: pacificDate,
                model: model,
                calls: calls,
                tokensIn: tokensIn,
                tokensOut: tokensOut,
                errors429: errors429,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String farmId,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                required DateTime pacificDate,
                required String model,
                Value<int> calls = const Value.absent(),
                Value<int?> tokensIn = const Value.absent(),
                Value<int?> tokensOut = const Value.absent(),
                Value<int> errors429 = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LlmUsagesCompanion.insert(
                id: id,
                farmId: farmId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                pacificDate: pacificDate,
                model: model,
                calls: calls,
                tokensIn: tokensIn,
                tokensOut: tokensOut,
                errors429: errors429,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LlmUsagesTable, LlmUsage>(table),
                  $$LlmUsagesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({farmId = false}) {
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
                    if (farmId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.farmId,
                        referencedTable: $$LlmUsagesTableReferences
                            ._farmIdTable(db),
                        referencedColumn: $$LlmUsagesTableReferences
                            ._farmIdTable(db)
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

typedef $$LlmUsagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LlmUsagesTable,
      LlmUsage,
      $$LlmUsagesTableFilterComposer,
      $$LlmUsagesTableOrderingComposer,
      $$LlmUsagesTableAnnotationComposer,
      $$LlmUsagesTableCreateCompanionBuilder,
      $$LlmUsagesTableUpdateCompanionBuilder,
      (LlmUsage, $$LlmUsagesTableReferences),
      LlmUsage,
      PrefetchHooks Function({bool farmId})
    >;
typedef $$MessagesTableCreateCompanionBuilder = MessagesCompanion Function({
  required String id,
  required String farmId,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  Value<String?> caseId,
  required MessageRole role,
  Value<String?> body,
  Value<String?> cohortId,
  Value<String?> heldSigns,
  Value<DateTime?> releasedAt,
  Value<String?> llmModel,
  Value<int?> tokensIn,
  Value<int?> tokensOut,
  Value<int> rowid,
});
typedef $$MessagesTableUpdateCompanionBuilder = MessagesCompanion Function({
  Value<String> id,
  Value<String> farmId,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<String?> caseId,
  Value<MessageRole> role,
  Value<String?> body,
  Value<String?> cohortId,
  Value<String?> heldSigns,
  Value<DateTime?> releasedAt,
  Value<String?> llmModel,
  Value<int?> tokensIn,
  Value<int?> tokensOut,
  Value<int> rowid,
});

final class $$MessagesTableReferences
    extends BaseReferences<_$AppDatabase, $MessagesTable, ChatMessage> {
  $$MessagesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $FarmsTable _farmIdTable(_$AppDatabase db) =>
      db.farms.createAlias('message__farm_id__farm__id');

  $$FarmsTableProcessedTableManager get farmId {
    final $_column = $_itemColumn<String>('farm_id')!;

    final manager = $$FarmsTableTableManager(
      $_db,
      $_db.farms,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_farmIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CasesTable _caseIdTable(_$AppDatabase db) =>
      db.cases.createAlias('message__case_id__cases__id');

  $$CasesTableProcessedTableManager? get caseId {
    final $_column = $_itemColumn<String>('case_id');
    if ($_column == null) return null;
    final manager = $$CasesTableTableManager(
      $_db,
      $_db.cases,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_caseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CohortsTable _cohortIdTable(_$AppDatabase db) =>
      db.cohorts.createAlias('message__cohort_id__cohort__id');

  $$CohortsTableProcessedTableManager? get cohortId {
    final $_column = $_itemColumn<String>('cohort_id');
    if ($_column == null) return null;
    final manager = $$CohortsTableTableManager(
      $_db,
      $_db.cohorts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cohortIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ExtractionRowsTable, List<ExtractionRow>>
  _extractionRowsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.extractionRows,
    aliasName: 'message__id__extraction__message_id',
  );

  $$ExtractionRowsTableProcessedTableManager get extractionRowsRefs {
    final manager = $$ExtractionRowsTableTableManager(
      $_db,
      $_db.extractionRows,
    ).filter((f) => f.messageId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_extractionRowsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MessagesTableFilterComposer
    extends Composer<_$AppDatabase, $MessagesTable> {
  $$MessagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<MessageRole, MessageRole, String> get role =>
      $composableBuilder(
        column: $table.role,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get heldSigns => $composableBuilder(
    column: $table.heldSigns,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, DateTime>
  get releasedAt => $composableBuilder(
    column: $table.releasedAt,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get llmModel => $composableBuilder(
    column: $table.llmModel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tokensIn => $composableBuilder(
    column: $table.tokensIn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tokensOut => $composableBuilder(
    column: $table.tokensOut,
    builder: (column) => ColumnFilters(column),
  );

  $$FarmsTableFilterComposer get farmId {
    final $$FarmsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableFilterComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CasesTableFilterComposer get caseId {
    final $$CasesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.caseId,
      referencedTable: $db.cases,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CasesTableFilterComposer(
            $db: $db,
            $table: $db.cases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CohortsTableFilterComposer get cohortId {
    final $$CohortsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cohortId,
      referencedTable: $db.cohorts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CohortsTableFilterComposer(
            $db: $db,
            $table: $db.cohorts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> extractionRowsRefs(
    Expression<bool> Function($$ExtractionRowsTableFilterComposer f) f,
  ) {
    final $$ExtractionRowsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.extractionRows,
      getReferencedColumn: (t) => t.messageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExtractionRowsTableFilterComposer(
            $db: $db,
            $table: $db.extractionRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MessagesTableOrderingComposer
    extends Composer<_$AppDatabase, $MessagesTable> {
  $$MessagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get heldSigns => $composableBuilder(
    column: $table.heldSigns,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get releasedAt => $composableBuilder(
    column: $table.releasedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get llmModel => $composableBuilder(
    column: $table.llmModel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tokensIn => $composableBuilder(
    column: $table.tokensIn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tokensOut => $composableBuilder(
    column: $table.tokensOut,
    builder: (column) => ColumnOrderings(column),
  );

  $$FarmsTableOrderingComposer get farmId {
    final $$FarmsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableOrderingComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CasesTableOrderingComposer get caseId {
    final $$CasesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.caseId,
      referencedTable: $db.cases,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CasesTableOrderingComposer(
            $db: $db,
            $table: $db.cases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CohortsTableOrderingComposer get cohortId {
    final $$CohortsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cohortId,
      referencedTable: $db.cohorts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CohortsTableOrderingComposer(
            $db: $db,
            $table: $db.cohorts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MessagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MessagesTable> {
  $$MessagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<MessageRole, String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get heldSigns =>
      $composableBuilder(column: $table.heldSigns, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, DateTime> get releasedAt =>
      $composableBuilder(
        column: $table.releasedAt,
        builder: (column) => column,
      );

  GeneratedColumn<String> get llmModel =>
      $composableBuilder(column: $table.llmModel, builder: (column) => column);

  GeneratedColumn<int> get tokensIn =>
      $composableBuilder(column: $table.tokensIn, builder: (column) => column);

  GeneratedColumn<int> get tokensOut =>
      $composableBuilder(column: $table.tokensOut, builder: (column) => column);

  $$FarmsTableAnnotationComposer get farmId {
    final $$FarmsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableAnnotationComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CasesTableAnnotationComposer get caseId {
    final $$CasesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.caseId,
      referencedTable: $db.cases,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CasesTableAnnotationComposer(
            $db: $db,
            $table: $db.cases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CohortsTableAnnotationComposer get cohortId {
    final $$CohortsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cohortId,
      referencedTable: $db.cohorts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CohortsTableAnnotationComposer(
            $db: $db,
            $table: $db.cohorts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> extractionRowsRefs<T extends Object>(
    Expression<T> Function($$ExtractionRowsTableAnnotationComposer a) f,
  ) {
    final $$ExtractionRowsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.extractionRows,
      getReferencedColumn: (t) => t.messageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExtractionRowsTableAnnotationComposer(
            $db: $db,
            $table: $db.extractionRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MessagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MessagesTable,
          ChatMessage,
          $$MessagesTableFilterComposer,
          $$MessagesTableOrderingComposer,
          $$MessagesTableAnnotationComposer,
          $$MessagesTableCreateCompanionBuilder,
          $$MessagesTableUpdateCompanionBuilder,
          (ChatMessage, $$MessagesTableReferences),
          ChatMessage,
          PrefetchHooks Function({
            bool farmId,
            bool caseId,
            bool cohortId,
            bool extractionRowsRefs,
          })
        > {
  $$MessagesTableTableManager(_$AppDatabase db, $MessagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MessagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MessagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MessagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> farmId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String?> caseId = const Value.absent(),
                Value<MessageRole> role = const Value.absent(),
                Value<String?> body = const Value.absent(),
                Value<String?> cohortId = const Value.absent(),
                Value<String?> heldSigns = const Value.absent(),
                Value<DateTime?> releasedAt = const Value.absent(),
                Value<String?> llmModel = const Value.absent(),
                Value<int?> tokensIn = const Value.absent(),
                Value<int?> tokensOut = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MessagesCompanion(
                id: id,
                farmId: farmId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                caseId: caseId,
                role: role,
                body: body,
                cohortId: cohortId,
                heldSigns: heldSigns,
                releasedAt: releasedAt,
                llmModel: llmModel,
                tokensIn: tokensIn,
                tokensOut: tokensOut,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String farmId,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String?> caseId = const Value.absent(),
                required MessageRole role,
                Value<String?> body = const Value.absent(),
                Value<String?> cohortId = const Value.absent(),
                Value<String?> heldSigns = const Value.absent(),
                Value<DateTime?> releasedAt = const Value.absent(),
                Value<String?> llmModel = const Value.absent(),
                Value<int?> tokensIn = const Value.absent(),
                Value<int?> tokensOut = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MessagesCompanion.insert(
                id: id,
                farmId: farmId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                caseId: caseId,
                role: role,
                body: body,
                cohortId: cohortId,
                heldSigns: heldSigns,
                releasedAt: releasedAt,
                llmModel: llmModel,
                tokensIn: tokensIn,
                tokensOut: tokensOut,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MessagesTable, ChatMessage>(table),
                  $$MessagesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                farmId = false,
                caseId = false,
                cohortId = false,
                extractionRowsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (extractionRowsRefs) db.extractionRows,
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
                        if (farmId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.farmId,
                            referencedTable: $$MessagesTableReferences
                                ._farmIdTable(db),
                            referencedColumn: $$MessagesTableReferences
                                ._farmIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (caseId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.caseId,
                            referencedTable: $$MessagesTableReferences
                                ._caseIdTable(db),
                            referencedColumn: $$MessagesTableReferences
                                ._caseIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (cohortId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.cohortId,
                            referencedTable: $$MessagesTableReferences
                                ._cohortIdTable(db),
                            referencedColumn: $$MessagesTableReferences
                                ._cohortIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (extractionRowsRefs)
                        await $_getPrefetchedDataByColumns<
                          ChatMessage,
                          $MessagesTable,
                          ExtractionRow,
                          $ExtractionRowsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MessagesTableReferences
                              ._extractionRowsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MessagesTableReferences(
                                db,
                                table,
                                p0,
                              ).extractionRowsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'message_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$MessagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MessagesTable,
      ChatMessage,
      $$MessagesTableFilterComposer,
      $$MessagesTableOrderingComposer,
      $$MessagesTableAnnotationComposer,
      $$MessagesTableCreateCompanionBuilder,
      $$MessagesTableUpdateCompanionBuilder,
      (ChatMessage, $$MessagesTableReferences),
      ChatMessage,
      PrefetchHooks Function({
        bool farmId,
        bool caseId,
        bool cohortId,
        bool extractionRowsRefs,
      })
    >;
typedef $$ExtractionRowsTableCreateCompanionBuilder =
    ExtractionRowsCompanion Function({
      required String id,
      required String farmId,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      required String messageId,
      Value<String?> json,
      required bool valid,
      Value<int> rowid,
    });
typedef $$ExtractionRowsTableUpdateCompanionBuilder =
    ExtractionRowsCompanion Function({
      Value<String> id,
      Value<String> farmId,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<String> messageId,
      Value<String?> json,
      Value<bool> valid,
      Value<int> rowid,
    });

final class $$ExtractionRowsTableReferences
    extends BaseReferences<_$AppDatabase, $ExtractionRowsTable, ExtractionRow> {
  $$ExtractionRowsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $FarmsTable _farmIdTable(_$AppDatabase db) =>
      db.farms.createAlias('extraction__farm_id__farm__id');

  $$FarmsTableProcessedTableManager get farmId {
    final $_column = $_itemColumn<String>('farm_id')!;

    final manager = $$FarmsTableTableManager(
      $_db,
      $_db.farms,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_farmIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $MessagesTable _messageIdTable(_$AppDatabase db) =>
      db.messages.createAlias('extraction__message_id__message__id');

  $$MessagesTableProcessedTableManager get messageId {
    final $_column = $_itemColumn<String>('message_id')!;

    final manager = $$MessagesTableTableManager(
      $_db,
      $_db.messages,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_messageIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ExtractionRowsTableFilterComposer
    extends Composer<_$AppDatabase, $ExtractionRowsTable> {
  $$ExtractionRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get valid => $composableBuilder(
    column: $table.valid,
    builder: (column) => ColumnFilters(column),
  );

  $$FarmsTableFilterComposer get farmId {
    final $$FarmsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableFilterComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MessagesTableFilterComposer get messageId {
    final $$MessagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.messageId,
      referencedTable: $db.messages,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessagesTableFilterComposer(
            $db: $db,
            $table: $db.messages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExtractionRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $ExtractionRowsTable> {
  $$ExtractionRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get valid => $composableBuilder(
    column: $table.valid,
    builder: (column) => ColumnOrderings(column),
  );

  $$FarmsTableOrderingComposer get farmId {
    final $$FarmsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableOrderingComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MessagesTableOrderingComposer get messageId {
    final $$MessagesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.messageId,
      referencedTable: $db.messages,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessagesTableOrderingComposer(
            $db: $db,
            $table: $db.messages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExtractionRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExtractionRowsTable> {
  $$ExtractionRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get json =>
      $composableBuilder(column: $table.json, builder: (column) => column);

  GeneratedColumn<bool> get valid =>
      $composableBuilder(column: $table.valid, builder: (column) => column);

  $$FarmsTableAnnotationComposer get farmId {
    final $$FarmsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.farmId,
      referencedTable: $db.farms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FarmsTableAnnotationComposer(
            $db: $db,
            $table: $db.farms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MessagesTableAnnotationComposer get messageId {
    final $$MessagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.messageId,
      referencedTable: $db.messages,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessagesTableAnnotationComposer(
            $db: $db,
            $table: $db.messages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExtractionRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExtractionRowsTable,
          ExtractionRow,
          $$ExtractionRowsTableFilterComposer,
          $$ExtractionRowsTableOrderingComposer,
          $$ExtractionRowsTableAnnotationComposer,
          $$ExtractionRowsTableCreateCompanionBuilder,
          $$ExtractionRowsTableUpdateCompanionBuilder,
          (ExtractionRow, $$ExtractionRowsTableReferences),
          ExtractionRow,
          PrefetchHooks Function({bool farmId, bool messageId})
        > {
  $$ExtractionRowsTableTableManager(
    _$AppDatabase db,
    $ExtractionRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExtractionRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExtractionRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExtractionRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> farmId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> messageId = const Value.absent(),
                Value<String?> json = const Value.absent(),
                Value<bool> valid = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExtractionRowsCompanion(
                id: id,
                farmId: farmId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                messageId: messageId,
                json: json,
                valid: valid,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String farmId,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                required String messageId,
                Value<String?> json = const Value.absent(),
                required bool valid,
                Value<int> rowid = const Value.absent(),
              }) => ExtractionRowsCompanion.insert(
                id: id,
                farmId: farmId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                messageId: messageId,
                json: json,
                valid: valid,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExtractionRowsTable, ExtractionRow>(table),
                  $$ExtractionRowsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({farmId = false, messageId = false}) {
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
                    if (farmId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.farmId,
                        referencedTable: $$ExtractionRowsTableReferences
                            ._farmIdTable(db),
                        referencedColumn: $$ExtractionRowsTableReferences
                            ._farmIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (messageId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.messageId,
                        referencedTable: $$ExtractionRowsTableReferences
                            ._messageIdTable(db),
                        referencedColumn: $$ExtractionRowsTableReferences
                            ._messageIdTable(db)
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

typedef $$ExtractionRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExtractionRowsTable,
      ExtractionRow,
      $$ExtractionRowsTableFilterComposer,
      $$ExtractionRowsTableOrderingComposer,
      $$ExtractionRowsTableAnnotationComposer,
      $$ExtractionRowsTableCreateCompanionBuilder,
      $$ExtractionRowsTableUpdateCompanionBuilder,
      (ExtractionRow, $$ExtractionRowsTableReferences),
      ExtractionRow,
      PrefetchHooks Function({bool farmId, bool messageId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $KbUserFtsTableManager get kbUserFts =>
      $KbUserFtsTableManager(_db, _db.kbUserFts);
  $$FarmsTableTableManager get farms =>
      $$FarmsTableTableManager(_db, _db.farms);
  $$KbUserSourcesTableTableManager get kbUserSources =>
      $$KbUserSourcesTableTableManager(_db, _db.kbUserSources);
  $$KbUserChunksTableTableManager get kbUserChunks =>
      $$KbUserChunksTableTableManager(_db, _db.kbUserChunks);
  $$BreedProfilesTableTableManager get breedProfiles =>
      $$BreedProfilesTableTableManager(_db, _db.breedProfiles);
  $$CohortsTableTableManager get cohorts =>
      $$CohortsTableTableManager(_db, _db.cohorts);
  $$DailyRecordsTableTableManager get dailyRecords =>
      $$DailyRecordsTableTableManager(_db, _db.dailyRecords);
  $$EventsTableTableManager get events =>
      $$EventsTableTableManager(_db, _db.events);
  $$WeatherDaysTableTableManager get weatherDays =>
      $$WeatherDaysTableTableManager(_db, _db.weatherDays);
  $$IndicatorDaysTableTableManager get indicatorDays =>
      $$IndicatorDaysTableTableManager(_db, _db.indicatorDays);
  $$ParamSetsTableTableManager get paramSets =>
      $$ParamSetsTableTableManager(_db, _db.paramSets);
  $$AuditEntriesTableTableManager get auditEntries =>
      $$AuditEntriesTableTableManager(_db, _db.auditEntries);
  $$CasesTableTableManager get cases =>
      $$CasesTableTableManager(_db, _db.cases);
  $$CaseRevisionsTableTableManager get caseRevisions =>
      $$CaseRevisionsTableTableManager(_db, _db.caseRevisions);
  $$RecommendationsTableTableManager get recommendations =>
      $$RecommendationsTableTableManager(_db, _db.recommendations);
  $$ReferralsTableTableManager get referrals =>
      $$ReferralsTableTableManager(_db, _db.referrals);
  $$DecisionsTableTableManager get decisions =>
      $$DecisionsTableTableManager(_db, _db.decisions);
  $$OutcomesTableTableManager get outcomes =>
      $$OutcomesTableTableManager(_db, _db.outcomes);
  $$LearningCountsTableTableManager get learningCounts =>
      $$LearningCountsTableTableManager(_db, _db.learningCounts);
  $$LlmUsagesTableTableManager get llmUsages =>
      $$LlmUsagesTableTableManager(_db, _db.llmUsages);
  $$MessagesTableTableManager get messages =>
      $$MessagesTableTableManager(_db, _db.messages);
  $$ExtractionRowsTableTableManager get extractionRows =>
      $$ExtractionRowsTableTableManager(_db, _db.extractionRows);
}

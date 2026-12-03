// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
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
          ..write('reminderMinute: $reminderMinute')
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
          other.reminderMinute == this.reminderMinute);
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

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $FarmsTable farms = $FarmsTable(this);
  late final $AuditEntriesTable auditEntries = $AuditEntriesTable(this);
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
  late final $ParamSetsTable paramSets = $ParamSetsTable(this);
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
  late final $BreedProfilesTable breedProfiles = $BreedProfilesTable(this);
  late final $CohortsTable cohorts = $CohortsTable(this);
  late final $DailyRecordsTable dailyRecords = $DailyRecordsTable(this);
  late final $EventsTable events = $EventsTable(this);
  late final $WeatherDaysTable weatherDays = $WeatherDaysTable(this);
  late final $IndicatorDaysTable indicatorDays = $IndicatorDaysTable(this);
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
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    farms,
    auditEntries,
    auditLogNoReplace,
    auditLogNoUpdate,
    auditLogNoDelete,
    paramSets,
    paramSetNoReplace,
    paramSetImmutable,
    paramSetOneActive,
    paramSetNoDelete,
    breedProfiles,
    cohorts,
    dailyRecords,
    events,
    weatherDays,
    indicatorDays,
    dailyRecordDay,
    weatherDailyDay,
    indicatorDailyDay,
    paramSetActive,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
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
  ]);
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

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
  Value<int> rowid,
});

final class $$FarmsTableReferences
    extends BaseReferences<_$AppDatabase, $FarmsTable, Farm> {
  $$FarmsTableReferences(super.$_db, super.$_table, super.$_typedResult);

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
            bool auditEntriesRefs,
            bool paramSetsRefs,
            bool breedProfilesRefs,
            bool cohortsRefs,
            bool dailyRecordsRefs,
            bool eventsRefs,
            bool weatherDaysRefs,
            bool indicatorDaysRefs,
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
                auditEntriesRefs = false,
                paramSetsRefs = false,
                breedProfilesRefs = false,
                cohortsRefs = false,
                dailyRecordsRefs = false,
                eventsRefs = false,
                weatherDaysRefs = false,
                indicatorDaysRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (auditEntriesRefs) db.auditEntries,
                    if (paramSetsRefs) db.paramSets,
                    if (breedProfilesRefs) db.breedProfiles,
                    if (cohortsRefs) db.cohorts,
                    if (dailyRecordsRefs) db.dailyRecords,
                    if (eventsRefs) db.events,
                    if (weatherDaysRefs) db.weatherDays,
                    if (indicatorDaysRefs) db.indicatorDays,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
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
        bool auditEntriesRefs,
        bool paramSetsRefs,
        bool breedProfilesRefs,
        bool cohortsRefs,
        bool dailyRecordsRefs,
        bool eventsRefs,
        bool weatherDaysRefs,
        bool indicatorDaysRefs,
      })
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
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (dailyRecordsRefs) db.dailyRecords,
                    if (eventsRefs) db.events,
                    if (indicatorDaysRefs) db.indicatorDays,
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

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$FarmsTableTableManager get farms =>
      $$FarmsTableTableManager(_db, _db.farms);
  $$AuditEntriesTableTableManager get auditEntries =>
      $$AuditEntriesTableTableManager(_db, _db.auditEntries);
  $$ParamSetsTableTableManager get paramSets =>
      $$ParamSetsTableTableManager(_db, _db.paramSets);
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
}
